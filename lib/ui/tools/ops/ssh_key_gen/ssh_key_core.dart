// SSH 密钥生成器：纯 Dart / pointycastle 生成 OpenSSH 格式密钥对 (Ed25519 / RSA / ECDSA)。
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/api.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/digests/sha512.dart';
import 'package:pointycastle/ecc/curves/prime256v1.dart';
import 'package:pointycastle/ecc/curves/secp384r1.dart';
import 'package:pointycastle/key_generators/api.dart';
import 'package:pointycastle/key_generators/ec_key_generator.dart';
import 'package:pointycastle/key_generators/rsa_key_generator.dart';
import 'package:pointycastle/random/fortuna_random.dart';

enum SshKeyKind { ed25519, rsa, ecdsa }

extension SshKeyKindX on SshKeyKind {
  String get key => name;
}

enum SshEcdsaCurve { p256, p384 }

extension SshEcdsaCurveX on SshEcdsaCurve {
  String get label => this == SshEcdsaCurve.p384 ? 'P-384' : 'P-256';
  String get curveName => this == SshEcdsaCurve.p384 ? 'nistp384' : 'nistp256';
  int get coordLen => this == SshEcdsaCurve.p384 ? 48 : 32;
  int get bits => this == SshEcdsaCurve.p384 ? 384 : 256;
}

enum SshKeyAlgo { ed25519, rsa2048, rsa3072, rsa4096, ecdsaP256, ecdsaP384 }

class SshKeyOptions {
  const SshKeyOptions({
    this.kind = SshKeyKind.ed25519,
    this.rsaBits = 4096,
    this.ecdsaCurve = SshEcdsaCurve.p256,
    this.comment = '',
  });

  final SshKeyKind kind;
  final int rsaBits;
  final SshEcdsaCurve ecdsaCurve;
  final String comment;

  SshKeyOptions copyWith({
    SshKeyKind? kind,
    int? rsaBits,
    SshEcdsaCurve? ecdsaCurve,
    String? comment,
  }) => SshKeyOptions(
    kind: kind ?? this.kind,
    rsaBits: rsaBits ?? this.rsaBits,
    ecdsaCurve: ecdsaCurve ?? this.ecdsaCurve,
    comment: comment ?? this.comment,
  );
}

const SshKeyOptions kDefaultSshKeyOptions = SshKeyOptions();

class GeneratedSshKey {
  const GeneratedSshKey({
    required this.kind,
    required this.bits,
    required this.keyType,
    required this.publicKey,
    required this.privateKey,
    required this.fingerprint,
    required this.comment,
  });

  final SshKeyKind kind;
  final int bits;
  final String keyType;
  final String publicKey;
  final String privateKey;
  final String fingerprint;
  final String comment;
}

SshKeyOptions sshKeyOptionsForAlgo(SshKeyAlgo algo, String comment) {
  switch (algo) {
    case SshKeyAlgo.ed25519:
      return SshKeyOptions(kind: SshKeyKind.ed25519, comment: comment);
    case SshKeyAlgo.rsa2048:
      return SshKeyOptions(
        kind: SshKeyKind.rsa,
        rsaBits: 2048,
        comment: comment,
      );
    case SshKeyAlgo.rsa3072:
      return SshKeyOptions(
        kind: SshKeyKind.rsa,
        rsaBits: 3072,
        comment: comment,
      );
    case SshKeyAlgo.rsa4096:
      return SshKeyOptions(
        kind: SshKeyKind.rsa,
        rsaBits: 4096,
        comment: comment,
      );
    case SshKeyAlgo.ecdsaP256:
      return SshKeyOptions(
        kind: SshKeyKind.ecdsa,
        ecdsaCurve: SshEcdsaCurve.p256,
        comment: comment,
      );
    case SshKeyAlgo.ecdsaP384:
      return SshKeyOptions(
        kind: SshKeyKind.ecdsa,
        ecdsaCurve: SshEcdsaCurve.p384,
        comment: comment,
      );
  }
}

/// 当前环境是否支持生成 (Dart 侧始终可用)。
bool sshCryptoAvailable() => true;

/// 密钥文件建议名。
String sshKeyFileName(
  SshKeyKind kind, [
  SshEcdsaCurve curve = SshEcdsaCurve.p256,
]) {
  switch (kind) {
    case SshKeyKind.ed25519:
      return 'id_ed25519';
    case SshKeyKind.rsa:
      return 'id_rsa';
    case SshKeyKind.ecdsa:
      return curve == SshEcdsaCurve.p384 ? 'id_ecdsa_p384' : 'id_ecdsa';
  }
}

Uint8List _utf8(String s) => Uint8List.fromList(utf8.encode(s));

Uint8List _concat(List<Uint8List> parts) {
  final out = BytesBuilder(copy: false);
  for (final p in parts) {
    out.add(p);
  }
  return out.toBytes();
}

Uint8List _uint32(int n) => Uint8List.fromList(<int>[
  (n >> 24) & 0xff,
  (n >> 16) & 0xff,
  (n >> 8) & 0xff,
  n & 0xff,
]);

String _bytesToBase64(List<int> bytes) => base64Encode(bytes);

/// SSH string: uint32 len + bytes。
Uint8List sshStr(List<int> data) =>
    _concat(<Uint8List>[_uint32(data.length), Uint8List.fromList(data)]);

/// SSH mpint: 大端无前导零, 最高位为 1 时前置 0x00。
Uint8List sshMpint(List<int> data) {
  var i = 0;
  while (i < data.length && data[i] == 0) {
    i++;
  }
  var body = Uint8List.fromList(data.sublist(i));
  if (body.isEmpty) body = Uint8List.fromList(<int>[0]);
  if ((body[0] & 0x80) != 0) {
    body = _concat(<Uint8List>[
      Uint8List.fromList(<int>[0]),
      body,
    ]);
  }
  return _concat(<Uint8List>[_uint32(body.length), body]);
}

Uint8List _bigIntToBytes(BigInt v, int length) {
  var hex = v.toRadixString(16);
  if (hex.length.isOdd) hex = '0$hex';
  final raw = Uint8List.fromList(<int>[
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ]);
  if (raw.length >= length) return raw;
  return _concat(<Uint8List>[Uint8List(length - raw.length), raw]);
}

Uint8List _bigIntBytes(BigInt v) {
  if (v == BigInt.zero) return Uint8List.fromList(<int>[0]);
  var hex = v.toRadixString(16);
  if (hex.length.isOdd) hex = '0$hex';
  return Uint8List.fromList(<int>[
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ]);
}

String _wrapBase64(String text, [int width = 70]) {
  final lines = <String>[];
  for (var i = 0; i < text.length; i += width) {
    lines.add(
      text.substring(i, i + width > text.length ? text.length : i + width),
    );
  }
  return lines.join('\n');
}

String _toPem(String label, List<int> data) =>
    '-----BEGIN $label-----\n${_wrapBase64(_bytesToBase64(data))}\n-----END $label-----\n';

Uint8List _randomBytes(int n) {
  final rng = Random.secure();
  return Uint8List.fromList(<int>[
    for (var i = 0; i < n; i++) rng.nextInt(256),
  ]);
}

/// 公钥 blob 的 SHA256 指纹 (SHA256:base64NoPad)。
String fingerprintOfBlob(List<int> pubBlob) {
  // ignore: deprecated_member_use
  final digest = SHA256Digest().process(Uint8List.fromList(pubBlob));
  return 'SHA256:${_bytesToBase64(digest).replaceAll('=', '')}';
}

/// 组装 OpenSSH 私钥容器 (cipher none)。
String buildOpenSshPrivateKey(
  List<int> pubBlob,
  String keyType,
  List<Uint8List> privateFields,
  String comment, {
  List<int>? checkBytes,
}) {
  final check = checkBytes != null
      ? Uint8List.fromList(checkBytes)
      : _randomBytes(4);
  final sectionBase = _concat(<Uint8List>[
    check,
    Uint8List.fromList(check),
    sshStr(_utf8(keyType)),
    ...privateFields,
    sshStr(_utf8(comment)),
  ]);
  final padLen = (8 - (sectionBase.length % 8)) % 8;
  final pad = Uint8List.fromList(<int>[for (var i = 0; i < padLen; i++) i + 1]);
  final section = _concat(<Uint8List>[sectionBase, pad]);
  final container = _concat(<Uint8List>[
    _utf8('openssh-key-v1\u0000'),
    sshStr(_utf8('none')),
    sshStr(_utf8('none')),
    sshStr(Uint8List(0)),
    _uint32(1),
    sshStr(pubBlob),
    sshStr(section),
  ]);
  return _toPem('OPENSSH PRIVATE KEY', container);
}

String _publicKeyLine(String keyType, List<int> pubBlob, String comment) {
  final c = comment.trim();
  return '$keyType ${_bytesToBase64(pubBlob)}${c.isEmpty ? '' : ' $c'}';
}

FortunaRandom _secureRandom() {
  final random = FortunaRandom();
  random.seed(KeyParameter(_randomBytes(32)));
  return random;
}

// ---------- Ed25519 ----------

final BigInt _edP = (BigInt.one << 255) - BigInt.from(19);
final BigInt _edD =
    (BigInt.from(-121665) * BigInt.from(121666).modInverse(_edP)) % _edP;
final BigInt _edI = BigInt.two.modPow(
  (_edP - BigInt.one) ~/ BigInt.from(4),
  _edP,
);
final BigInt _edBaseY =
    (BigInt.from(4) * BigInt.from(5).modInverse(_edP)) % _edP;

BigInt _edRecoverX(BigInt y) {
  final y2 = (y * y) % _edP;
  final xx =
      ((y2 - BigInt.one) * (y2 * _edD + BigInt.one).modInverse(_edP)) % _edP;
  var x = xx.modPow((_edP + BigInt.from(3)) ~/ BigInt.from(8), _edP);
  if ((x * x - xx) % _edP != BigInt.zero) {
    x = (x * _edI) % _edP;
  }
  if ((x & BigInt.one) == BigInt.one) {
    x = _edP - x;
  }
  return x;
}

final BigInt _edBaseX = _edRecoverX(_edBaseY);

/// 扩展坐标点 (X, Y, Z, T)。
class _EdPoint {
  const _EdPoint(this.x, this.y, this.z, this.t);
  final BigInt x;
  final BigInt y;
  final BigInt z;
  final BigInt t;
}

final _EdPoint _edIdentity = _EdPoint(
  BigInt.zero,
  BigInt.one,
  BigInt.one,
  BigInt.zero,
);

final _EdPoint _edBase = _EdPoint(
  _edBaseX,
  _edBaseY,
  BigInt.one,
  (_edBaseX * _edBaseY) % _edP,
);

_EdPoint _edAdd(_EdPoint p1, _EdPoint p2) {
  final a = ((p1.y - p1.x) * (p2.y - p2.x)) % _edP;
  final b = ((p1.y + p1.x) * (p2.y + p2.x)) % _edP;
  final c = (p1.t * BigInt.two * _edD * p2.t) % _edP;
  final d = (p1.z * BigInt.two * p2.z) % _edP;
  final e = (b - a) % _edP;
  final f = (d - c) % _edP;
  final g = (d + c) % _edP;
  final h = (b + a) % _edP;
  return _EdPoint(
    (e * f) % _edP,
    (g * h) % _edP,
    (f * g) % _edP,
    (e * h) % _edP,
  );
}

_EdPoint _edScalarMult(_EdPoint point, BigInt scalar) {
  var result = _edIdentity;
  var addend = point;
  var k = scalar;
  while (k > BigInt.zero) {
    if ((k & BigInt.one) == BigInt.one) {
      result = _edAdd(result, addend);
    }
    addend = _edAdd(addend, addend);
    k = k >> 1;
  }
  return result;
}

Uint8List _edEncodePoint(_EdPoint p) {
  final zInv = p.z.modInverse(_edP);
  final x = (p.x * zInv) % _edP;
  final y = (p.y * zInv) % _edP;
  final out = Uint8List(32);
  var v = y;
  for (var i = 0; i < 32; i++) {
    out[i] = (v & BigInt.from(0xff)).toInt();
    v = v >> 8;
  }
  if ((x & BigInt.one) == BigInt.one) {
    out[31] |= 0x80;
  }
  return out;
}

/// 由 32 字节种子推导 Ed25519 公钥 (32 字节)。
Uint8List ed25519PublicKey(List<int> seed) {
  final hash = SHA512Digest().process(Uint8List.fromList(seed));
  final clamped = Uint8List.fromList(hash.sublist(0, 32));
  clamped[0] &= 248;
  clamped[31] &= 63;
  clamped[31] |= 64;
  var scalar = BigInt.zero;
  for (var i = 31; i >= 0; i--) {
    scalar = (scalar << 8) | BigInt.from(clamped[i]);
  }
  return _edEncodePoint(_edScalarMult(_edBase, scalar));
}

GeneratedSshKey _generateEd25519(String comment) {
  final seed = _randomBytes(32);
  final pub = ed25519PublicKey(seed);
  const keyType = 'ssh-ed25519';
  final pubBlob = _concat(<Uint8List>[sshStr(_utf8(keyType)), sshStr(pub)]);
  final privateKey = buildOpenSshPrivateKey(pubBlob, keyType, <Uint8List>[
    sshStr(pub),
    sshStr(_concat(<Uint8List>[seed, pub])),
  ], comment);
  return GeneratedSshKey(
    kind: SshKeyKind.ed25519,
    bits: 256,
    keyType: keyType,
    publicKey: _publicKeyLine(keyType, pubBlob, comment),
    privateKey: privateKey,
    fingerprint: fingerprintOfBlob(pubBlob),
    comment: comment,
  );
}

// ---------- RSA ----------

GeneratedSshKey _generateRsa(int bits, String comment) {
  final random = _secureRandom();
  final generator = RSAKeyGenerator()
    ..init(
      ParametersWithRandom(
        RSAKeyGeneratorParameters(BigInt.from(65537), bits, 64),
        random,
      ),
    );
  final pair = generator.generateKeyPair();
  final pub = pair.publicKey;
  final priv = pair.privateKey;
  final n = pub.modulus!;
  final e = pub.exponent!;
  final d = priv.privateExponent!;
  final p = priv.p!;
  final q = priv.q!;
  final qi = q.modInverse(p);
  const keyType = 'ssh-rsa';
  final pubBlob = _concat(<Uint8List>[
    sshStr(_utf8(keyType)),
    sshMpint(_bigIntBytes(e)),
    sshMpint(_bigIntBytes(n)),
  ]);
  final privateKey = buildOpenSshPrivateKey(pubBlob, keyType, <Uint8List>[
    sshMpint(_bigIntBytes(n)),
    sshMpint(_bigIntBytes(e)),
    sshMpint(_bigIntBytes(d)),
    sshMpint(_bigIntBytes(qi)),
    sshMpint(_bigIntBytes(p)),
    sshMpint(_bigIntBytes(q)),
  ], comment);
  return GeneratedSshKey(
    kind: SshKeyKind.rsa,
    bits: bits,
    keyType: keyType,
    publicKey: _publicKeyLine(keyType, pubBlob, comment),
    privateKey: privateKey,
    fingerprint: fingerprintOfBlob(pubBlob),
    comment: comment,
  );
}

// ---------- ECDSA ----------

GeneratedSshKey _generateEcdsa(SshEcdsaCurve curve, String comment) {
  final domain = curve == SshEcdsaCurve.p384
      ? ECCurve_secp384r1()
      : ECCurve_prime256v1();
  final random = _secureRandom();
  final generator = ECKeyGenerator()
    ..init(ParametersWithRandom(ECKeyGeneratorParameters(domain), random));
  final pair = generator.generateKeyPair();
  final pub = pair.publicKey;
  final priv = pair.privateKey;
  final q = pub.Q!;
  final x = _bigIntToBytes(q.x!.toBigInteger()!, curve.coordLen);
  final y = _bigIntToBytes(q.y!.toBigInteger()!, curve.coordLen);
  final d = priv.d!;
  final keyType = 'ecdsa-sha2-${curve.curveName}';
  final point = _concat(<Uint8List>[
    Uint8List.fromList(<int>[4]),
    x,
    y,
  ]);
  final pubBlob = _concat(<Uint8List>[
    sshStr(_utf8(keyType)),
    sshStr(_utf8(curve.curveName)),
    sshStr(point),
  ]);
  final privateKey = buildOpenSshPrivateKey(pubBlob, keyType, <Uint8List>[
    sshStr(_utf8(curve.curveName)),
    sshStr(point),
    sshMpint(_bigIntBytes(d)),
  ], comment);
  return GeneratedSshKey(
    kind: SshKeyKind.ecdsa,
    bits: curve.bits,
    keyType: keyType,
    publicKey: _publicKeyLine(keyType, pubBlob, comment),
    privateKey: privateKey,
    fingerprint: fingerprintOfBlob(pubBlob),
    comment: comment,
  );
}

/// 生成密钥对。
Future<GeneratedSshKey> generateSshKey(SshKeyOptions options) async {
  final comment = options.comment.trim();
  if (options.kind == SshKeyKind.rsa) {
    return _generateRsa(options.rsaBits, comment);
  }
  if (options.kind == SshKeyKind.ecdsa) {
    return _generateEcdsa(options.ecdsaCurve, comment);
  }
  return _generateEd25519(comment);
}
