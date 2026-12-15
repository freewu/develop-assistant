// 国密 SM9 标识密码（GM/T 0044-2016）纯 Dart 实现：加密/解密 + 签名/验签。
//
// 计算流程与 GmSSL v3.2.0 一致（hash1/hash2 归约、KDF、HMAC-SM3、双线性对），
// 密钥与结果统一用 HEX 表示：
//   主私钥 (ke/ks)      64 位 HEX
//   加密主公钥 (Ppube)   130 位 HEX（G1 未压缩点 04||X||Y）
//   加密用户私钥 (de)    258 位 HEX（G2 未压缩点 04||x||y，各 64 字节）
//   签名主公钥 (Ppubs)   258 位 HEX（G2 未压缩点）
//   签名用户私钥 (ds)    130 位 HEX（G1 未压缩点）
//   密文                 HEX：C1(65) || C3(32) || C2(n)
//   签名                 HEX：h(32) || S(65)
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'sm3_digest.dart';
import 'sm9_pairing.dart';

/// SM9 单个分组可加密的明文上限（字节）。
const int kSm9MaxPlaintext = 255;

const int _hidSign = 0x01;
const int _hidEnc = 0x03;

final BigInt _n = sm9GroupOrder;
final BigInt _nMinusOne = _n - BigInt.one;

// ---- 基础工具 ----

String _toHex(List<int> bytes) {
  final buffer = StringBuffer();
  for (final byte in bytes) {
    buffer.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

Uint8List _fromHex(String hex, String what) {
  final cleaned = hex
      .trim()
      .replaceAll(RegExp(r'\s+'), '')
      .replaceFirst(RegExp('^0x', caseSensitive: false), '');
  if (cleaned.isEmpty) {
    throw FormatException('sm9: empty $what');
  }
  if (cleaned.length.isOdd || !RegExp(r'^[0-9a-fA-F]+$').hasMatch(cleaned)) {
    throw FormatException('sm9: invalid hex for $what');
  }
  final out = Uint8List(cleaned.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(cleaned.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

BigInt _bigFromBytes(List<int> bytes) {
  var value = BigInt.zero;
  for (final byte in bytes) {
    value = (value << 8) | BigInt.from(byte);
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

BigInt _modN(BigInt value) => (value % _n + _n) % _n;

BigInt _randomScalar() {
  final random = Random.secure();
  while (true) {
    final bytes = Uint8List(32);
    for (var i = 0; i < 32; i++) {
      bytes[i] = random.nextInt(256);
    }
    final value = _bigFromBytes(bytes);
    if (value > BigInt.zero && value < _n) return value;
  }
}

BigInt _parseScalar(String hex, String what) {
  final bytes = _fromHex(hex, what);
  if (bytes.length != 32) {
    throw FormatException('sm9: $what must be 64 hex chars');
  }
  final value = _bigFromBytes(bytes);
  if (value <= BigInt.zero || value >= _n) {
    throw FormatException('sm9: $what out of range [1, n-1]');
  }
  return value;
}

Sm9Point _parseG1(String hex, String what) {
  final bytes = _fromHex(hex, what);
  final point = sm9PointFromBytes(bytes);
  if (point == null || bytes.length != 65) {
    throw FormatException(
      'sm9: $what must be an uncompressed point (130 hex chars)',
    );
  }
  if (point.isInfinity || !point.isOnCurve()) {
    throw FormatException('sm9: $what is not on curve');
  }
  return point;
}

G2Point _parseG2(String hex, String what) {
  final bytes = _fromHex(hex, what);
  final point = G2Point.fromUncompressed(bytes);
  if (point == null || bytes.length != 129) {
    throw FormatException(
      'sm9: $what must be an uncompressed point (258 hex chars)',
    );
  }
  if (point.isInfinity || !point.isOnCurve()) {
    throw FormatException('sm9: $what is not on curve');
  }
  return point;
}

// ---- 杂凑与派生 ----

/// H1(ID || hid, N) = (SM3(0x01||ID||hid||0001) || SM3(...||0002)) mod (N-1) + 1。
BigInt _hash1(Uint8List id, int hid) {
  final head = <int>[0x01, ...id, hid];
  final ha = <int>[
    ...sm3Digest(<int>[...head, 0, 0, 0, 1]),
    ...sm3Digest(<int>[...head, 0, 0, 0, 2]),
  ];
  // GmSSL 的 sm9_z256_modn_from_hash 只取 Ha 的前 40 字节（Ha[40]）。
  return _bigFromBytes(ha.sublist(0, 40)) % _nMinusOne + BigInt.one;
}

/// H2(M || w, N) = (SM3(0x02||M||w||0001) || SM3(...||0002)) mod (N-1) + 1。
BigInt _hash2(List<int> message, List<int> w) {
  final head = <int>[0x02, ...message, ...w];
  final ha = <int>[
    ...sm3Digest(<int>[...head, 0, 0, 0, 1]),
    ...sm3Digest(<int>[...head, 0, 0, 0, 2]),
  ];
  // GmSSL 的 sm9_z256_modn_from_hash 只取 Ha 的前 40 字节（Ha[40]）。
  return _bigFromBytes(ha.sublist(0, 40)) % _nMinusOne + BigInt.one;
}

Uint8List _xor(List<int> left, List<int> right) {
  final out = Uint8List(left.length);
  for (var i = 0; i < left.length; i++) {
    out[i] = left[i] ^ right[i];
  }
  return out;
}

bool _allZero(List<int> bytes) => bytes.every((b) => b == 0);

bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

/// 校验 G2 未压缩编码为用户私钥的合法性（非无穷远、在曲线上）。
void _checkG2Point(G2Point p, String what) {
  if (p.isInfinity || !p.isOnCurve()) {
    throw FormatException('sm9: $what is not on curve');
  }
}

// ---- 主密钥与用户私钥 ----

/// 生成主密钥（标量 ks / ke，64 位 HEX）。
String sm9GenerateMasterKey() => _toHex(_bigToBytes(_randomScalar(), 32));

/// 由加密主私钥导出加密主公钥 Ppube = [ke]P1（130 位 HEX）。
String sm9EncMasterPublicKey(String masterHex) {
  final ke = _parseScalar(masterHex, 'master key');
  return _toHex(sm9PointToBytes(sm9P1.mul(ke)));
}

/// 由签名主私钥导出签名主公钥 Ppubs = [ks]P2（258 位 HEX）。
String sm9SignMasterPublicKey(String masterHex) {
  final ks = _parseScalar(masterHex, 'master key');
  return _toHex(sm9P2.mul(ks).toUncompressed());
}

/// 提取加密用户私钥 de = [ke/(H1+h) mod n]P2（258 位 HEX）。
String sm9ExtractEncUserKey(String masterHex, String id) {
  final ke = _parseScalar(masterHex, 'master key');
  final idBytes = Uint8List.fromList(utf8.encode(id));
  final t = _modN(_hash1(idBytes, _hidEnc) + ke);
  if (t == BigInt.zero) {
    throw StateError('sm9: invalid master key, please regenerate');
  }
  final factor = _modN(ke * t.modInverse(_n));
  return _toHex(sm9P2.mul(factor).toUncompressed());
}

/// 提取签名用户私钥 ds = [ks/(H1+h) mod n]P1（130 位 HEX）。
String sm9ExtractSignUserKey(String masterHex, String id) {
  final ks = _parseScalar(masterHex, 'master key');
  final idBytes = Uint8List.fromList(utf8.encode(id));
  final t = _modN(_hash1(idBytes, _hidSign) + ks);
  if (t == BigInt.zero) {
    throw StateError('sm9: invalid master key, please regenerate');
  }
  final factor = _modN(ks * t.modInverse(_n));
  return _toHex(sm9PointToBytes(sm9P1.mul(factor)));
}

// ---- SM9-Enc 加密 / 解密 ----

/// 用加密主公钥 + ID 加密明文文本，返回 `C1||C3||C2` 的 HEX。
String sm9Encrypt(String publicKeyHex, String id, String plainText) =>
    _toHex(_encryptBytes(publicKeyHex, id, utf8.encode(plainText)));

Uint8List _encryptBytes(String publicKeyHex, String id, List<int> plain) {
  if (plain.length > kSm9MaxPlaintext) {
    throw FormatException(
      'sm9: plaintext must not exceed $kSm9MaxPlaintext bytes',
    );
  }
  final mpk = _parseG1(publicKeyHex, 'encryption public key');
  final idBytes = Uint8List.fromList(utf8.encode(id));
  final h1 = _hash1(idBytes, _hidEnc);
  final q = sm9P1.mul(h1) + mpk;
  final g = sm9Pairing(sm9P2, mpk);

  late Uint8List c1Bytes;
  late Uint8List k;
  do {
    final r = _randomScalar();
    c1Bytes = sm9PointToBytes(q.mul(r));
    final w = g.pow(r).toBytes();
    k = sm3Kdf(<int>[
      ...c1Bytes.getRange(1, 65),
      ...w,
      ...idBytes,
    ], plain.length + 32);
  } while (_allZero(k));

  final c2 = _xor(plain, k.sublist(0, plain.length));
  final c3 = hmacSm3(k.sublist(plain.length, plain.length + 32), c2);
  return Uint8List.fromList(<int>[...c1Bytes, ...c3, ...c2]);
}

/// 用加密用户私钥 + ID 解密密文 HEX，返回明文文本。
String sm9DecryptText(String userKeyHex, String id, String cipherHex) =>
    utf8.decode(
      _decryptBytes(userKeyHex, id, _fromHex(cipherHex, 'ciphertext')),
      allowMalformed: true,
    );

Uint8List _decryptBytes(String userKeyHex, String id, Uint8List cipher) {
  final userKey = _fromHex(userKeyHex, 'decryption user key');
  final de = G2Point.fromUncompressed(userKey);
  if (de == null || userKey.length != 129) {
    throw FormatException('sm9: decryption user key must be 258 hex chars');
  }
  _checkG2Point(de, 'decryption user key');

  if (cipher.length < 97) {
    throw FormatException('sm9: ciphertext too short');
  }
  final c2 = cipher.sublist(97);
  if (c2.length > kSm9MaxPlaintext) {
    throw FormatException(
      'sm9: ciphertext holds more than $kSm9MaxPlaintext bytes',
    );
  }
  final c3 = cipher.sublist(65, 97);
  final c1 = _parseG1(_toHex(cipher.sublist(0, 65)), 'C1');

  final idBytes = Uint8List.fromList(utf8.encode(id));
  final w = sm9Pairing(de, c1).toBytes();
  final c1Bytes = sm9PointToBytes(c1);
  final k = sm3Kdf(<int>[
    ...c1Bytes.getRange(1, 65),
    ...w,
    ...idBytes,
  ], c2.length + 32);
  if (_allZero(k)) {
    throw const FormatException('sm9: invalid ciphertext');
  }
  final mac = hmacSm3(k.sublist(c2.length, c2.length + 32), c2);
  if (!_sameBytes(mac, c3)) {
    throw const FormatException('sm9: C3 mismatch (wrong key or ID)');
  }
  return _xor(c2, k.sublist(0, c2.length));
}

// ---- SM9-Sign 签名 / 验签 ----

/// 用签名主公钥 + 签名用户私钥对消息文本签名，返回 `h||S` 的 HEX。
///
/// 签名本身不依赖 ID（ID 只在提取用户私钥和验签时使用）。
String sm9Sign(String signPublicKeyHex, String userKeyHex, String message) {
  final ppubs = _parseG2(signPublicKeyHex, 'signature public key');
  final ds = _parseG1(userKeyHex, 'signature user key');
  final msg = utf8.encode(message);

  final g = sm9Pairing(ppubs, sm9P1);
  late BigInt h;
  late BigInt l;
  do {
    final r = _randomScalar();
    final w = g.pow(r).toBytes();
    h = _hash2(msg, w);
    l = _modN(r - h);
  } while (l == BigInt.zero);

  final s = ds.mul(l);
  return _toHex(<int>[..._bigToBytes(h, 32), ...sm9PointToBytes(s)]);
}

/// 用签名主公钥 + ID 校验消息文本与签名 HEX。
bool sm9Verify(
  String signPublicKeyHex,
  String id,
  String message,
  String signatureHex,
) {
  final ppubs = _parseG2(signPublicKeyHex, 'signature public key');
  final sig = _fromHex(signatureHex, 'signature');
  if (sig.length != 97) {
    throw FormatException('sm9: signature must be 194 hex chars');
  }
  final h = _bigFromBytes(sig.sublist(0, 32));
  if (h <= BigInt.zero || h >= _n) {
    throw const FormatException('sm9: signature h out of range');
  }
  final s = sm9PointFromBytes(sig.sublist(32));
  if (s == null || s.isInfinity || !s.isOnCurve()) {
    throw const FormatException('sm9: signature point is not on curve');
  }

  final idBytes = Uint8List.fromList(utf8.encode(id));
  final msg = utf8.encode(message);

  final g = sm9Pairing(ppubs, sm9P1);
  final t = g.pow(h);
  final h1 = _hash1(idBytes, _hidSign);
  final p = sm9P2.mul(h1).addFull(ppubs);
  final u = sm9Pairing(p, s);
  final w = u * t;
  final h2 = _hash2(msg, w.toBytes());
  return h2 == h;
}
