import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import '../codec/codec_bytes.dart';

/// magic-tools PBKDF2Calc 支持的散列算法（顺序与界面下拉一致）。
const List<String> kPbkdf2Algos = <String>[
  'MD5',
  'SHA1',
  'SHA256',
  'SHA3',
  'SHA224',
  'SHA384',
  'SHA512',
  'RIPEMD160',
];

/// magic-tools HKDFCalc 支持的散列算法。
const List<String> kHkdfAlgos = <String>[
  'SHA-1',
  'SHA-256',
  'SHA-384',
  'SHA-512',
];

/// PBKDF2 参数边界（与 magic-tools 界面一致）。
const int kPbkdf2IterMin = 1;
const int kPbkdf2IterMax = 100000;
const int kPbkdf2KeyBitsMin = 16;
const int kPbkdf2KeyBitsMax = 2048;

/// PBKDF2 派生密钥长度（位），输出小写十六进制。
///
/// 兼容 magic-tools 的算法名（MD5 / SHA1 / SHA256 / SHA3 / SHA224 / SHA384 /
/// SHA512 / RIPEMD160）；SHA3 使用 512 位输出。
String pbkdf2Derive(
  String password,
  String salt, {
  required String algo,
  required int iterations,
  required int keyLengthBits,
}) {
  if (iterations < kPbkdf2IterMin || iterations > kPbkdf2IterMax) {
    throw FormatException('迭代次数须为 $kPbkdf2IterMin ~ $kPbkdf2IterMax 的整数');
  }
  if (keyLengthBits <= 0 || keyLengthBits % 8 != 0) {
    throw const FormatException('派生长度必须为 8 的整数倍');
  }
  final config = _pbkdf2Config(algo.trim().toUpperCase());
  final derivator = PBKDF2KeyDerivator(HMac(config.digest(), config.blockSize))
    ..init(
      Pbkdf2Parameters(
        Uint8List.fromList(utf8.encode(salt)),
        iterations,
        keyLengthBits ~/ 8,
      ),
    );
  final out = derivator.process(Uint8List.fromList(utf8.encode(password)));
  return bytesToHex(out);
}

/// HKDF-Extract：PRK = HMAC-Hash(salt, IKM)。
List<int> hkdfExtract(String algo, List<int> ikm, List<int> salt) {
  final config = _hkdfConfig(algo);
  final effectiveSalt = salt.isEmpty
      ? Uint8List(config.hashLen)
      : Uint8List.fromList(salt);
  return _hmac(config.digest, config.blockSize, effectiveSalt, ikm);
}

/// HKDF-Expand：从 PRK 与 info 扩展出 [outLen] 字节。
List<int> hkdfExpand(String algo, List<int> prk, List<int> info, int outLen) {
  final config = _hkdfConfig(algo);
  if (outLen < 1) {
    throw const FormatException('输出长度必须为正整数 (字节)');
  }
  final maxLen = 255 * config.hashLen;
  if (outLen > maxLen) {
    throw FormatException('输出长度不能超过 255 × ${config.hashLen} = $maxLen 字节');
  }
  final out = <int>[];
  var block = const <int>[];
  for (var counter = 1; out.length < outLen; counter++) {
    final input = <int>[...block, ...info, counter & 0xff];
    block = _hmac(config.digest, config.blockSize, prk, input);
    out.addAll(block);
  }
  return out.sublist(0, outLen);
}

/// HKDF：Extract + Expand，返回派生出的字节。
List<int> hkdfDerive(
  String algo, {
  required List<int> ikm,
  required List<int> salt,
  required List<int> info,
  required int outLen,
}) {
  final prk = hkdfExtract(algo, ikm, salt);
  return hkdfExpand(algo, prk, info, outLen);
}

/// HKDF 派生密钥并返回小写十六进制。
String hkdfDeriveHex(
  String algo, {
  required List<int> ikm,
  required List<int> salt,
  required List<int> info,
  required int outLen,
}) => bytesToHex(
  hkdfDerive(algo, ikm: ikm, salt: salt, info: info, outLen: outLen),
);

/// 解析 HKDF 输入框内容。[fmt] 为 `hex` 时按十六进制解析（忽略空白），
/// 否则按 UTF-8 文本编码；空白输入返回空字节数组。
List<int> parseHkdfInput(String input, String fmt) {
  if (input.trim().isEmpty) return const <int>[];
  if (fmt == 'hex') return parseHkdfHex(input);
  return utf8.encode(input);
}

/// 解析十六进制字符串为字节（忽略空白），非法时抛 [FormatException]。
List<int> parseHkdfHex(String hex) {
  final cleaned = hex.replaceAll(RegExp(r'\s+'), '');
  if (cleaned.isEmpty || cleaned.length.isOdd) {
    throw const FormatException('无效的 HEX 输入');
  }
  final out = <int>[];
  for (var i = 0; i < cleaned.length; i += 2) {
    final value = int.tryParse(cleaned.substring(i, i + 2), radix: 16);
    if (value == null) throw const FormatException('无效的 HEX 输入');
    out.add(value);
  }
  return out;
}

/// Scrypt 派生密钥，返回小写十六进制。
///
/// 口令与盐都按 UTF-8 字符串处理，与 magic-tools 一致（盐可为任意文本或
/// 十六进制字符串）。
String scryptDerive(
  String password,
  String salt, {
  required int n,
  required int r,
  required int p,
  required int dkLen,
}) {
  if (n < 2 || (n & (n - 1)) != 0) {
    throw const FormatException('参数 N 必须为大于 1 的 2 的幂');
  }
  if (r < 1 || p < 1) {
    throw const FormatException('参数 r / p 必须为正整数');
  }
  if (dkLen < 1) {
    throw const FormatException('派生长度必须为正整数');
  }
  try {
    final derivator = Scrypt()
      ..init(
        ScryptParameters(n, r, p, dkLen, Uint8List.fromList(utf8.encode(salt))),
      );
    final out = derivator.process(Uint8List.fromList(utf8.encode(password)));
    return bytesToHex(out);
  } on ArgumentError catch (e) {
    throw FormatException('${e.message}');
  }
}

/// 生成 16 字节随机盐的小写十六进制字符串（与 magic-tools 一致，32 个字符）。
String randomSaltHex([int bytes = 16]) {
  final random = Random.secure();
  final data = List<int>.generate(bytes, (_) => random.nextInt(256));
  return bytesToHex(data);
}

List<int> _hmac(
  Digest Function() digest,
  int blockSize,
  List<int> key,
  List<int> message,
) {
  final mac = HMac(digest(), blockSize)
    ..init(KeyParameter(Uint8List.fromList(key)));
  return mac.process(Uint8List.fromList(message));
}

({Digest Function() digest, int blockSize}) _pbkdf2Config(String algo) {
  return switch (algo) {
    'MD5' => (digest: MD5Digest.new, blockSize: 64),
    'SHA1' => (digest: SHA1Digest.new, blockSize: 64),
    'SHA224' => (digest: SHA224Digest.new, blockSize: 64),
    'SHA256' => (digest: SHA256Digest.new, blockSize: 64),
    'SHA384' => (digest: SHA384Digest.new, blockSize: 128),
    'SHA512' => (digest: SHA512Digest.new, blockSize: 128),
    'SHA3' => (digest: _sha3_512, blockSize: 72),
    'RIPEMD160' => (digest: RIPEMD160Digest.new, blockSize: 64),
    _ => throw FormatException('不支持的散列算法: $algo'),
  };
}

Digest _sha3_512() => SHA3Digest(512);

({Digest Function() digest, int blockSize, int hashLen}) _hkdfConfig(
  String algo,
) {
  return switch (algo) {
    'SHA-1' => (digest: SHA1Digest.new, blockSize: 64, hashLen: 20),
    'SHA-256' => (digest: SHA256Digest.new, blockSize: 64, hashLen: 32),
    'SHA-384' => (digest: SHA384Digest.new, blockSize: 128, hashLen: 48),
    'SHA-512' => (digest: SHA512Digest.new, blockSize: 128, hashLen: 64),
    _ => throw FormatException('不支持的散列算法: $algo'),
  };
}
