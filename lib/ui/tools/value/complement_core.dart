/// 原码 / 反码 / 补码计算（支持 1~64 位，使用 BigInt 保证 64 位精度）。
library;

const int kMinBits = 1;
const int kMaxBits = 64;

final RegExp _decimalInteger = RegExp(r'^[+-]?\d+$');
final RegExp _binaryOnly = RegExp(r'^[01]+$');
final RegExp _hexOnly = RegExp(r'^[0-9a-fA-F]+$');

BigInt _twoPow(int bits) => BigInt.one << bits;

BigInt minSigned(int bits) => -(_twoPow(bits - 1));
BigInt maxSigned(int bits) => _twoPow(bits - 1) - BigInt.one;
BigInt maxUnsigned(int bits) => _twoPow(bits) - BigInt.one;

String signedRangeText(int bits) => '${minSigned(bits)} ~ ${maxSigned(bits)}';
String unsignedRangeText(int bits) => '0 ~ ${maxUnsigned(bits)}';

String _padBin(String bin, int width) =>
    bin.length >= width ? bin : bin.padLeft(width, '0');

String _invertBits(String bin) =>
    bin.split('').map((c) => c == '0' ? '1' : '0').join();

/// 二进制串（任意位数）→ 十六进制，按 4 位对齐高位补 0。
String _hexText(String bin) {
  final pad4 = bin.length % 4 == 0
      ? bin
      : bin.padLeft(4 - bin.length % 4 + bin.length, '0');
  final buffer = StringBuffer();
  for (var i = 0; i < pad4.length; i += 4) {
    buffer.write(
      int.parse(
        pad4.substring(i, i + 4),
        radix: 2,
      ).toRadixString(16).toUpperCase(),
    );
  }
  return buffer.toString();
}

class EncodeResult {
  const EncodeResult.ok({
    required this.sm,
    required this.oc,
    required this.tc,
    required this.tcHex,
    required this.smOcUnavailable,
  }) : ok = true,
       error = null;

  const EncodeResult.error(String this.error)
    : ok = false,
      sm = '',
      oc = '',
      tc = '',
      tcHex = '',
      smOcUnavailable = false;

  final bool ok;
  final String? error;
  final String sm;
  final String oc;
  final String tc;
  final String tcHex;

  /// 仅 -2^(N-1) 时原码 / 反码无法表示。
  final bool smOcUnavailable;
}

/// 十进制整数 → N 位原码 / 反码 / 补码的二进制串 + 补码十六进制。
EncodeResult encodeNumber(String text, int bits) {
  if (bits < kMinBits || bits > kMaxBits) {
    return EncodeResult.error('位宽需在 $kMinBits~$kMaxBits 之间');
  }
  final t = text.trim();
  if (!_decimalInteger.hasMatch(t)) {
    return const EncodeResult.error('请输入十进制整数');
  }
  final n = BigInt.parse(t);
  if (n < minSigned(bits) || n > maxSigned(bits)) {
    return EncodeResult.error('超出 $bits 位有符号范围 [${signedRangeText(bits)}]');
  }

  if (n >= BigInt.zero) {
    // 正数：原码 = 反码 = 补码。
    final bin = _padBin(n.toRadixString(2), bits);
    return EncodeResult.ok(
      sm: bin,
      oc: bin,
      tc: bin,
      tcHex: _hexText(bin),
      smOcUnavailable: false,
    );
  }

  final abs = -n;
  final absMax = maxSigned(bits);
  final smOcUnavailable = abs > absMax;

  final mag = _padBin(abs.toRadixString(2), bits - 1);
  final sm = smOcUnavailable ? '' : '1$mag';
  final oc = smOcUnavailable ? '' : '1${_invertBits(mag)}';
  final tc = (_twoPow(bits) + n).toRadixString(2);
  return EncodeResult.ok(
    sm: sm,
    oc: oc,
    tc: tc,
    tcHex: _hexText(tc),
    smOcUnavailable: smOcUnavailable,
  );
}

class DecodeResult {
  const DecodeResult.ok({
    required this.decimal,
    required this.binary,
    required this.hex,
  }) : ok = true,
       error = null;

  const DecodeResult.error(String this.error)
    : ok = false,
      decimal = '',
      binary = '',
      hex = '';

  final bool ok;
  final String? error;
  final String decimal;
  final String binary;
  final String hex;
}

/// N 位编码串 → 十进制。
///
/// [kind]：`sm` 原码 / `oc` 反码 / `tc` 补码 / `hex` 补码十六进制。
DecodeResult decodeNumber(String text, int bits, String kind) {
  if (bits < kMinBits || bits > kMaxBits) {
    return DecodeResult.error('位宽需在 $kMinBits~$kMaxBits 之间');
  }
  final t = text.trim().replaceAll(RegExp(r'[\s_]'), '');
  if (t.isEmpty) return const DecodeResult.error('请输入编码内容');

  late final String bin;
  if (kind == 'hex') {
    final h = t.startsWith('0x') || t.startsWith('0X') ? t.substring(2) : t;
    if (!_hexOnly.hasMatch(h)) {
      return const DecodeResult.error('请输入十六进制数');
    }
    if (h.length * 4 > bits) {
      final maxHex = (bits + 3) ~/ 4;
      return DecodeResult.error('超出 $bits 位宽 (最多 $maxHex 位十六进制)');
    }
    bin = _padBin(BigInt.parse(h, radix: 16).toRadixString(2), bits);
  } else {
    if (!_binaryOnly.hasMatch(t)) {
      return const DecodeResult.error('请输入二进制串 (0/1)');
    }
    if (t.length > bits) {
      return DecodeResult.error('超出 $bits 位宽 (最多 $bits 位二进制)');
    }
    bin = _padBin(t, bits);
  }

  final signBit = bin[0];
  final magnitude = bin.substring(1);
  late final BigInt decimal;
  switch (kind) {
    case 'tc':
    case 'hex':
      final v = BigInt.parse(bin, radix: 2);
      decimal = signBit == '1' ? v - _twoPow(bits) : v;
    case 'sm':
      final magV = BigInt.parse(magnitude, radix: 2);
      decimal = signBit == '1' ? -magV : magV;
    case 'oc':
      final magV = BigInt.parse(magnitude, radix: 2);
      decimal = signBit == '1' ? -(maxSigned(bits) - magV) : magV;
    default:
      return const DecodeResult.error('未知编码类型');
  }
  return DecodeResult.ok(
    decimal: decimal.toString(),
    binary: bin,
    hex: _hexText(bin),
  );
}
