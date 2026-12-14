import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:asn1lib/asn1lib.dart';
import 'package:pointycastle/export.dart';

import 'cipher_core.dart';

/// RSA 加解密（RSA-OAEP + SHA-256），密钥用 PEM 文本。
///
/// 与 magic-tools 的 RSA 工具行为一致：公钥加密、私钥解密，明文超过单块容量
/// （模长 - 66 字节）时自动分段，密文按模长等长拼接。支持 PKCS#8 / PKCS#1
/// 私钥与 SPKI / PKCS#1 公钥 PEM。

const String _pubLabel = 'PUBLIC KEY';
const String _privLabel = 'PRIVATE KEY';

/// 宽松判断是不是公钥 / 私钥 PEM。
bool isPublicPem(String text) =>
    text.contains('-----BEGIN $_pubLabel-----') ||
    text.contains('-----BEGIN RSA PUBLIC KEY-----');

bool isPrivatePem(String text) =>
    text.contains('-----BEGIN $_privLabel-----') ||
    text.contains('-----BEGIN RSA PRIVATE KEY-----');

/// 从 PEM 文本里取出 DER 字节；找不到返回 null。
Uint8List? _pemDer(String pem, String label) {
  final begin = '-----BEGIN $label-----';
  final end = '-----END $label-----';
  final start = pem.indexOf(begin);
  final stop = pem.indexOf(end);
  if (start < 0 || stop < 0 || stop < start) return null;
  final body = pem.substring(start + begin.length, stop).replaceAll(RegExp(r'\s+'), '');
  try {
    return Uint8List.fromList(base64.decode(body));
  } on FormatException {
    return null;
  }
}

/// PKCS#1 的 RSAPublicKey / RSAPrivateKey 结构（整数序列）。
List<BigInt> _integers(List<int> der) {
  final sequence = ASN1Parser(Uint8List.fromList(der)).nextObject() as ASN1Sequence;
  return sequence.elements
      .whereType<ASN1Integer>()
      .map((integer) => integer.valueAsBigInteger)
      .toList();
}

/// 解析公钥 PEM（SPKI 或 PKCS#1）。
RSAPublicKey parseRsaPublicKey(String pem) {
  final spki = _pemDer(pem, _pubLabel);
  if (spki != null) {
    final sequence = ASN1Parser(spki).nextObject() as ASN1Sequence;
    final bitString = sequence.elements.whereType<ASN1BitString>().first;
    final values = _integers(bitString.stringValue);
    if (values.length < 2) throw CipherFailure('rsa: public key has no modulus');
    return RSAPublicKey(values[0], values[1]);
  }
  final pkcs1 = _pemDer(pem, 'RSA PUBLIC KEY');
  if (pkcs1 != null) {
    final values = _integers(pkcs1);
    if (values.length < 2) throw CipherFailure('rsa: public key has no modulus');
    return RSAPublicKey(values[0], values[1]);
  }
  throw CipherFailure('rsa: no -----BEGIN PUBLIC KEY----- block found');
}

/// 解析私钥 PEM（PKCS#8 或 PKCS#1）。
RSAPrivateKey parseRsaPrivateKey(String pem) {
  final pkcs8 = _pemDer(pem, _privLabel);
  if (pkcs8 != null) {
    final sequence = ASN1Parser(pkcs8).nextObject() as ASN1Sequence;
    final octet = sequence.elements.whereType<ASN1OctetString>().first;
    final values = _integers(octet.valueBytes());
    if (values.length < 9) throw CipherFailure('rsa: private key is incomplete');
    return _privateKey(values);
  }
  final pkcs1 = _pemDer(pem, 'RSA PRIVATE KEY');
  if (pkcs1 != null) {
    final values = _integers(pkcs1);
    if (values.length < 9) throw CipherFailure('rsa: private key is incomplete');
    return _privateKey(values);
  }
  throw CipherFailure('rsa: no -----BEGIN PRIVATE KEY----- block found');
}

/// PKCS#1 私钥：version, n, e, d, p, q, dp, dq, qinv。
RSAPrivateKey _privateKey(List<BigInt> values) {
  final offset = values.length == 9 ? 1 : 0;
  return RSAPrivateKey(
    values[offset],
    values[offset + 2],
    values[offset + 3],
    values[offset + 4],
  );
}

int _modulusBytes(BigInt modulus) => (modulus.bitLength + 7) ~/ 8;

/// 公钥加密任意字节；返回按模长等长拼接的密文。
Uint8List rsaEncryptBytes(String publicPem, Uint8List data) {
  final key = parseRsaPublicKey(publicPem);
  if (data.isEmpty) throw CipherFailure('rsa: nothing to encrypt');
  final modBytes = _modulusBytes(key.modulus!);
  final perBlock = modBytes - 66;
  if (perBlock <= 0) throw CipherFailure('rsa: modulus is too short for SHA-256');
  final engine = OAEPEncoding.withSHA256(RSAEngine())
    ..init(true, PublicKeyParameter<RSAPublicKey>(key));
  final out = BytesBuilder(copy: false);
  for (var offset = 0; offset < data.length; offset += perBlock) {
    final chunk = data.sublist(offset, min(offset + perBlock, data.length));
    final block = engine.process(chunk);
    final padded = Uint8List(modBytes);
    padded.setRange(modBytes - block.length, modBytes, block);
    out.add(padded);
  }
  return out.takeBytes();
}

/// 私钥解密按模长等长拼接的密文。
Uint8List rsaDecryptBytes(String privatePem, Uint8List data) {
  final key = parseRsaPrivateKey(privatePem);
  final modBytes = _modulusBytes(key.modulus!);
  if (data.isEmpty || data.length % modBytes != 0) {
    throw CipherFailure(
      'rsa: ciphertext (${data.length} bytes) is not a multiple of $modBytes',
    );
  }
  final engine = OAEPEncoding.withSHA256(RSAEngine())
    ..init(false, PrivateKeyParameter<RSAPrivateKey>(key));
  final out = BytesBuilder(copy: false);
  for (var offset = 0; offset < data.length; offset += modBytes) {
    try {
      out.add(engine.process(data.sublist(offset, offset + modBytes)));
    } on Object {
      throw CipherFailure('rsa: cannot decrypt block ${offset ~/ modBytes + 1}');
    }
  }
  return out.takeBytes();
}

/// 公钥加密文本 → Base64 密文。
String rsaEncryptText(String publicPem, String plain) => base64.encode(
  rsaEncryptBytes(publicPem, Uint8List.fromList(utf8.encode(plain))),
);

/// 私钥解密 Base64 密文 → 文本。
String rsaDecryptText(String privatePem, String cipherBase64) {
  final data = base64.decode(cipherBase64.replaceAll(RegExp(r'\s+'), ''));
  return utf8.decode(
    rsaDecryptBytes(privatePem, Uint8List.fromList(data)),
    allowMalformed: true,
  );
}
