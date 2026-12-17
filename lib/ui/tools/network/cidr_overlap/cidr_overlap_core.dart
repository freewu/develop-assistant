// 网段重叠批量检测器：批量检测多个网段之间的重叠并给出重叠范围，可导出报告。
import '../netaddr.dart';

class CidrInputRow {
  const CidrInputRow({
    required this.input,
    required this.cidr,
    required this.prefix,
    required this.start,
    required this.end,
    required this.size,
    required this.valid,
  });

  final String input;
  final String cidr;
  final int prefix;
  final int start;
  final int end;
  final int size;
  final bool valid;
}

class OverlapPair {
  const OverlapPair({
    required this.a,
    required this.b,
    required this.overlapStart,
    required this.overlapEnd,
    required this.overlapSize,
  });

  final String a;
  final String b;
  final String overlapStart;
  final String overlapEnd;
  final int overlapSize;
}

class OverlapGroup {
  const OverlapGroup({
    required this.cidrs,
    required this.rangeStart,
    required this.rangeEnd,
    required this.members,
  });

  final List<String> cidrs;
  final String rangeStart;
  final String rangeEnd;
  final int members;
}

class CidrOverlapResult {
  const CidrOverlapResult({
    required this.rows,
    required this.invalid,
    required this.pairs,
    required this.groups,
    required this.hasOverlap,
    required this.totalValid,
  });

  final List<CidrInputRow> rows;
  final List<String> invalid;
  final List<OverlapPair> pairs;
  final List<OverlapGroup> groups;
  final bool hasOverlap;
  final int totalValid;
}

class _ValidRow {
  _ValidRow(this.row, this.idx);

  final CidrInputRow row;
  final int idx;
}

/// 批量检测网段重叠，并给出连通冲突组（并查集）。
CidrOverlapResult detectCidrOverlaps(String text) {
  final tokens = text
      .split(RegExp(r'[\s,;]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final invalid = <String>[];
  final validRows = <_ValidRow>[];
  final rows = <CidrInputRow>[];
  for (final tok in tokens) {
    final p = parseCidr(tok);
    if (p == null) {
      invalid.add(tok);
      rows.add(
        CidrInputRow(
          input: tok,
          cidr: '',
          prefix: 0,
          start: 0,
          end: 0,
          size: 0,
          valid: false,
        ),
      );
      continue;
    }
    final mask = prefixToMaskInt(p.prefix);
    final network = p.ip & mask;
    final range = cidrRange(network, p.prefix);
    final row = CidrInputRow(
      input: tok,
      cidr: '${intToIpv4(network)}/${p.prefix}',
      prefix: p.prefix,
      start: range.start,
      end: range.end,
      size: range.end - range.start + 1,
      valid: true,
    );
    rows.add(row);
    validRows.add(_ValidRow(row, validRows.length));
  }

  final pairs = <OverlapPair>[];
  final parent = List<int>.generate(validRows.length, (i) => i);
  int find(int x) {
    if (parent[x] == x) return x;
    parent[x] = find(parent[x]);
    return parent[x];
  }

  void union(int a, int b) {
    final ra = find(a);
    final rb = find(b);
    if (ra != rb) parent[rb] = ra;
  }

  for (var i = 0; i < validRows.length; i++) {
    for (var j = i + 1; j < validRows.length; j++) {
      final a = validRows[i].row;
      final b = validRows[j].row;
      final s = a.start > b.start ? a.start : b.start;
      final e = a.end < b.end ? a.end : b.end;
      if (s <= e) {
        pairs.add(
          OverlapPair(
            a: a.cidr,
            b: b.cidr,
            overlapStart: intToIpv4(s),
            overlapEnd: intToIpv4(e),
            overlapSize: e - s + 1,
          ),
        );
        union(i, j);
      }
    }
  }
  final groupMap = <int, List<CidrInputRow>>{};
  for (var i = 0; i < validRows.length; i++) {
    final root = find(i);
    groupMap.putIfAbsent(root, () => []).add(validRows[i].row);
  }
  final groups = <OverlapGroup>[];
  groupMap.forEach((root, members) {
    if (members.length < 2) return;
    var start = members.first.start;
    var end = members.first.end;
    for (final m in members.skip(1)) {
      if (m.start < start) start = m.start;
      if (m.end > end) end = m.end;
    }
    groups.add(
      OverlapGroup(
        cidrs: members.map((m) => m.cidr).toList(),
        rangeStart: intToIpv4(start),
        rangeEnd: intToIpv4(end),
        members: members.length,
      ),
    );
  });
  groups.sort((a, b) => b.members.compareTo(a.members));
  return CidrOverlapResult(
    rows: rows,
    invalid: invalid,
    pairs: pairs,
    groups: groups,
    hasOverlap: pairs.isNotEmpty,
    totalValid: validRows.length,
  );
}

/// 导出重叠检测报告（CSV 文本）。
String overlapReportCsv(CidrOverlapResult r) {
  final lines = <String>['Type,Network A,Network B,Range Start,Range End,Addresses'];
  for (final p in r.pairs) {
    lines.add(['overlap', p.a, p.b, p.overlapStart, p.overlapEnd, '${p.overlapSize}'].join(','));
  }
  for (final g in r.groups) {
    lines.add(
      ['group', g.cidrs.join(' | '), '', g.rangeStart, g.rangeEnd, '${g.members}'].join(','),
    );
  }
  if (r.invalid.isNotEmpty) {
    lines.add(['invalid', r.invalid.join(' | '), '', '', '', ''].join(','));
  }
  return lines.join('\n');
}

const String kCidrOverlapSample =
    '192.168.0.0/24\n192.168.0.0/25\n192.168.0.192/26\n10.0.0.0/8\n10.1.0.0/16\n172.16.0.0/16\nbad-cidr';
