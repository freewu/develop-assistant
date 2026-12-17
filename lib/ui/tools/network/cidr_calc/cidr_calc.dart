// CIDR 计算器纯逻辑层：IPv4/CIDR 解析与网段计算。

/// IPv4 解析结果：4 段 [a, b, c, d]，非法返回 null。
List<int>? parseIpv4(String s) {
  final m = RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$')
      .firstMatch(s.trim());
  if (m == null) return null;
  final parts = [for (var i = 1; i <= 4; i++) int.parse(m.group(i)!)];
  if (parts.any((p) => p < 0 || p > 255)) return null;
  return parts;
}

int ipToU32(List<int> parts) =>
    ((parts[0] << 24) | (parts[1] << 16) | (parts[2] << 8) | parts[3]) &
    0xffffffff;

String u32ToIp(int u) =>
    [(u >> 24) & 0xff, (u >> 16) & 0xff, (u >> 8) & 0xff, u & 0xff].join('.');

class ParsedCidr {
  const ParsedCidr(this.ip, this.prefix);

  final List<int> ip;
  final int prefix;
}

/// 解析 CIDR 或纯 IP（无 / 前缀时按 /32 处理）；非法返回 null。
ParsedCidr? parseCidr(String input) {
  final s = input.trim();
  if (s.isEmpty) return null;
  var ipPart = s;
  var prefix = 32;
  final slash = s.indexOf('/');
  if (slash >= 0) {
    ipPart = s.substring(0, slash);
    final pStr = s.substring(slash + 1).trim();
    if (!RegExp(r'^\d{1,2}$').hasMatch(pStr)) return null;
    prefix = int.parse(pStr);
    if (prefix < 0 || prefix > 32) return null;
  }
  final ip = parseIpv4(ipPart);
  if (ip == null) return null;
  return ParsedCidr(ip, prefix);
}

class CidrResult {
  const CidrResult({
    required this.input,
    required this.ip,
    required this.prefix,
    required this.mask,
    required this.wildcard,
    required this.network,
    required this.broadcast,
    required this.totalHosts,
    required this.usableHosts,
    required this.firstHost,
    required this.lastHost,
    required this.nature,
  });

  final String input;
  final String ip;
  final int prefix;
  final String mask;
  final String wildcard;
  final String network;
  final String broadcast;
  final int totalHosts;
  final int usableHosts;
  final String? firstHost;
  final String? lastHost;

  /// 网段性质代码列表，由文案层翻译。
  final List<String> nature;
}

/// 网段分类（基于网段起始地址），返回性质代码。
List<String> classifyNetwork(int networkU) {
  bool inNet(int u, int bits) =>
      (networkU >> (32 - bits)) == (u >> (32 - bits));
  final list = <String>[];
  if (inNet(0x0a000000, 8)) {
    list.add('private10');
  } else if (inNet(0xac100000, 12)) {
    list.add('private172');
  } else if (inNet(0xc0a80000, 16)) {
    list.add('private192');
  }
  if (inNet(0x7f000000, 8)) list.add('loopback');
  if (inNet(0xa9fe0000, 16)) list.add('linkLocal');
  if (inNet(0x64400000, 10)) list.add('cgnat');
  if (inNet(0xc0000200, 24)) list.add('testNet1');
  if (inNet(0xc6336400, 24)) list.add('testNet2');
  if (inNet(0xcb007100, 24)) list.add('testNet3');
  if (inNet(0xe0000000, 4)) list.add('multicast');
  if (inNet(0xf0000000, 4)) list.add('reserved');
  if (networkU == 0xffffffff) list.add('broadcast');
  if (list.isEmpty) list.add('public');
  return list;
}

/// 计算 CIDR 网段信息；非法输入返回 null。
CidrResult? calcCidr(String input) {
  final parsed = parseCidr(input);
  if (parsed == null) return null;
  final ip = parsed.ip;
  final prefix = parsed.prefix;
  final ipU = ipToU32(ip);
  final hostBits = 32 - prefix;
  final mask = prefix == 0 ? 0 : (0xffffffff << hostBits) & 0xffffffff;
  final networkU = ipU & mask;
  final broadcastU = prefix == 32
      ? networkU
      : (networkU | (~mask & 0xffffffff)) & 0xffffffff;
  final totalHosts = 1 << hostBits;
  final usableHosts = prefix <= 30 ? totalHosts - 2 : totalHosts;
  String? firstHost;
  String? lastHost;
  if (hostBits >= 1) {
    if (prefix == 31) {
      firstHost = u32ToIp(broadcastU - 1);
      lastHost = u32ToIp(networkU + 1);
    } else {
      firstHost = u32ToIp(networkU + 1);
      lastHost = u32ToIp(broadcastU - 1);
    }
  }
  return CidrResult(
    input: '${u32ToIp(ipU)}/$prefix',
    ip: u32ToIp(ipU),
    prefix: prefix,
    mask: u32ToIp(mask),
    wildcard: u32ToIp(~mask & 0xffffffff),
    network: u32ToIp(networkU),
    broadcast: u32ToIp(broadcastU),
    totalHosts: totalHosts,
    usableHosts: usableHosts,
    firstHost: firstHost,
    lastHost: lastHost,
    nature: classifyNetwork(networkU),
  );
}

class CidrPreset {
  const CidrPreset(this.label, this.cidr);
  final String label;
  final String cidr;
}

const kCidrPresets = <CidrPreset>[
  CidrPreset('A', '10.0.0.0/8'),
  CidrPreset('B', '172.16.0.0/16'),
  CidrPreset('C', '192.168.1.0/24'),
  CidrPreset('Host', '203.0.113.25/32'),
  CidrPreset('P2P', '198.51.100.4/30'),
];
