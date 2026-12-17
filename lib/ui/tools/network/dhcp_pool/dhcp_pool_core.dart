// DHCP 地址池规划器：校验地址池范围、网关与排除地址，计算可用地址数。
import '../netaddr.dart';

class DhcpReservedItem {
  const DhcpReservedItem({
    required this.label,
    required this.start,
    required this.end,
    required this.count,
    required this.inPool,
    required this.valid,
  });

  final String label;
  final int start;
  final int end;
  final int count;
  final bool inPool;
  final bool valid;
}

class DhcpPoolResult {
  const DhcpPoolResult({
    required this.cidr,
    required this.prefix,
    required this.network,
    required this.broadcast,
    required this.subnetSize,
    required this.gateway,
    required this.gatewayValid,
    required this.poolStart,
    required this.poolEnd,
    required this.poolSize,
    required this.reservedInPool,
    required this.usable,
    required this.reserved,
    required this.errors,
    required this.warnings,
    required this.invalidExclusions,
  });

  final String cidr;
  final int prefix;
  final String network;
  final String broadcast;
  final int subnetSize;
  final String gateway;
  final bool gatewayValid;
  final String poolStart;
  final String poolEnd;
  final int poolSize;
  final int reservedInPool;
  final int usable;
  final List<DhcpReservedItem> reserved;
  final List<String> errors;
  final List<String> warnings;
  final List<String> invalidExclusions;
}

/// 计算 DHCP 地址池可用容量与冲突。
DhcpPoolResult planDhcpPool({
  required String cidr,
  required String gateway,
  required String start,
  required String end,
  String excludedText = '',
}) {
  final errors = <String>[];
  final warnings = <String>[];
  final invalidExclusions = <String>[];
  final reserved = <DhcpReservedItem>[];
  final base = DhcpPoolResult(
    cidr: '',
    prefix: 0,
    network: '',
    broadcast: '',
    subnetSize: 0,
    gateway: gateway.trim(),
    gatewayValid: false,
    poolStart: start.trim(),
    poolEnd: end.trim(),
    poolSize: 0,
    reservedInPool: 0,
    usable: 0,
    reserved: reserved,
    errors: errors,
    warnings: warnings,
    invalidExclusions: invalidExclusions,
  );
  final p = parseCidr(cidr.trim());
  if (p == null) {
    errors.add('invalidCidr');
    return base;
  }
  final mask = prefixToMaskInt(p.prefix);
  final netInt = p.ip & mask;
  final range = cidrRange(netInt, p.prefix);
  final netStart = range.start;
  final netEnd = range.end;
  final cidrNorm = '${intToIpv4(netInt)}/${p.prefix}';
  final subnetSize = netEnd - netStart + 1;
  if (p.prefix >= 31) warnings.add('smallSubnet');
  final gw = parseIpv4Int(gateway.trim());
  var gatewayValid = false;
  if (gw == null || gw < netStart || gw > netEnd) {
    errors.add('invalidGateway');
  } else if (gw == netStart || gw == netEnd) {
    errors.add('gatewayIsNetworkOrBroadcast');
  } else {
    gatewayValid = true;
  }
  final s = parseIpv4Int(start.trim());
  final e = parseIpv4Int(end.trim());
  var poolSize = 0;
  if (s == null || e == null) {
    errors.add('invalidRange');
  } else if (s > e) {
    errors.add('rangeReversed');
  } else if (s < netStart || e > netEnd) {
    errors.add('rangeOutsideSubnet');
  } else {
    poolSize = e - s + 1;
    if (s == netStart || e == netEnd) errors.add('poolIncludesNetworkOrBroadcast');
    if (s == e && s == netStart) errors.add('emptyPool');
  }
  final intervals = <List<int>>[];
  if (gatewayValid && gw != null) {
    final inPool = poolSize > 0 && s != null && e != null && gw >= s && gw <= e;
    reserved.add(
      DhcpReservedItem(
        label: 'gateway ${intToIpv4(gw)}',
        start: gw,
        end: gw,
        count: 1,
        inPool: inPool,
        valid: true,
      ),
    );
    if (inPool) intervals.add([gw, gw]);
  }
  for (final raw in excludedText.split(RegExp(r'[\s,;]+'))) {
    final token = raw.trim();
    if (token.isEmpty) continue;
    final cp = parseCidr(token);
    if (cp == null) {
      invalidExclusions.add(token);
      continue;
    }
    final cm = prefixToMaskInt(cp.prefix);
    final cn = cp.ip & cm;
    final cr = cidrRange(cn, cp.prefix);
    final valid = cr.start >= netStart && cr.end <= netEnd;
    if (!valid) warnings.add('exclusionOutsideSubnet:$token');
    final inPool =
        poolSize > 0 && s != null && e != null && cr.start <= e && cr.end >= s;
    if (!valid) {
      reserved.add(
        DhcpReservedItem(
          label: token,
          start: cr.start,
          end: cr.end,
          count: cr.end - cr.start + 1,
          inPool: false,
          valid: false,
        ),
      );
      continue;
    }
    reserved.add(
      DhcpReservedItem(
        label: token,
        start: cr.start,
        end: cr.end,
        count: cr.end - cr.start + 1,
        inPool: inPool,
        valid: true,
      ),
    );
    if (inPool) {
      final cs = cr.start > s ? cr.start : s;
      final ce = cr.end < e ? cr.end : e;
      if (cs <= ce) intervals.add([cs, ce]);
    }
  }
  final clipped = intervals
      .map((r) => [r[0], r[1]])
      .where((r) => s != null && e != null && r[0] >= s && r[1] <= e)
      .toList()
    ..sort((a, b) => a[0].compareTo(b[0]));
  final merged = <List<int>>[];
  for (final r in clipped) {
    if (merged.isNotEmpty && r[0] <= merged.last[1] + 1) {
      if (r[1] > merged.last[1]) merged.last[1] = r[1];
    } else {
      merged.add([r[0], r[1]]);
    }
  }
  var reservedInPool = 0;
  for (final r in merged) {
    reservedInPool += r[1] - r[0] + 1;
  }
  final usable = poolSize - reservedInPool;
  return DhcpPoolResult(
    cidr: cidrNorm,
    prefix: p.prefix,
    network: intToIpv4(netStart),
    broadcast: intToIpv4(netEnd),
    subnetSize: subnetSize,
    gateway: gateway.trim(),
    gatewayValid: gatewayValid,
    poolStart: start.trim(),
    poolEnd: end.trim(),
    poolSize: poolSize,
    reservedInPool: reservedInPool,
    usable: usable < 0 ? 0 : usable,
    reserved: reserved,
    errors: errors,
    warnings: warnings,
    invalidExclusions: invalidExclusions,
  );
}

const List<String> kDhcpErrorOrder = [
  'invalidCidr',
  'invalidGateway',
  'gatewayIsNetworkOrBroadcast',
  'invalidRange',
  'rangeReversed',
  'rangeOutsideSubnet',
  'poolIncludesNetworkOrBroadcast',
  'emptyPool',
];

/// 预留段转 CIDR 列表（供展示）。
List<String> reservedToCidrs(DhcpPoolResult r) {
  final out = <String>[];
  for (final item in r.reserved) {
    if (!item.inPool) continue;
    for (final c in rangeToCidrs(item.start, item.end)) {
      out.add('${intToIpv4(c.network)}/${c.prefix}');
    }
  }
  return out;
}

const String kDhcpSampleCidr = '192.168.10.0/24';
const String kDhcpSampleGateway = '192.168.10.1';
const String kDhcpSampleStart = '192.168.10.100';
const String kDhcpSampleEnd = '192.168.10.200';
const String kDhcpSampleExcluded = '192.168.10.150\n192.168.10.151\n192.168.10.160/30';
