// 路由汇总计算器：输入多个网段，计算可汇总的最小 CIDR 路由。
import '../netaddr.dart';

class RouteSummaryRow {
  const RouteSummaryRow({
    required this.input,
    required this.network,
    required this.prefix,
    required this.cidr,
    required this.start,
    required this.end,
    required this.total,
  });

  final String input;
  final String network;
  final int prefix;
  final String cidr;
  final String start;
  final String end;
  final int total;
}

class RouteSumSummaryRow {
  const RouteSumSummaryRow({
    required this.network,
    required this.prefix,
    required this.cidr,
    required this.start,
    required this.end,
    required this.total,
  });

  final String network;
  final int prefix;
  final String cidr;
  final String start;
  final String end;
  final int total;
}

class RouteSumResult {
  const RouteSumResult({
    required this.inputRows,
    required this.invalid,
    required this.summary,
    required this.coveredAddresses,
    required this.summaryAddresses,
  });

  final List<RouteSummaryRow> inputRows;
  final List<String> invalid;
  final List<RouteSumSummaryRow> summary;
  final int coveredAddresses;
  final int summaryAddresses;
}

/// 解析并汇总列表。
RouteSumResult summarizeRoutes(String text) {
  final tokens = text
      .split(RegExp(r'[\s,;]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final inputRows = <RouteSummaryRow>[];
  final invalid = <String>[];
  final parsedList = <CidrPair>[];
  for (final tok in tokens) {
    final p = parseCidr(tok);
    if (p == null) {
      invalid.add(tok);
      continue;
    }
    final mask = prefixToMaskInt(p.prefix);
    final networkInt = (p.ip & mask) & 0xffffffff;
    final range = cidrRange(networkInt, p.prefix);
    final total = 1 << (32 - p.prefix);
    inputRows.add(
      RouteSummaryRow(
        input: tok,
        network: intToIpv4(networkInt),
        prefix: p.prefix,
        cidr: '${intToIpv4(networkInt)}/${p.prefix}',
        start: intToIpv4(range.start),
        end: intToIpv4(range.end),
        total: total,
      ),
    );
    parsedList.add(CidrPair(networkInt, p.prefix));
  }
  final merged = summarizeCidrs(parsedList);
  final summary = <RouteSumSummaryRow>[];
  for (final c in merged) {
    final range = cidrRange(c.network, c.prefix);
    final total = 1 << (32 - c.prefix);
    summary.add(
      RouteSumSummaryRow(
        network: intToIpv4(c.network),
        prefix: c.prefix,
        cidr: '${intToIpv4(c.network)}/${c.prefix}',
        start: intToIpv4(range.start),
        end: intToIpv4(range.end),
        total: total,
      ),
    );
  }
  final summaryAddresses = summary.fold<int>(0, (acc, s) => acc + s.total);
  return RouteSumResult(
    inputRows: inputRows,
    invalid: invalid,
    summary: summary,
    coveredAddresses: summaryAddresses,
    summaryAddresses: summaryAddresses,
  );
}

const String kRouteSumSample = '''192.168.0.0/24
192.168.1.0/24
192.168.2.0/24
192.168.3.0/24
10.0.0.0/25
10.0.0.128/25''';
