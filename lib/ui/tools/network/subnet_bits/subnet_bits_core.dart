// 子网比特可视化：逐比特展示 IPv4/IPv6 地址，网络位分色。
import '../netaddr.dart';

class BitCell {
  const BitCell({
    required this.index,
    required this.position,
    required this.bit,
    required this.isNetwork,
    required this.group,
  });

  final int index;
  final int position;
  final String bit;
  final bool isNetwork;
  final int group;
}

class SubnetBitsResult {
  const SubnetBitsResult({
    required this.family,
    required this.inputCidr,
    required this.address,
    required this.prefix,
    required this.totalBits,
    required this.networkCidr,
    required this.networkBinary,
    required this.addressBinary,
    required this.bits,
    required this.groups,
    required this.groupSize,
  });

  final String family;
  final String inputCidr;
  final String address;
  final int prefix;
  final int totalBits;
  final String networkCidr;
  final String networkBinary;
  final String addressBinary;
  final List<BitCell> bits;
  final int groups;
  final int groupSize;
}

SubnetBitsResult? _parseV4(String input) {
  final p = parseCidr(input);
  if (p == null) return null;
  final info = subnetInfo(p.ip, p.prefix);
  final ipBin = intToBinary32(p.ip);
  final netBin = intToBinary32(info.networkInt);
  final bits = <BitCell>[];
  for (var i = 0; i < 32; i++) {
    bits.add(
      BitCell(
        index: i,
        position: 32 - i,
        bit: ipBin[i],
        isNetwork: i < p.prefix,
        group: i ~/ 8,
      ),
    );
  }
  return SubnetBitsResult(
    family: 'IPv4',
    inputCidr: '${intToIpv4(p.ip)}/${p.prefix}',
    address: intToIpv4(p.ip),
    prefix: p.prefix,
    totalBits: 32,
    networkCidr: '${info.network}/${p.prefix}',
    networkBinary: netBin,
    addressBinary: ipBin,
    bits: bits,
    groups: 4,
    groupSize: 8,
  );
}

SubnetBitsResult? _parseV6(String input) {
  final p = parseIpv6Cidr(input);
  if (p == null) return null;
  final mask = ipv6Mask(p.prefix);
  final net = p.value & mask;
  final addrFull = formatIpv6Full(p.value).replaceAll(':', '');
  final netFull = formatIpv6Full(net).replaceAll(':', '');
  final bits = <BitCell>[];
  for (var i = 0; i < 128; i++) {
    final shift = 127 - i;
    final bit = ((p.value >> shift) & BigInt.one).toString();
    bits.add(
      BitCell(
        index: i,
        position: 128 - i,
        bit: bit,
        isNetwork: i < p.prefix,
        group: i ~/ 16,
      ),
    );
  }
  return SubnetBitsResult(
    family: 'IPv6',
    inputCidr: '${formatIpv6Compressed(p.value)}/${p.prefix}',
    address: formatIpv6Compressed(p.value),
    prefix: p.prefix,
    totalBits: 128,
    networkCidr: '${formatIpv6Compressed(net)}/${p.prefix}',
    networkBinary: netFull,
    addressBinary: addrFull,
    bits: bits,
    groups: 8,
    groupSize: 16,
  );
}

/// 自动识别 IPv4/IPv6 并生成逐位信息。
SubnetBitsResult? buildSubnetBits(String input) {
  final s = input.trim();
  if (s.isEmpty) return null;
  if (s.contains(':')) return _parseV6(s);
  return _parseV4(s);
}

const List<String> kBitsSamples = [
  '192.168.1.10/24',
  '10.0.0.1/8',
  '2001:db8::1/64',
  '2001:db8:abcd:12::/48',
];
