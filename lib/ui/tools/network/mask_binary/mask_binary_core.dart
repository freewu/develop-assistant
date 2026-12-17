// 掩码二进制可视化：把 CIDR 展开成 32 位色块，支持点任意位改前缀。
import '../netaddr.dart';

class BinaryBit {
  const BinaryBit({
    required this.index,
    required this.position,
    required this.maskBit,
    required this.ipBit,
    required this.netBit,
    required this.isNetwork,
  });

  final int index;
  final int position;
  final String maskBit;
  final String ipBit;
  final String netBit;
  final bool isNetwork;
}

class MaskBinaryResult {
  const MaskBinaryResult({
    required this.ip,
    required this.prefix,
    required this.network,
    required this.broadcast,
    required this.mask,
    required this.wildcard,
    required this.ipBinary,
    required this.maskBinary,
    required this.networkBinary,
    required this.bits,
  });

  final String ip;
  final int prefix;
  final String network;
  final String broadcast;
  final String mask;
  final String wildcard;
  final String ipBinary;
  final String maskBinary;
  final String networkBinary;
  final List<BinaryBit> bits;
}

/// 生成 32 位逐位信息。
MaskBinaryResult? buildMaskBinary(String cidr) {
  final parsed = parseCidr(cidr);
  if (parsed == null) return null;
  final info = subnetInfo(parsed.ip, parsed.prefix);
  final ipBin = intToBinary32(parsed.ip);
  final maskBin = intToBinary32(prefixToMaskInt(parsed.prefix));
  final netBin = intToBinary32(info.networkInt);
  final bits = <BinaryBit>[];
  for (var i = 0; i < 32; i++) {
    bits.add(
      BinaryBit(
        index: i,
        position: 32 - i,
        maskBit: maskBin[i],
        ipBit: ipBin[i],
        netBit: netBin[i],
        isNetwork: i < parsed.prefix,
      ),
    );
  }
  return MaskBinaryResult(
    ip: intToIpv4(parsed.ip),
    prefix: parsed.prefix,
    network: info.network,
    broadcast: info.broadcast,
    mask: info.mask,
    wildcard: info.wildcard,
    ipBinary: ipBin,
    maskBinary: maskBin,
    networkBinary: netBin,
    bits: bits,
  );
}

/// 点击第 index 位（0 起，从左到右）对应的新前缀。
int prefixForBit(int index) => (index + 1).clamp(0, 32);
