// IP 子网计算器：输入 IP 与掩码/前缀，计算网络地址、广播地址与可用主机范围。
import '../netaddr.dart';

class SubnetCalcResult extends SubnetInfo {
  const SubnetCalcResult({
    required super.ip,
    required super.prefix,
    required super.mask,
    required super.wildcard,
    required super.networkInt,
    required super.broadcastInt,
    required super.network,
    required super.broadcast,
    required super.first,
    required super.last,
    required super.total,
    required super.usable,
    required this.ipInt,
    required this.prefixBits,
    required this.networkBits,
    required this.broadcastBits,
    required this.networkClass,
  });

  final int ipInt;
  final String prefixBits;
  final String networkBits;
  final String broadcastBits;
  final String networkClass;
}

/// 按首字节判断传统 A/B/C/D/E 类。
String ipClassOf(int ipInt) {
  final first = (ipInt >> 24) & 0xff;
  if (first < 128) return 'A';
  if (first < 192) return 'B';
  if (first < 224) return 'C';
  if (first < 240) return 'D (multicast)';
  return 'E (reserved)';
}

/// 计算子网信息：input 支持 "192.168.1.10/24" / 纯 IP（用 mask 参数）。
SubnetCalcResult? calcSubnet(String input, String mask) {
  final s = input.trim();
  if (s.isEmpty) return null;
  var ipText = s;
  int? prefix;
  final slash = s.indexOf('/');
  if (slash >= 0) {
    ipText = s.substring(0, slash).trim();
    prefix = parsePrefixToken(s.substring(slash + 1));
    if (prefix == null) return null;
  } else if (mask.trim().isNotEmpty) {
    prefix = parsePrefixToken(mask);
    if (prefix == null) return null;
  } else {
    prefix = 32;
  }
  final ipInt = parseIpv4Int(ipText);
  if (ipInt == null) return null;
  final info = subnetInfo(ipInt, prefix);
  return SubnetCalcResult(
    ip: info.ip,
    prefix: info.prefix,
    mask: info.mask,
    wildcard: info.wildcard,
    networkInt: info.networkInt,
    broadcastInt: info.broadcastInt,
    network: info.network,
    broadcast: info.broadcast,
    first: info.first,
    last: info.last,
    total: info.total,
    usable: info.usable,
    ipInt: ipInt,
    prefixBits: '${List.filled(prefix, '1').join()}${List.filled(32 - prefix, '0').join()}',
    networkBits: intToBinary32(info.networkInt),
    broadcastBits: intToBinary32(info.broadcastInt),
    networkClass: ipClassOf(ipInt),
  );
}

String formatSubnetText(SubnetCalcResult r) => [
  'IP: ${r.ip}',
  'Prefix: /${r.prefix}',
  'Mask: ${r.mask}',
  'Wildcard: ${r.wildcard}',
  'Network: ${r.network}',
  'Broadcast: ${r.broadcast}',
  'Usable hosts: ${r.first} ~ ${r.last}',
  'Total addresses: ${r.total}',
  'Usable hosts count: ${r.usable}',
  'Class: ${r.networkClass}',
].join('\n');

class SubnetPreset {
  const SubnetPreset(this.input, this.mask);

  final String input;
  final String mask;
}

const List<SubnetPreset> kSubnetPresets = [
  SubnetPreset('192.168.1.10/24', '24'),
  SubnetPreset('10.0.0.1/8', '8'),
  SubnetPreset('172.16.5.1/16', '16'),
  SubnetPreset('203.0.113.7/30', '30'),
];
