import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import '../codec/codec_bytes.dart';

/// AES-CMAC（RFC 4493 / NIST SP 800-38B）纯算法实现。
///
/// 密钥长度决定 AES 位数：16 / 24 / 32 字节分别对应 AES-128 / 192 / 256。
const List<int> kCmacKeyLengths = <int>[16, 24, 32];

/// CMAC 标签固定为 16 字节（128 位）。
const int kCmacTagBytes = 16;

/// 计算 AES-CMAC 标签（16 字节）。
Uint8List cmacTag(List<int> key, List<int> message) {
  if (key.length != 16 && key.length != 24 && key.length != 32) {
    throw const FormatException('CMAC 密钥必须为 16/24/32 字节 (AES-128/192/256)');
  }
  final cipher = AESEngine()..init(true, KeyParameter(Uint8List.fromList(key)));

  Uint8List encBlock(List<int> block) =>
      cipher.process(Uint8List.fromList(block));

  List<int> xorBlock(List<int> a, List<int> b) {
    final out = Uint8List(16);
    for (var i = 0; i < 16; i++) {
      out[i] = a[i] ^ b[i];
    }
    return out;
  }

  // 128 位左移 1 位：首字节最高位溢出时末字节异或 0x87（GF(2^128) 约简常数）。
  List<int> shl128(List<int> bytes) {
    final out = Uint8List(16);
    final overflow = (bytes[0] & 0x80) != 0;
    for (var i = 0; i < 16; i++) {
      out[i] = (bytes[i] << 1) & 0xff;
      if (i < 15 && (bytes[i + 1] & 0x80) != 0) out[i] |= 1;
    }
    if (overflow) out[15] ^= 0x87;
    return out;
  }

  final k1 = shl128(
    encBlock(const <int>[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
  );
  final k2 = shl128(k1);

  final blocks = <List<int>>[];
  for (var i = 0; i < message.length; i += 16) {
    final end = i + 16 < message.length ? i + 16 : message.length;
    blocks.add(message.sublist(i, end));
  }
  final full = blocks.isNotEmpty && message.length % 16 == 0;

  List<int> last;
  var prev = List<int>.filled(16, 0);
  if (blocks.isEmpty) {
    final pad = List<int>.filled(16, 0)..[0] = 0x80;
    last = xorBlock(pad, k2);
  } else if (full) {
    for (var i = 0; i < blocks.length - 1; i++) {
      prev = encBlock(xorBlock(blocks[i], prev));
    }
    last = xorBlock(blocks.last, k1);
  } else {
    for (var i = 0; i < blocks.length - 1; i++) {
      prev = encBlock(xorBlock(blocks[i], prev));
    }
    final rem = blocks.last;
    final pad = List<int>.filled(16, 0);
    for (var i = 0; i < rem.length; i++) {
      pad[i] = rem[i];
    }
    pad[rem.length] = 0x80;
    last = xorBlock(pad, k2);
  }
  return encBlock(xorBlock(last, prev));
}

/// AES-CMAC 的小写十六进制结果（32 个字符）。
String cmacHex(List<int> key, List<int> message) =>
    bytesToHex(cmacTag(key, message));
