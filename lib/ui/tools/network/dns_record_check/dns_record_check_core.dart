// DNS 记录校验器：校验 zone 记录格式，发现 CNAME 冲突与重复记录。
import '../netaddr.dart';

class DnsIssue {
  const DnsIssue({
    required this.line,
    required this.code,
    this.detail,
    required this.level,
  });

  final int line;
  final String code;
  final String? detail;
  final String level;
}

class DnsRecordRow {
  DnsRecordRow({
    required this.line,
    required this.raw,
    required this.name,
    required this.ttl,
    required this.type,
    required this.value,
    required this.priority,
    required this.issues,
    required this.status,
  });

  final int line;
  final String raw;
  final String name;
  final int? ttl;
  String? type;
  String value;
  int? priority;
  final List<DnsIssue> issues;
  String status;
}

class DnsSummary {
  const DnsSummary({
    required this.total,
    required this.ok,
    required this.warning,
    required this.error,
  });

  final int total;
  final int ok;
  final int warning;
  final int error;
}

class DnsCheckResult {
  const DnsCheckResult({
    required this.rows,
    required this.issues,
    required this.summary,
  });

  final List<DnsRecordRow> rows;
  final List<DnsIssue> issues;
  final DnsSummary summary;
}

const List<String> kDnsRecordTypes = ['A', 'AAAA', 'CNAME', 'MX', 'TXT', 'NS', 'PTR'];

/// 校验带点域名（允许 _, 通配符, 根 @）。
bool isValidHostname(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return false;
  if (trimmed == '@') return true;
  final noDot = trimmed.endsWith('.')
      ? trimmed.substring(0, trimmed.length - 1)
      : trimmed;
  if (noDot.isEmpty || noDot.length > 253) return false;
  final labels = noDot.split('.');
  for (final label in labels) {
    if (label.isEmpty || label.length > 63) return false;
    if (label == '*') continue;
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(label)) return false;
    if (label.startsWith('-') || label.endsWith('-')) return false;
  }
  return true;
}

void _addIssue(DnsRecordRow row, String code, String level, [String? detail]) {
  row.issues.add(DnsIssue(line: row.line, code: code, detail: detail, level: level));
}

/// 解析并校验 DNS zone 记录行。
DnsCheckResult checkDnsRecords(String text) {
  final rows = <DnsRecordRow>[];
  final lines = text.split(RegExp(r'\r?\n'));
  for (var idx = 0; idx < lines.length; idx++) {
    final lineNo = idx + 1;
    final line = lines[idx].trim();
    if (line.isEmpty || line.startsWith(';') || line.startsWith('#')) continue;
    final tokens = line.split(RegExp(r'\s+'));
    final name = tokens.removeAt(0);
    final preIssues = <DnsIssue>[];
    int? ttl;
    if (tokens.isNotEmpty && RegExp(r'^\d+$').hasMatch(tokens.first)) {
      ttl = int.parse(tokens.removeAt(0));
      if (ttl < 0 || ttl > 2147483647) {
        preIssues.add(
          DnsIssue(line: lineNo, code: 'invalidTtl', level: 'error', detail: '$ttl'),
        );
      }
    }
    final row = DnsRecordRow(
      line: lineNo,
      raw: line,
      name: name,
      ttl: ttl,
      type: null,
      value: '',
      priority: null,
      issues: preIssues,
      status: 'ok',
    );
    rows.add(row);
    if (tokens.isEmpty) {
      _addIssue(row, 'invalidFormat', 'error');
      continue;
    }
    final typeRaw = tokens.removeAt(0).toUpperCase();
    if (!kDnsRecordTypes.contains(typeRaw)) {
      row.value = tokens.join(' ');
      _addIssue(row, 'invalidType', 'error', typeRaw.isEmpty ? '?' : typeRaw);
      if (!isValidHostname(row.name)) {
        _addIssue(row, 'invalidName', 'error', row.name);
      }
      continue;
    }
    row.type = typeRaw;
    row.value = tokens.join(' ');
    if (!isValidHostname(row.name)) {
      _addIssue(row, 'invalidName', 'error', row.name);
    }
    if (row.value.isEmpty) {
      _addIssue(row, 'emptyValue', 'error');
      continue;
    }
    final value = row.value;
    switch (typeRaw) {
      case 'A':
        if (parseIpv4Int(value) == null) {
          _addIssue(row, 'invalidIpv4', 'error', value);
        }
      case 'AAAA':
        if (parseIpv6(value) == null) {
          _addIssue(row, 'invalidIpv6', 'error', value);
        }
      case 'CNAME':
      case 'NS':
      case 'PTR':
        if (!isValidHostname(value)) {
          _addIssue(row, 'invalidHost', 'error', value);
        }
      case 'MX':
        final m = value.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
        if (m.length < 2) {
          _addIssue(row, 'invalidMx', 'error', value);
        } else {
          final prio = int.tryParse(m[0]);
          if (prio == null || prio < 0 || prio > 65535) {
            _addIssue(row, 'invalidPriority', 'error', m[0]);
          } else {
            row.priority = prio;
          }
          if (!isValidHostname(m[1])) {
            _addIssue(row, 'invalidHost', 'error', m[1]);
          }
        }
      case 'TXT':
      default:
        break;
    }
  }

  // 重复记录检测
  final seen = <String, int>{};
  for (final row in rows) {
    if (row.type == null || row.value.isEmpty) continue;
    final key =
        '${row.name.toLowerCase()}|${row.type}|${row.type == 'MX' ? row.value.replaceAll(RegExp(r'\s+'), ' ') : row.value}';
    if (seen.containsKey(key)) {
      _addIssue(row, 'duplicate', 'warning', 'line ${seen[key]}');
    } else {
      seen[key] = row.line;
    }
  }

  // 同一名称 CNAME 冲突检测
  final byName = <String, List<DnsRecordRow>>{};
  for (final row in rows) {
    if (row.name.isEmpty || row.type == null) continue;
    final name = row.name.toLowerCase();
    byName.putIfAbsent(name, () => []).add(row);
  }
  byName.forEach((name, group) {
    if (group.length < 2) return;
    final cnames = group.where((r) => r.type == 'CNAME').toList();
    if (cnames.isEmpty) return;
    for (final r in group) {
      _addIssue(r, 'cnameConflict', 'error', '$name (${r.type})');
    }
    for (final r in cnames.skip(1)) {
      _addIssue(r, 'cnameMultiple', 'error', name);
    }
  });

  for (final row in rows) {
    if (row.issues.any((i) => i.level == 'error')) {
      row.status = 'error';
    } else if (row.issues.isNotEmpty) {
      row.status = 'warning';
    }
  }
  final issues = <DnsIssue>[for (final r in rows) ...r.issues];
  return DnsCheckResult(
    rows: rows,
    issues: issues,
    summary: DnsSummary(
      total: rows.length,
      ok: rows.where((r) => r.status == 'ok').length,
      warning: rows.where((r) => r.status == 'warning').length,
      error: rows.where((r) => r.status == 'error').length,
    ),
  );
}

const String kDnsSample = '''@ 3600 A 192.168.1.10
www 3600 CNAME example.com.
www 3600 A 192.168.1.11
mail 3600 A 999.1.1.1
@ 3600 MX 10 mail.example.com.
@ 3600 TXT "v=spf1 include:_spf.example.com ~all"
api 3600 AAAA 2001:db8::1
ns1 3600 A 192.168.1.53
dup 3600 A 10.0.0.1
dup 3600 A 10.0.0.1''';
