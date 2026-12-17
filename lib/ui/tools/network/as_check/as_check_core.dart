// AS 号校验：校验 16/32 位 AS 号范围，区分公有/私有，生成 BGP 配置。
class AsRow {
  const AsRow({
    required this.raw,
    required this.valid,
    required this.asn,
    required this.kind,
    required this.asplain,
    required this.asdot,
    required this.note,
  });

  final String raw;
  final bool valid;
  final int? asn;
  final String kind;
  final String asplain;
  final String asdot;
  final String note;
}

const int kAsMax = 0xffffffff;

/// 解析 AS 号：支持 1234 / AS1234 / asdot (1.10)。
int? parseAsn(String raw) {
  var s = raw.trim().toUpperCase();
  if (s.isEmpty) return null;
  if (s.startsWith('AS') && s.length > 2 && s[2] != '.' && s[2] != '-' && s[2] != '.') {
    s = s.substring(2);
  } else if (s.startsWith('AS')) {
    s = s.substring(2);
  }
  if (RegExp(r'^\d+$').hasMatch(s)) {
    final n = int.tryParse(s);
    if (n == null || n < 0 || n > kAsMax) return null;
    return n;
  }
  final dot = RegExp(r'^(\d+)\.(\d+)$').firstMatch(s);
  if (dot != null) {
    final hi = int.parse(dot.group(1)!);
    final lo = int.parse(dot.group(2)!);
    if (hi < 0 || hi > 65535 || lo < 0 || lo > 65535) return null;
    return hi * 65536 + lo;
  }
  return null;
}

/// asn -> asdot (high.low)。
String toAsdot(int asn) {
  final hi = asn ~/ 65536;
  final lo = asn % 65536;
  return '$hi.$lo';
}

AsRow _row(String trimmed, int? asn, String kind, String note, bool valid) => AsRow(
  raw: trimmed,
  valid: valid,
  asn: asn,
  kind: kind,
  asplain: asn?.toString() ?? '',
  asdot: asn == null ? '' : toAsdot(asn),
  note: note,
);

AsRow checkAsn(String raw) {
  final trimmed = raw.trim();
  final asn = parseAsn(trimmed);
  if (asn == null) {
    return _row(trimmed, asn, 'invalid', 'AS 号格式或范围无效 (可接受 1234、AS1234 或 asdot 1.10)', false);
  }
  if (asn == 0) return _row(trimmed, asn, 'reserved', 'AS 0 为保留值, 不可用于 BGP 路由', false);
  if (asn == 23456) return _row(trimmed, asn, 'reserved', 'AS 23456 为 AS_TRANS, 用于 32 位 AS 过渡', false);
  if (asn == kAsMax) return _row(trimmed, asn, 'reserved', 'AS 4294967295 为保留值', false);
  if (asn >= 64512 && asn <= 65534) return _row(trimmed, asn, 'private', '16 位私有 AS (64512-65534)', true);
  if (asn >= 64496 && asn <= 64511) return _row(trimmed, asn, 'documentation', '文档示例保留范围 (RFC 5398: 64496-64511)', true);
  if (asn == 65535) return _row(trimmed, asn, 'reserved', 'AS 65535 为保留值', false);
  if (asn >= 65536 && asn <= 65551) return _row(trimmed, asn, 'documentation', '32 位文档示例保留范围 (RFC 5398: 65536-65551)', true);
  if (asn >= 4200000000 && asn <= 4294967294) return _row(trimmed, asn, 'private', '32 位私有 AS (4200000000-4294967294)', true);
  if (asn >= 65536) return _row(trimmed, asn, 'public', '32 位公有 AS', true);
  return _row(trimmed, asn, 'public', '16 位公有 AS (1-64511)', true);
}

class AsBatchResult {
  const AsBatchResult({
    required this.rows,
    required this.valid,
    required this.invalid,
    required this.privateCount,
  });

  final List<AsRow> rows;
  final int valid;
  final int invalid;
  final int privateCount;
}

AsBatchResult checkAsBatch(String text) {
  final tokens = text
      .split(RegExp(r'[\s,;]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final rows = tokens.map(checkAsn).toList();
  return AsBatchResult(
    rows: rows,
    valid: rows.where((r) => r.valid).length,
    invalid: rows.where((r) => r.kind == 'invalid' || r.kind == 'reserved').length,
    privateCount: rows.where((r) => r.kind == 'private').length,
  );
}

/// 生成 BGP 配置参考（Cisco / 华为）。
String buildBgpConfig(int asn, String peerIp, String vendor) {
  if (vendor == 'cisco') {
    return [
      'router bgp $asn',
      ' bgp router-id $peerIp',
      ' neighbor $peerIp remote-as $asn',
      ' network 203.0.113.0 mask 255.255.255.0',
    ].join('\n');
  }
  return [
    'bgp $asn',
    ' router-id $peerIp',
    ' peer $peerIp as-number $asn',
    ' network 203.0.113.0 255.255.255.0',
  ].join('\n');
}

const String kAsSample = '65001\nAS64512\n23456\n4200000000\n1.10\n4294967295\n99999999999';
