import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'cipher_core.dart';
import 'sm3_digest.dart';

/// SM2 椭圆曲线公钥加解密（GB/T 32918.4-2016）。
///
/// 曲线参数与 sm-crypto / OpenSSL 一致；私钥是 64 位 HEX（1..n-1），公钥是
/// `04||X(64)||Y(64)` 未压缩点；密文按 C1C3C2 排列（与 sm-crypto
/// `cipherMode=1` 互操作），C1 输出裸 X||Y（64 字节）。

// ---- 曲线参数 ----
final BigInt _p = BigInt.parse(
  'FFFFFFFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00000000FFFFFFFFFFFFFFFF',
  radix: 16,
);
final BigInt _a = BigInt.parse(
  'FFFFFFFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00000000FFFFFFFFFFFFFFFC',
  radix: 16,
);
final BigInt _b = BigInt.parse(
  '28E9FA9E9D9F5E344D5A9E4BCF6509A7F39789F515AB8F92DDBCBD414D940E93',
  radix: 16,
);
final BigInt _n = BigInt.parse(
  'FFFFFFFEFFFFFFFFFFFFFFFFFFFFFFFF7203DF6B21C6052B53BBF40939D54123',
  radix: 16,
);
final BigInt _gx = BigInt.parse(
  '32C4AE2C1F1981195F9904466A39C9948FE30BBFF2660BE1715A4589334C74C7',
  radix: 16,
);
final BigInt _gy = BigInt.parse(
  'BC3736A2F4F6779C59BDCEE36B692153D0A9877CC62A474002DF32E52139F0A0',
  radix: 16,
);

/// 曲线上的点；无穷远点用 null 表示。
typedef _Point = ({BigInt x, BigInt y});

BigInt _mod(BigInt value) => (value % _p + _p) % _p;

BigInt _inverse(BigInt value) {
  var base = _mod(value);
  var exponent = _p - BigInt.two;
  var result = BigInt.one;
  while (exponent > BigInt.zero) {
    if (exponent.isOdd) result = (result * base) % _p;
    base = (base * base) % _p;
    exponent >>= 1;
  }
  return result;
}

_Point? _double(_Point? point) {
  if (point == null) return null;
  if (point.y == BigInt.zero) return null;
  final lambda = _mod(
    (BigInt.from(3) * point.x * point.x + _a) * _inverse(BigInt.two * point.y),
  );
  final x3 = _mod(lambda * lambda - BigInt.two * point.x);
  final y3 = _mod(lambda * (point.x - x3) - point.y);
  return (x: x3, y: y3);
}

_Point? _add(_Point? left, _Point? right) {
  if (left == null) return right;
  if (right == null) return left;
  if (left.x == right.x) {
    return (left.y + right.y) % _p == BigInt.zero ? null : _double(left);
  }
  final lambda = _mod((right.y - left.y) * _inverse(right.x - left.x));
  final x3 = _mod(lambda * lambda - left.x - right.x);
  final y3 = _mod(lambda * (left.x - x3) - left.y);
  return (x: x3, y: y3);
}

_Point? _multiply(BigInt scalar, _Point? point) {
  _Point? result;
  var addend = point;
  var bits = scalar;
  while (bits > BigInt.zero) {
    if (bits.isOdd) result = _add(result, addend);
    addend = _double(addend);
    bits >>= 1;
  }
  return result;
}

bool _onCurve(_Point point) =>
    _mod(
      point.y * point.y - (point.x * point.x * point.x + _a * point.x + _b),
    ) ==
    BigInt.zero;

final _Point _generator = (x: _gx, y: _gy);

// ---- 字节 / HEX 工具 ----

String bytesToHex(List<int> bytes) {
  final buffer = StringBuffer();
  for (final byte in bytes) {
    buffer.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

Uint8List hexToBytes(String hex) {
  final cleaned = hex
      .trim()
      .replaceAll(RegExp(r'\s+'), '')
      .replaceFirst(RegExp('^0x', caseSensitive: false), '');
  if (cleaned.length.isOdd || !RegExp(r'^[0-9a-fA-F]*$').hasMatch(cleaned)) {
    throw CipherFailure('sm2: invalid hex input');
  }
  final out = Uint8List(cleaned.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(cleaned.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

BigInt _bigFromHex(String hex) {
  final cleaned = hex.trim().replaceFirst(
    RegExp('^0x', caseSensitive: false),
    '',
  );
  if (cleaned.isEmpty) throw CipherFailure('sm2: empty hex value');
  return BigInt.parse(cleaned, radix: 16);
}

BigInt _bigFromBytes(List<int> bytes, int offset) {
  var value = BigInt.zero;
  for (var i = offset; i < offset + 32; i++) {
    value = (value << 8) | BigInt.from(bytes[i]);
  }
  return value;
}

Uint8List _bigToBytes(BigInt value, int length) {
  final out = Uint8List(length);
  var rest = value;
  for (var i = length - 1; i >= 0; i--) {
    out[i] = (rest & BigInt.from(0xFF)).toInt();
    rest >>= 8;
  }
  return out;
}

String _padHex(BigInt value) => value.toRadixString(16).padLeft(64, '0');

BigInt _privateScalar(String privateHex) {
  final d = _bigFromHex(privateHex);
  if (d < BigInt.one || d >= _n) {
    throw CipherFailure('sm2: private key must be in [1, n-1]');
  }
  return d;
}

_Point _parsePublicKey(String publicHex) {
  final cleaned = publicHex
      .trim()
      .replaceAll(RegExp(r'\s+'), '')
      .replaceFirst(RegExp('^0x', caseSensitive: false), '');
  if (!RegExp(r'^04[0-9a-fA-F]{128}$').hasMatch(cleaned)) {
    throw CipherFailure('sm2: public key must be 04||X(64)||Y(64) hex');
  }
  final point = (
    x: BigInt.parse(cleaned.substring(2, 66), radix: 16),
    y: BigInt.parse(cleaned.substring(66), radix: 16),
  );
  if (!_onCurve(point)) {
    throw CipherFailure('sm2: public key is not on the curve');
  }
  return point;
}

final Random _random = Random.secure();

BigInt _randomScalar() {
  while (true) {
    final bytes = Uint8List(32);
    for (var i = 0; i < 32; i++) {
      bytes[i] = _random.nextInt(256);
    }
    final value = _bigFromBytes(bytes, 0);
    if (value >= BigInt.one && value < _n) return value;
  }
}

// ---- KDF（GM/T 0003.2-2012 5.4.3）----

Uint8List _kdf(List<int> z, int length) {
  final out = Uint8List(length);
  var offset = 0;
  var counter = 1;
  while (offset < length) {
    final block = <int>[
      ...z,
      (counter >> 24) & 0xFF,
      (counter >> 16) & 0xFF,
      (counter >> 8) & 0xFF,
      counter & 0xFF,
    ];
    final digest = sm3Digest(block);
    final need = min(digest.length, length - offset);
    out.setRange(offset, offset + need, digest);
    offset += need;
    counter += 1;
  }
  return out;
}

Uint8List _xor(List<int> left, List<int> right) {
  final out = Uint8List(left.length);
  for (var i = 0; i < left.length; i++) {
    out[i] = left[i] ^ right[i];
  }
  return out;
}

// ---- 密钥 ----

/// 由私钥推导公钥（`04||X||Y` 小写 HEX）。
String sm2DerivePublicKey(String privateHex) {
  final d = _privateScalar(privateHex);
  final point = _multiply(d, _generator);
  if (point == null) throw CipherFailure('sm2: cannot derive public key');
  return '04${_padHex(point.x)}${_padHex(point.y)}';
}

/// 生成密钥对（私钥 64 位 HEX，公钥 `04||X||Y`）。
({String privateKey, String publicKey}) sm2GenerateKeyPair() {
  final d = _randomScalar();
  final point = _multiply(d, _generator);
  if (point == null) throw CipherFailure('sm2: cannot generate key pair');
  return (
    privateKey: _padHex(d),
    publicKey: '04${_padHex(point.x)}${_padHex(point.y)}',
  );
}

// ---- 加解密 ----

/// 公钥加密字节流，返回 C1C3C2 的 HEX 密文。
///
/// [k] 仅用于测试固定随机数；正常调用不用传。
String sm2EncryptBytes(List<int> data, String publicHex, {BigInt? k}) {
  if (data.isEmpty) throw CipherFailure('sm2: nothing to encrypt');
  final publicPoint = _parsePublicKey(publicHex);
  final scalar = k ?? _randomScalar();
  final c1 = _multiply(scalar, _generator);
  final shared = _multiply(scalar, publicPoint);
  if (c1 == null || shared == null) {
    throw CipherFailure('sm2: encryption failed');
  }

  final x2 = _bigToBytes(shared.x, 32);
  final y2 = _bigToBytes(shared.y, 32);
  final mask = _kdf(<int>[...x2, ...y2], data.length);
  final c2 = _xor(data, mask);
  final c3 = sm3Digest(<int>[...x2, ...data, ...y2]);

  return bytesToHex(<int>[
    ..._bigToBytes(c1.x, 32),
    ..._bigToBytes(c1.y, 32),
    ...c3,
    ...c2,
  ]);
}

/// 私钥解密 C1C3C2 HEX 密文（C1 可带 `04` 前缀）。
Uint8List sm2DecryptBytes(String cipherHex, String privateHex) {
  final d = _privateScalar(privateHex);
  final cipher = hexToBytes(cipherHex);
  if (cipher.length < 64 + 32 + 1) {
    throw CipherFailure('sm2: ciphertext too short (C1||C3||C2 expected)');
  }

  // C1 支持带 04 前缀与裸 X||Y 两种编码，靠"点是否在曲线上"判断。
  final prefixed = cipher[0] == 0x04 && cipher.length >= 65 + 32 + 1
      ? (x: _bigFromBytes(cipher, 1), y: _bigFromBytes(cipher, 33))
      : null;
  var point = prefixed;
  var c1Length = 65;
  if (point == null || !_onCurve(point)) {
    point = (x: _bigFromBytes(cipher, 0), y: _bigFromBytes(cipher, 32));
    c1Length = 64;
    if (!_onCurve(point)) throw CipherFailure('sm2: C1 is not on the curve');
  }

  final c3 = cipher.sublist(c1Length, c1Length + 32);
  final c2 = cipher.sublist(c1Length + 32);
  final shared = _multiply(d, point);
  if (shared == null) throw CipherFailure('sm2: decryption failed');

  final x2 = _bigToBytes(shared.x, 32);
  final y2 = _bigToBytes(shared.y, 32);
  final mask = _kdf(<int>[...x2, ...y2], c2.length);
  final plain = _xor(c2, mask);
  final expected = sm3Digest(<int>[...x2, ...plain, ...y2]);
  for (var i = 0; i < 32; i++) {
    if (expected[i] != c3[i]) {
      throw CipherFailure(
        'sm2: C3 mismatch (wrong key or tampered ciphertext)',
      );
    }
  }
  return plain;
}

/// 公钥加密文本 → HEX 密文。
String sm2EncryptText(String plain, String publicHex, {BigInt? k}) =>
    sm2EncryptBytes(utf8.encode(plain), publicHex, k: k);

/// 私钥解密 HEX 密文 → 文本。
String sm2DecryptText(String cipherHex, String privateHex) =>
    utf8.decode(sm2DecryptBytes(cipherHex, privateHex), allowMalformed: true);
