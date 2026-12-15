import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import '../codec/codec_bytes.dart';
import '../crypto/sm3_digest.dart';

/// 单条摘要结果：算法标识 + 小写十六进制摘要。
///
/// 标识同时是界面上的稳定 key（如 `md5`、`sha256`），页面上按它取算法名。
typedef HashEntry = ({String id, String hex});

/// 常用弱口令，点一下就能算出它的摘要（与 magic-tools 默认列表一致）。
const List<String> kDefaultPasswordList = <String>[
  'admin',
  '123456',
  '12345678',
  'root',
  'password',
  'qwerty',
  '1234',
  '12345',
];

/// 一次算完所有常用摘要（文本按 UTF-8 编码）。
///
/// 结果顺序即界面展示顺序：MD5 的 16 / 32 位、RipeMD-160、
/// SHA-1、SHA-2 家族（224 / 256 / 384 / 512）、SHA3-512 与 SM3。
List<HashEntry> computeHashes(String text) =>
    computeHashesOfBytes(utf8.encode(text));

/// 对任意字节串计算全部摘要，向量与 magic-tools 的 Hash 工具一致。
///
/// SHA3 取 512 位输出（与 magic-tools 用 crypto-js 的默认值一致），
/// SM3 复用 SM2 那套国密实现。
List<HashEntry> computeHashesOfBytes(List<int> bytes) {
  final input = Uint8List.fromList(bytes);
  final md5 = _hex(MD5Digest(), input);
  return <HashEntry>[
    (id: 'md5-16', hex: md5.substring(8, 24)),
    (id: 'md5', hex: md5),
    (id: 'ripemd160', hex: _hex(RIPEMD160Digest(), input)),
    (id: 'sha1', hex: _hex(SHA1Digest(), input)),
    (id: 'sha224', hex: _hex(SHA224Digest(), input)),
    (id: 'sha256', hex: _hex(SHA256Digest(), input)),
    (id: 'sha384', hex: _hex(SHA384Digest(), input)),
    (id: 'sha512', hex: _hex(SHA512Digest(), input)),
    (id: 'sha3', hex: _hex(SHA3Digest(512), input)),
    (id: 'sm3', hex: bytesToHex(sm3Digest(input))),
  ];
}

String _hex(Digest digest, Uint8List input) =>
    bytesToHex(digest.process(input));
