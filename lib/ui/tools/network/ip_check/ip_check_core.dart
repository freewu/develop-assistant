// 公网/私网 IP 判断：判断 IPv4 是公网、私网还是 CGNAT 等特殊段。
import '../netaddr.dart';

class IpClassification {
  const IpClassification({
    required this.input,
    required this.ip,
    required this.category,
    required this.range,
    required this.rfc,
  });

  final String input;
  final String ip;
  final String category;
  final String range;
  final String rfc;
}

class _SpecialRange {
  const _SpecialRange(this.cidr, this.start, this.end, this.category, this.rfc);

  final String cidr;
  final int start;
  final int end;
  final String category;
  final String rfc;
}

final List<_SpecialRange> _specialRanges = [
  _SpecialRange('0.0.0.0/8', parseIpv4Int('0.0.0.0')!, parseIpv4Int('0.255.255.255')!, 'reserved', 'RFC 1122'),
  _SpecialRange('10.0.0.0/8', parseIpv4Int('10.0.0.0')!, parseIpv4Int('10.255.255.255')!, 'private', 'RFC 1918'),
  _SpecialRange('100.64.0.0/10', parseIpv4Int('100.64.0.0')!, parseIpv4Int('100.127.255.255')!, 'cgnat', 'RFC 6598'),
  _SpecialRange('127.0.0.0/8', parseIpv4Int('127.0.0.0')!, parseIpv4Int('127.255.255.255')!, 'loopback', 'RFC 1122'),
  _SpecialRange('169.254.0.0/16', parseIpv4Int('169.254.0.0')!, parseIpv4Int('169.254.255.255')!, 'link-local', 'RFC 3927'),
  _SpecialRange('172.16.0.0/12', parseIpv4Int('172.16.0.0')!, parseIpv4Int('172.31.255.255')!, 'private', 'RFC 1918'),
  _SpecialRange('192.0.0.0/24', parseIpv4Int('192.0.0.0')!, parseIpv4Int('192.0.0.255')!, 'reserved', 'RFC 6890'),
  _SpecialRange('192.0.2.0/24', parseIpv4Int('192.0.2.0')!, parseIpv4Int('192.0.2.255')!, 'documentation', 'RFC 5737'),
  _SpecialRange('192.168.0.0/16', parseIpv4Int('192.168.0.0')!, parseIpv4Int('192.168.255.255')!, 'private', 'RFC 1918'),
  _SpecialRange('198.18.0.0/15', parseIpv4Int('198.18.0.0')!, parseIpv4Int('198.19.255.255')!, 'benchmark', 'RFC 2544'),
  _SpecialRange('198.51.100.0/24', parseIpv4Int('198.51.100.0')!, parseIpv4Int('198.51.100.255')!, 'documentation', 'RFC 5737'),
  _SpecialRange('203.0.113.0/24', parseIpv4Int('203.0.113.0')!, parseIpv4Int('203.0.113.255')!, 'documentation', 'RFC 5737'),
  _SpecialRange('224.0.0.0/4', parseIpv4Int('224.0.0.0')!, parseIpv4Int('239.255.255.255')!, 'multicast', 'RFC 5771'),
  _SpecialRange('240.0.0.0/4', parseIpv4Int('240.0.0.0')!, parseIpv4Int('255.255.255.254')!, 'reserved', 'RFC 1112'),
  _SpecialRange('255.255.255.255/32', parseIpv4Int('255.255.255.255')!, parseIpv4Int('255.255.255.255')!, 'broadcast', 'RFC 919'),
];

/// 判断单个 IPv4 地址类别。
IpClassification classifyIpv4(String input) {
  final trimmed = input.trim();
  final value = parseIpv4Int(trimmed);
  if (value == null) {
    return IpClassification(
      input: trimmed,
      ip: trimmed,
      category: 'invalid',
      range: '',
      rfc: '',
    );
  }
  for (final r in _specialRanges) {
    if (value >= r.start && value <= r.end) {
      return IpClassification(
        input: trimmed,
        ip: intToIpv4(value),
        category: r.category,
        range: r.cidr,
        rfc: r.rfc,
      );
    }
  }
  return IpClassification(
    input: trimmed,
    ip: intToIpv4(value),
    category: 'public',
    range: 'rest',
    rfc: 'IANA',
  );
}

class IpCheckBatchResult {
  const IpCheckBatchResult({
    required this.rows,
    required this.summary,
    required this.invalid,
  });

  final List<IpClassification> rows;
  final Map<String, int> summary;
  final List<String> invalid;
}

/// 批量判断 IPv4 类别。
IpCheckBatchResult classifyIpv4Batch(String text) {
  final tokens = text
      .split(RegExp(r'[\s,;]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final rows = tokens.map(classifyIpv4).toList();
  final summary = <String, int>{};
  for (final r in rows) {
    summary[r.category] = (summary[r.category] ?? 0) + 1;
  }
  final invalid = rows
      .where((r) => r.category == 'invalid')
      .map((r) => r.input)
      .toList();
  return IpCheckBatchResult(rows: rows, summary: summary, invalid: invalid);
}

const List<String> kIpCategories = [
  'public',
  'private',
  'cgnat',
  'loopback',
  'link-local',
  'multicast',
  'broadcast',
  'documentation',
  'benchmark',
  'reserved',
  'invalid',
];

const String kIpCheckSample =
    '8.8.8.8\n192.168.1.1\n10.0.0.1\n172.16.0.1\n100.64.0.1\n127.0.0.1\n169.254.1.1\n224.0.0.1\n192.0.2.1\n198.18.0.1\n255.255.255.255\n999.1.1.1';
