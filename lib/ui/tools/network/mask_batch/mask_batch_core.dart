// 掩码批量转换：多行掩码批量互转子网掩码、反掩码与 CIDR。
import '../netaddr.dart';

class MaskBatchRow {
  const MaskBatchRow({
    required this.input,
    required this.valid,
    this.prefix,
    this.subnetMask = '',
    this.wildcard = '',
    this.binary = '',
  });

  final String input;
  final bool valid;
  final int? prefix;
  final String subnetMask;
  final String wildcard;
  final String binary;
}

/// 解析单行掩码（前缀 / 点分掩码 / 通配符）。
MaskBatchRow convertMaskToken(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return MaskBatchRow(input: s, valid: false);
  MaskBatchRow build(int prefix) {
    final maskInt = prefixToMaskInt(prefix);
    return MaskBatchRow(
      input: s,
      valid: true,
      prefix: prefix,
      subnetMask: intToIpv4(maskInt),
      wildcard: intToIpv4(prefixToWildcardInt(prefix)),
      binary: intToBinary32(maskInt),
    );
  }

  if (RegExp(r'^/?\d{1,2}$').hasMatch(s)) {
    final p = int.parse(s.replaceFirst('/', ''));
    if (p >= 0 && p <= 32) return build(p);
    return MaskBatchRow(input: s, valid: false);
  }
  final v = parseIpv4Int(s);
  if (v == null) return MaskBatchRow(input: s, valid: false);
  final pMask = maskToPrefix(v);
  if (pMask != null) return build(pMask);
  final pWild = maskToPrefix((~v) & 0xffffffff);
  if (pWild != null) return build(pWild);
  return MaskBatchRow(input: s, valid: false);
}

class MaskBatchResult {
  const MaskBatchResult({
    required this.rows,
    required this.valid,
    required this.invalid,
  });

  final List<MaskBatchRow> rows;
  final int valid;
  final int invalid;
}

/// 批量解析：支持换行 / 逗号 / 空格。
MaskBatchResult convertMaskBatch(String text) {
  final tokens = text
      .split(RegExp(r'[\s,;]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final rows = tokens.map(convertMaskToken).toList();
  final valid = rows.where((r) => r.valid).length;
  return MaskBatchResult(
    rows: rows,
    valid: valid,
    invalid: rows.length - valid,
  );
}

const String kMaskBatchSample =
    '/24\n255.255.255.192\n0.0.0.255\n/30\n0.0.255.255\n255.0.255.0';
