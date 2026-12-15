import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import '../codec/codec_bytes.dart';
import 'hash_digest.dart';

/// 计算 magic-tools HmacHash 工具的全套 HMAC 摘要。
///
/// 输入与密钥都按 UTF-8 编码，返回小写十六进制，顺序即界面展示顺序：
/// HMAC-MD5、HMAC-SHA1、HMAC-RIPEMD160、HMAC-SHA256、HMAC-SHA3（512 位）、
/// HMAC-SHA224、HMAC-SHA384、HMAC-SHA512。
List<HashEntry> computeHmacs(String message, String key) {
  final msg = Uint8List.fromList(utf8.encode(message));
  final keyBytes = Uint8List.fromList(utf8.encode(key));

  String hmac(Digest digest, int blockSize) {
    final mac = HMac(digest, blockSize)..init(KeyParameter(keyBytes));
    return bytesToHex(mac.process(msg));
  }

  return <HashEntry>[
    (id: 'md5', hex: hmac(MD5Digest(), 64)),
    (id: 'sha1', hex: hmac(SHA1Digest(), 64)),
    (id: 'ripemd160', hex: hmac(RIPEMD160Digest(), 64)),
    (id: 'sha256', hex: hmac(SHA256Digest(), 64)),
    (id: 'sha3', hex: hmac(SHA3Digest(512), 72)),
    (id: 'sha224', hex: hmac(SHA224Digest(), 64)),
    (id: 'sha384', hex: hmac(SHA384Digest(), 128)),
    (id: 'sha512', hex: hmac(SHA512Digest(), 128)),
  ];
}
