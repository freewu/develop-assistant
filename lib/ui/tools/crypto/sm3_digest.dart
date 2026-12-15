import 'dart:convert';
import 'dart:typed_data';

/// GB/T 32905-2016 SM3 密码杂凑算法（输出 256 位）。
///
/// 用于 SM2 的 KDF 与 C3 摘要，也可单独作为 SM3 工具使用。

const List<int> _iv = <int>[
  0x7380166f,
  0x4914b2b9,
  0x172442d7,
  0xda8a0600,
  0xa96f30bc,
  0x163138aa,
  0xe38dee4d,
  0xb0fb0e4e,
];

const int _mask32 = 0xFFFFFFFF;

int _rotl(int x, int k) => ((x << k) | (x >> (32 - k))) & _mask32;

int _p0(int x) => x ^ _rotl(x, 9) ^ _rotl(x, 17);

int _p1(int x) => x ^ _rotl(x, 15) ^ _rotl(x, 23);

/// 计算 SM3 摘要，返回 32 字节。
Uint8List sm3Digest(List<int> message) {
  final padded = _pad(message);
  final v = List<int>.of(_iv);
  final w = List<int>.filled(68, 0);
  final w1 = List<int>.filled(64, 0);

  for (var offset = 0; offset < padded.length; offset += 64) {
    for (var i = 0; i < 16; i++) {
      final j = offset + i * 4;
      w[i] =
          (padded[j] << 24) |
          (padded[j + 1] << 16) |
          (padded[j + 2] << 8) |
          padded[j + 3];
    }
    for (var j = 16; j < 68; j++) {
      w[j] =
          _p1(w[j - 16] ^ w[j - 9] ^ _rotl(w[j - 3], 15)) ^
          _rotl(w[j - 13], 7) ^
          w[j - 6];
    }
    for (var j = 0; j < 64; j++) {
      w1[j] = w[j] ^ w[j + 4];
    }

    var a = v[0];
    var b = v[1];
    var c = v[2];
    var d = v[3];
    var e = v[4];
    var f = v[5];
    var g = v[6];
    var h = v[7];

    for (var j = 0; j < 64; j++) {
      final t = j < 16 ? 0x79cc4519 : 0x7a879d8a;
      final ss1 = _rotl((_rotl(a, 12) + e + _rotl(t, j % 32)) & _mask32, 7);
      final ss2 = ss1 ^ _rotl(a, 12);
      final ff = j < 16 ? (a ^ b ^ c) : ((a & b) | (a & c) | (b & c));
      final gg = j < 16 ? (e ^ f ^ g) : ((e & f) | (~e & g));
      final tt1 = (ff + d + ss2 + w1[j]) & _mask32;
      final tt2 = (gg + h + ss1 + w[j]) & _mask32;
      d = c;
      c = _rotl(b, 9);
      b = a;
      a = tt1;
      h = g;
      g = _rotl(f, 19);
      f = e;
      e = _p0(tt2) & _mask32;
    }

    v[0] ^= a;
    v[1] ^= b;
    v[2] ^= c;
    v[3] ^= d;
    v[4] ^= e;
    v[5] ^= f;
    v[6] ^= g;
    v[7] ^= h;
  }

  final out = Uint8List(32);
  for (var i = 0; i < 8; i++) {
    out[i * 4] = (v[i] >> 24) & 0xFF;
    out[i * 4 + 1] = (v[i] >> 16) & 0xFF;
    out[i * 4 + 2] = (v[i] >> 8) & 0xFF;
    out[i * 4 + 3] = v[i] & 0xFF;
  }
  return out;
}

/// SM3 摘要的小写十六进制形式。
String sm3Hex(List<int> message) {
  final digest = sm3Digest(message);
  final buffer = StringBuffer();
  for (final byte in digest) {
    buffer.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

/// SM3 摘要的文本便捷入口（UTF-8 编码）。
String sm3OfText(String text) => sm3Hex(utf8.encode(text));

/// 填充：0x80 + 0 字节 + 8 字节大端比特长度，使总长为 64 的整数倍。
Uint8List _pad(List<int> message) {
  final length = message.length;
  final bitLength = length * 8;
  final remainder = length % 64;
  final extra = remainder < 56 ? 56 - remainder : 120 - remainder;
  final out = Uint8List(length + extra + 8);
  out.setRange(0, length, message);
  out[length] = 0x80;
  for (var i = 0; i < 8; i++) {
    out[out.length - 1 - i] = (bitLength >> (8 * i)) & 0xFF;
  }
  return out;
}

/// SM3-KDF：`Z || BE32(ct)` 逐块散列并截取到 [length] 字节。
Uint8List sm3Kdf(List<int> z, int length) {
  final out = Uint8List(length);
  var offset = 0;
  var counter = 1;
  while (offset < length) {
    final digest = sm3Digest(<int>[
      ...z,
      (counter >> 24) & 0xFF,
      (counter >> 16) & 0xFF,
      (counter >> 8) & 0xFF,
      counter & 0xFF,
    ]);
    final need = digest.length < length - offset
        ? digest.length
        : length - offset;
    out.setRange(offset, offset + need, digest);
    offset += need;
    counter += 1;
  }
  return out;
}

/// HMAC-SM3（分组长度 64 字节）。
Uint8List hmacSm3(List<int> key, List<int> data) {
  var keyBlock = Uint8List(64);
  if (key.length > 64) {
    final digest = sm3Digest(key);
    keyBlock.setRange(0, digest.length, digest);
  } else {
    keyBlock.setRange(0, key.length, key);
  }
  final inner = Uint8List(64 + data.length);
  for (var i = 0; i < 64; i++) {
    inner[i] = keyBlock[i] ^ 0x36;
  }
  inner.setRange(64, inner.length, data);
  final innerDigest = sm3Digest(inner);
  final outer = Uint8List(64 + innerDigest.length);
  for (var i = 0; i < 64; i++) {
    outer[i] = keyBlock[i] ^ 0x5c;
  }
  outer.setRange(64, outer.length, innerDigest);
  return sm3Digest(outer);
}
