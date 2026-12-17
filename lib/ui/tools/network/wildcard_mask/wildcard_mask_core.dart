// 通配符掩码计算器：掩码 / 反掩码 / CIDR 互转并校验连续性。
import '../netaddr.dart';

enum MaskInputKind { prefix, mask, wildcard }

class MaskConvertResult {
  const MaskConvertResult({
    required this.kind,
    required this.prefix,
    required this.subnetMask,
    required this.wildcard,
    required this.binary,
    required this.wildcardBinary,
    required this.network,
  });

  final MaskInputKind kind;
  final int prefix;
  final String subnetMask;
  final String wildcard;
  final String binary;
  final String wildcardBinary;
  final String network;
}

/// 把输入解析为三种表示；非法或非连续返回 null。
MaskConvertResult? convertMaskInput(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;
  MaskConvertResult build(MaskInputKind kind, int prefix) {
    final maskInt = prefixToMaskInt(prefix);
    final wildInt = prefixToWildcardInt(prefix);
    return MaskConvertResult(
      kind: kind,
      prefix: prefix,
      subnetMask: intToIpv4(maskInt),
      wildcard: intToIpv4(wildInt),
      binary: intToBinary32(maskInt),
      wildcardBinary: intToBinary32(wildInt),
      network: '/$prefix',
    );
  }

  if (RegExp(r'^/?\d{1,2}$').hasMatch(s)) {
    final p = parsePrefixToken(s);
    return p == null ? null : build(MaskInputKind.prefix, p);
  }
  final intVal = parseIpv4Int(s);
  if (intVal == null) return null;
  final pMask = maskToPrefix(intVal);
  if (pMask != null) return build(MaskInputKind.mask, pMask);
  final pWild = maskToPrefix((~intVal) & 0xffffffff);
  if (pWild != null) return build(MaskInputKind.wildcard, pWild);
  return null;
}

class ContiguousResult {
  const ContiguousResult(this.valid, this.kind);

  final bool valid;
  final MaskInputKind? kind;
}

/// 校验点分十进制是否连续（掩码或通配符）。
ContiguousResult isContiguousMask(String dotted) {
  final v = parseIpv4Int(dotted);
  if (v == null) return const ContiguousResult(false, null);
  if (maskToPrefix(v) != null) {
    return const ContiguousResult(true, MaskInputKind.mask);
  }
  if (maskToPrefix((~v) & 0xffffffff) != null) {
    return const ContiguousResult(true, MaskInputKind.wildcard);
  }
  return const ContiguousResult(false, null);
}

const List<String> kMaskPresets = [
  '/24',
  '255.255.255.0',
  '0.0.0.255',
  '/30',
  '0.0.0.15',
];
