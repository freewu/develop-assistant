// 网络工具公共逻辑：IPv4 / IPv6 / CIDR 解析与网段计算（纯函数，无 Flutter 依赖）。
// 由 magic-tools 的 src/lib/netaddr.ts 移植。

/// 解析 IPv4 点分十进制；非法返回 null（拒绝前导零 / 空段 / 越界）。
List<int>? parseIpv4(String s) {
  final text = s.trim();
  final parts = text.split('.');
  if (parts.length != 4) return null;
  final out = <int>[];
  for (final p in parts) {
    if (!RegExp(r'^\d{1,3}$').hasMatch(p)) return null;
    if (p.length > 1 && p.startsWith('0')) return null;
    final n = int.parse(p);
    if (n < 0 || n > 255) return null;
    out.add(n);
  }
  return out;
}

int ipv4ToInt(List<int> p) =>
    ((p[0] << 24) | (p[1] << 16) | (p[2] << 8) | p[3]) & 0xffffffff;

String intToIpv4(int n) {
  final v = n & 0xffffffff;
  return '${(v >> 24) & 0xff}.${(v >> 16) & 0xff}.${(v >> 8) & 0xff}.${v & 0xff}';
}

int? parseIpv4Int(String s) {
  final p = parseIpv4(s);
  return p == null ? null : ipv4ToInt(p);
}

/// 前缀长度 -> 32 位子网掩码（无符号整数）。
int prefixToMaskInt(int prefix) =>
    prefix <= 0 ? 0 : (0xffffffff << (32 - prefix)) & 0xffffffff;

/// 前缀长度 -> 通配符掩码（无符号整数）。
int prefixToWildcardInt(int prefix) => (~prefixToMaskInt(prefix)) & 0xffffffff;

String intToBinary32(int n) =>
    (n & 0xffffffff).toRadixString(2).padLeft(32, '0');

/// 掩码转前缀长度；非连续 1 掩码返回 null。
int? maskToPrefix(int mask) {
  final inv = (~(mask & 0xffffffff)) & 0xffffffff;
  // 通配符（尾部连续 1）检查：inv 形如 2^k - 1 则连续。
  if (((inv & ((inv + 1) & 0xffffffff)) & 0xffffffff) != 0) return null;
  return 32 - inv.bitLength;
}

/// 解析单个前缀 / 掩码 token（前缀数字 / 点分掩码）；非法返回 null。
int? parsePrefixToken(String token) {
  final t = token.trim().replaceFirst(RegExp(r'^/'), '');
  if (t.isEmpty) return null;
  if (RegExp(r'^\d{1,2}$').hasMatch(t)) {
    final p = int.parse(t);
    return p >= 0 && p <= 32 ? p : null;
  }
  final p = parseIpv4(t);
  if (p == null) return null;
  return maskToPrefix(ipv4ToInt(p));
}

class ParsedCidr {
  const ParsedCidr(this.ip, this.prefix);

  final int ip;
  final int prefix;
}

/// 解析 CIDR（"ip/prefix" 或 "ip/掩码" 或纯 IP 按 /32）。
ParsedCidr? parseCidr(String input) {
  final s = input.trim();
  if (s.isEmpty) return null;
  final slash = s.indexOf('/');
  if (slash >= 0) {
    final ipInt = parseIpv4Int(s.substring(0, slash));
    if (ipInt == null) return null;
    final prefix = parsePrefixToken(s.substring(slash + 1));
    if (prefix == null) return null;
    return ParsedCidr(ipInt, prefix);
  }
  final ipInt = parseIpv4Int(s);
  if (ipInt == null) return null;
  return ParsedCidr(ipInt, 32);
}

class SubnetInfo {
  const SubnetInfo({
    required this.ip,
    required this.prefix,
    required this.mask,
    required this.wildcard,
    required this.networkInt,
    required this.broadcastInt,
    required this.network,
    required this.broadcast,
    required this.first,
    required this.last,
    required this.total,
    required this.usable,
  });

  final String ip;
  final int prefix;
  final String mask;
  final String wildcard;
  final int networkInt;
  final int broadcastInt;
  final String network;
  final String broadcast;
  final String? first;
  final String? last;
  final int total;
  final int usable;
}

/// 由 IP（整数）与前缀长度计算网段各项信息。
SubnetInfo subnetInfo(int ipInt, int prefix) {
  final maskInt = prefixToMaskInt(prefix);
  final size = 1 << (32 - prefix);
  final networkInt = (ipInt & maskInt) & 0xffffffff;
  final broadcastInt = (networkInt + size - 1) & 0xffffffff;
  var usable = size - 2;
  if (prefix == 32) {
    usable = 1;
  } else if (prefix == 31) {
    usable = 2;
  }
  if (usable < 0) usable = 0;
  final firstInt = prefix >= 31 ? networkInt : networkInt + 1;
  final lastInt = prefix >= 31 ? broadcastInt : broadcastInt - 1;
  return SubnetInfo(
    ip: intToIpv4(ipInt),
    prefix: prefix,
    mask: intToIpv4(maskInt),
    wildcard: intToIpv4(prefixToWildcardInt(prefix)),
    networkInt: networkInt,
    broadcastInt: broadcastInt,
    network: intToIpv4(networkInt),
    broadcast: intToIpv4(broadcastInt),
    first: intToIpv4(firstInt),
    last: intToIpv4(lastInt),
    total: size,
    usable: usable,
  );
}

/// 判断 ip 是否落在 network/prefix 内。
bool ipInCidr(int ipInt, int networkInt, int prefix) {
  final mask = prefixToMaskInt(prefix);
  return ((ipInt & mask) & 0xffffffff) == ((networkInt & mask) & 0xffffffff);
}

class IntRange {
  const IntRange(this.start, this.end);

  final int start;
  final int end;
}

/// 网段 -> 闭区间 [start, end]。
IntRange cidrRange(int networkInt, int prefix) {
  final size = 1 << (32 - prefix);
  final start = (networkInt & prefixToMaskInt(prefix)) & 0xffffffff;
  return IntRange(start, start + size - 1);
}

class CidrPair {
  const CidrPair(this.network, this.prefix);

  final int network;
  final int prefix;
}

/// 闭区间 -> 最小 CIDR 列表（二进制拆分）。
List<CidrPair> rangeToCidrs(int start, int end) {
  final out = <CidrPair>[];
  var cur = start & 0xffffffff;
  final last = end & 0xffffffff;
  if (cur > last) return out;
  while (cur <= last) {
    final rem = last - cur + 1;
    var maxSize = 1 << (rem.bitLength - 1);
    if (cur != 0) {
      final lowbit = cur & (-cur);
      if (lowbit < maxSize) maxSize = lowbit;
    }
    while (maxSize > rem) {
      maxSize ~/= 2;
    }
    final prefix = 32 - (maxSize.bitLength - 1);
    out.add(CidrPair(cur & 0xffffffff, prefix));
    cur += maxSize;
  }
  return out;
}

/// 合并 / 汇总多个 CIDR 为最小 CIDR 列表。
List<CidrPair> summarizeCidrs(List<CidrPair> list) {
  if (list.isEmpty) return <CidrPair>[];
  final ranges = list.map((c) => cidrRange(c.network, c.prefix)).toList()
    ..sort((a, b) {
      final c = a.start.compareTo(b.start);
      return c != 0 ? c : a.end.compareTo(b.end);
    });
  final merged = <IntRange>[];
  for (final r in ranges) {
    if (merged.isNotEmpty && r.start <= merged.last.end + 1) {
      if (r.end > merged.last.end) {
        merged[merged.length - 1] = IntRange(merged.last.start, r.end);
      }
    } else {
      merged.add(IntRange(r.start, r.end));
    }
  }
  return merged.expand((r) => rangeToCidrs(r.start, r.end)).toList();
}

// ---------- IPv6 ----------

/// 解析 IPv6 为 128 位 BigInt；非法返回 null（支持 :: 与内嵌 IPv4）。
BigInt? parseIpv6(String input) {
  var s = input.trim().toLowerCase();
  if (s.isEmpty) return null;
  if (s.startsWith('[') && s.endsWith(']')) {
    s = s.substring(1, s.length - 1);
  }
  final v4Match = RegExp(
    r'^(.*:)(\d{1,3}(?:\.\d{1,3}){3})$',
  ).firstMatch(s);
  if (v4Match != null) {
    final v4 = parseIpv4(v4Match.group(2)!);
    if (v4 == null) return null;
    final hi = ((v4[0] << 8) | v4[1]).toRadixString(16);
    final lo = ((v4[2] << 8) | v4[3]).toRadixString(16);
    s = '${v4Match.group(1)}$hi:$lo';
  }
  final halves = s.split('::');
  if (halves.length > 2) return null;
  List<String>? parseGroups(String part) {
    if (part.isEmpty) return <String>[];
    final arr = part.split(':');
    for (final g in arr) {
      if (!RegExp(r'^[0-9a-f]{1,4}$').hasMatch(g)) return null;
    }
    return arr;
  }

  late List<String> groups;
  if (halves.length == 2) {
    final left = parseGroups(halves[0]);
    final right = parseGroups(halves[1]);
    if (left == null || right == null) return null;
    final fill = 8 - left.length - right.length;
    if (fill < 1) return null;
    groups = [...left, ...List<String>.filled(fill, '0'), ...right];
  } else {
    final all = parseGroups(s);
    if (all == null || all.length != 8) return null;
    groups = all;
  }
  if (groups.length != 8) return null;
  var v = BigInt.zero;
  for (final g in groups) {
    v = (v << 16) | BigInt.parse(g, radix: 16);
  }
  return v;
}

/// BigInt -> IPv6 展开写法（8 组 4 位）。
String formatIpv6Full(BigInt v) {
  final groups = <String>[];
  for (var i = 7; i >= 0; i--) {
    final part = ((v >> (i * 16)) & BigInt.from(0xffff)).toRadixString(16);
    groups.add(part.padLeft(4, '0'));
  }
  return groups.join(':');
}

/// BigInt -> IPv6 RFC 5952 压缩写法。
String formatIpv6Compressed(BigInt v) {
  final groups = <String>[];
  for (var i = 7; i >= 0; i--) {
    groups.add(((v >> (i * 16)) & BigInt.from(0xffff)).toRadixString(16));
  }
  var bestStart = -1;
  var bestLen = 0;
  var i = 0;
  while (i < 8) {
    if (groups[i] != '0') {
      i++;
      continue;
    }
    var j = i;
    while (j < 8 && groups[j] == '0') {
      j++;
    }
    if (j - i > bestLen) {
      bestLen = j - i;
      bestStart = i;
    }
    i = j;
  }
  if (bestLen < 2) return groups.join(':');
  final left = groups.sublist(0, bestStart).join(':');
  final right = groups.sublist(bestStart + bestLen).join(':');
  return '$left::$right';
}

/// IPv6 前缀掩码 BigInt。
BigInt ipv6Mask(int prefix) {
  if (prefix <= 0) return BigInt.zero;
  final all = (BigInt.one << 128) - BigInt.one;
  return all ^ ((BigInt.one << (128 - prefix)) - BigInt.one);
}

class ParsedIpv6Cidr {
  const ParsedIpv6Cidr(this.value, this.prefix);

  final BigInt value;
  final int prefix;
}

ParsedIpv6Cidr? parseIpv6Cidr(String input) {
  final s = input.trim();
  final slash = s.lastIndexOf('/');
  if (slash < 0) {
    final v = parseIpv6(s);
    return v == null ? null : ParsedIpv6Cidr(v, 128);
  }
  final v = parseIpv6(s.substring(0, slash));
  if (v == null) return null;
  final pStr = s.substring(slash + 1).trim();
  if (!RegExp(r'^\d{1,3}$').hasMatch(pStr)) return null;
  final prefix = int.parse(pStr);
  if (prefix < 0 || prefix > 128) return null;
  return ParsedIpv6Cidr(v, prefix);
}
