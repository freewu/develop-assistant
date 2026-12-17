// IP 地址排序：批量按 IPv4 数值排序，支持去重、升降序与保留前缀。
import '../netaddr.dart';

class IpSortRow {
  const IpSortRow({
    required this.rank,
    required this.input,
    required this.ip,
    required this.value,
    required this.binary,
  });

  final int rank;
  final String input;
  final String ip;
  final int value;
  final String binary;
}

class IpSortResult {
  const IpSortResult({
    required this.rows,
    required this.invalid,
    required this.duplicateCount,
    required this.total,
  });

  final List<IpSortRow> rows;
  final List<String> invalid;
  final int duplicateCount;
  final int total;
}

class _Parsed {
  const _Parsed(this.input, this.ip, this.prefix, this.value);

  final String input;
  final String ip;
  final int? prefix;
  final int value;
}

_Parsed? _parseItem(String token) {
  final s = token.trim();
  final slash = s.indexOf('/');
  final ipText = slash >= 0 ? s.substring(0, slash) : s;
  final parts = parseIpv4(ipText);
  if (parts == null) return null;
  int? prefix;
  if (slash >= 0) {
    final p = s.substring(slash + 1).trim();
    if (!RegExp(r'^\d{1,2}$').hasMatch(p)) return null;
    prefix = int.parse(p);
    if (prefix < 0 || prefix > 32) return null;
  }
  final value = ipv4ToInt(parts);
  return _Parsed(s, intToIpv4(value), prefix, value);
}

/// 对 IPv4 列表排序（支持换行 / 空格 / 逗号分隔）。
IpSortResult sortIpList(
  String text, {
  bool dedupe = true,
  bool descending = false,
  bool keepPrefix = false,
}) {
  final tokens = text
      .split(RegExp(r'[\s,;]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final invalid = <String>[];
  final parsed = <_Parsed>[];
  for (final token in tokens) {
    final item = _parseItem(token);
    if (item == null) {
      invalid.add(token);
    } else {
      parsed.add(item);
    }
  }
  final seen = <String>{};
  var duplicateCount = 0;
  final unique = <_Parsed>[];
  for (final p in parsed) {
    final key = keepPrefix ? '${p.ip}/${p.prefix ?? 32}' : p.ip;
    if (dedupe && seen.contains(key)) {
      duplicateCount += 1;
      continue;
    }
    seen.add(key);
    unique.add(p);
  }
  unique.sort((a, b) {
    if (a.value != b.value) {
      return descending ? b.value - a.value : a.value - b.value;
    }
    final pa = a.prefix ?? 32;
    final pb = b.prefix ?? 32;
    return descending ? pb - pa : pa - pb;
  });
  final rows = <IpSortRow>[];
  for (var i = 0; i < unique.length; i++) {
    final p = unique[i];
    rows.add(
      IpSortRow(
        rank: i + 1,
        input: p.input,
        ip: keepPrefix && p.prefix != null ? '${p.ip}/${p.prefix}' : p.ip,
        value: p.value,
        binary: intToBinary32(p.value),
      ),
    );
  }
  return IpSortResult(
    rows: rows,
    invalid: invalid,
    duplicateCount: duplicateCount,
    total: tokens.length,
  );
}

String sortedToText(List<IpSortRow> rows) =>
    rows.map((r) => r.ip).join('\n');

const String kIpSortSample =
    '192.168.1.100\n10.0.0.2\n192.168.1.2\n172.16.0.1\n192.168.1.2\nbad-ip\n8.8.8.8\n10.0.0.10';
