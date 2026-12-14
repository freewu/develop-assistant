import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import 'cipher_core.dart';

/// 手写的分组算法引擎：pointycastle 没带 TEA / XTEA / RC5 / RC6 / SM4 / Rabbit。
///
/// 全部按 magic-tools 里同一套参考实现移植（字序、轮数与密钥处理都对齐），
/// 只实现 pointycastle 的 [BlockCipher] / [StreamCipher] 接口，模式与填充交给
/// `cipher_core.dart` 统一处理。
///
/// 32 位运算在 Dart 里要手动截断，统一用 [_m32] / [_rotl] / [_rotr]。

const int _mask32 = 0xFFFFFFFF;

int _m32(int value) => value & _mask32;

int _rotl(int value, int bits) {
  final s = bits & 31;
  if (s == 0) return _m32(value);
  return _m32((value << s) | ((value & _mask32) >> (32 - s)));
}

int _rotr(int value, int bits) {
  final s = bits & 31;
  if (s == 0) return _m32(value);
  return _m32(((value & _mask32) >> s) | (value << (32 - s)));
}

int _beWord(Uint8List data, int offset) =>
    (data[offset] << 24) |
    (data[offset + 1] << 16) |
    (data[offset + 2] << 8) |
    data[offset + 3];

void _writeBeWord(Uint8List out, int offset, int word) {
  out[offset] = (word >> 24) & 0xFF;
  out[offset + 1] = (word >> 16) & 0xFF;
  out[offset + 2] = (word >> 8) & 0xFF;
  out[offset + 3] = word & 0xFF;
}

int _leWord(Uint8List data, int offset) =>
    data[offset] |
    (data[offset + 1] << 8) |
    (data[offset + 2] << 16) |
    (data[offset + 3] << 24);

void _writeLeWord(Uint8List out, int offset, int word) {
  out[offset] = word & 0xFF;
  out[offset + 1] = (word >> 8) & 0xFF;
  out[offset + 2] = (word >> 16) & 0xFF;
  out[offset + 3] = (word >> 24) & 0xFF;
}

/// 把密钥补齐 / 截断到 16 字节（TEA 家族：不足补 0，超出丢弃）。
Uint8List pad16Key(Uint8List key) {
  if (key.length == 16) return key;
  final out = Uint8List(16);
  out.setAll(0, key.length > 16 ? key.sublist(0, 16) : key);
  return out;
}

/// TEA：8 字节分组、128 位密钥、默认 32 轮。
class TeaEngine implements BlockCipher {
  TeaEngine({this.rounds = 32});

  final int rounds;
  final List<int> _key = List<int>.filled(4, 0);
  bool _encrypt = true;

  @override
  String get algorithmName => 'TEA';

  @override
  int get blockSize => 8;

  @override
  void init(bool forEncryption, CipherParameters? params) {
    final bytes = pad16Key((params as KeyParameter).key);
    for (var i = 0; i < 4; i++) {
      _key[i] = _beWord(bytes, i * 4);
    }
    _encrypt = forEncryption;
  }

  @override
  void reset() {}

  @override
  Uint8List process(Uint8List data) {
    final out = Uint8List(blockSize);
    processBlock(data, 0, out, 0);
    return out;
  }

  @override
  int processBlock(Uint8List inp, int inpOff, Uint8List out, int outOff) {
    var v0 = _beWord(inp, inpOff);
    var v1 = _beWord(inp, inpOff + 4);
    const delta = 0x9E3779B9;
    final k0 = _key[0], k1 = _key[1], k2 = _key[2], k3 = _key[3];
    if (_encrypt) {
      var sum = 0;
      for (var i = 0; i < rounds; i++) {
        sum = _m32(sum + delta);
        v0 = _m32(
          v0 + (_m32((v1 << 4) + k0) ^ _m32(v1 + sum) ^ _m32((v1 >> 5) + k1)),
        );
        v1 = _m32(
          v1 + (_m32((v0 << 4) + k2) ^ _m32(v0 + sum) ^ _m32((v0 >> 5) + k3)),
        );
      }
    } else {
      var sum = _m32(delta * rounds);
      for (var i = 0; i < rounds; i++) {
        v1 = _m32(
          v1 - (_m32((v0 << 4) + k2) ^ _m32(v0 + sum) ^ _m32((v0 >> 5) + k3)),
        );
        v0 = _m32(
          v0 - (_m32((v1 << 4) + k0) ^ _m32(v1 + sum) ^ _m32((v1 >> 5) + k1)),
        );
        sum = _m32(sum - delta);
      }
    }
    _writeBeWord(out, outOff, v0);
    _writeBeWord(out, outOff + 4, v1);
    return blockSize;
  }
}

/// XTEA：8 字节分组、128 位密钥、默认 32 轮。
class XteaEngine implements BlockCipher {
  XteaEngine({this.rounds = 32});

  final int rounds;
  final List<int> _key = List<int>.filled(4, 0);
  bool _encrypt = true;

  @override
  String get algorithmName => 'XTEA';

  @override
  int get blockSize => 8;

  @override
  void init(bool forEncryption, CipherParameters? params) {
    final bytes = pad16Key((params as KeyParameter).key);
    for (var i = 0; i < 4; i++) {
      _key[i] = _beWord(bytes, i * 4);
    }
    _encrypt = forEncryption;
  }

  @override
  void reset() {}

  @override
  Uint8List process(Uint8List data) {
    final out = Uint8List(blockSize);
    processBlock(data, 0, out, 0);
    return out;
  }

  @override
  int processBlock(Uint8List inp, int inpOff, Uint8List out, int outOff) {
    var v0 = _beWord(inp, inpOff);
    var v1 = _beWord(inp, inpOff + 4);
    const delta = 0x9E3779B9;
    if (_encrypt) {
      var sum = 0;
      final limit = _m32(delta * rounds);
      while (sum != limit) {
        v0 = _m32(
          v0 + (_m32((_m32(v1 << 4) ^ (v1 >> 5)) + v1) ^ _m32(sum + _key[sum & 3])),
        );
        sum = _m32(sum + delta);
        v1 = _m32(
          v1 +
              (_m32((_m32(v0 << 4) ^ (v0 >> 5)) + v0) ^
                  _m32(sum + _key[(sum >> 11) & 3])),
        );
      }
    } else {
      var sum = _m32(delta * rounds);
      while (sum != 0) {
        v1 = _m32(
          v1 -
              (_m32((_m32(v0 << 4) ^ (v0 >> 5)) + v0) ^
                  _m32(sum + _key[(sum >> 11) & 3])),
        );
        sum = _m32(sum - delta);
        v0 = _m32(
          v0 - (_m32((_m32(v1 << 4) ^ (v1 >> 5)) + v1) ^ _m32(sum + _key[sum & 3])),
        );
      }
    }
    _writeBeWord(out, outOff, v0);
    _writeBeWord(out, outOff + 4, v1);
    return blockSize;
  }
}

/// RC5-32/12/16：8 字节分组（小端组字）、默认 12 轮。
class Rc5Engine implements BlockCipher {
  Rc5Engine({this.rounds = 12});

  static const int _p32 = 0xB7E15163;
  static const int _q32 = 0x9E3779B9;

  final int rounds;
  late List<int> _s;
  bool _encrypt = true;

  @override
  String get algorithmName => 'RC5';

  @override
  int get blockSize => 8;

  @override
  void init(bool forEncryption, CipherParameters? params) {
    final key = (params as KeyParameter).key;
    _s = _schedule(key);
    _encrypt = forEncryption;
  }

  /// RC5 密钥扩展：L 按小端组字，S 先填 P/Q，再混合 3 轮。
  List<int> _schedule(Uint8List key) {
    final c = (key.length / 4).ceil().clamp(1, 1 << 30);
    final l = List<int>.filled(c, 0);
    for (var i = 0; i < key.length; i++) {
      l[i >> 2] = _m32(l[i >> 2] + ((key[i] & 0xFF) << (8 * (i & 3))));
    }
    final t = 2 * (rounds + 1);
    final s = List<int>.filled(t, 0);
    s[0] = _p32;
    for (var i = 1; i < t; i++) {
      s[i] = _m32(s[i - 1] + _q32);
    }
    var a = 0;
    var b = 0;
    var i = 0;
    var j = 0;
    final iter = 3 * (t > c ? t : c);
    for (var k = 0; k < iter; k++) {
      a = _rotl(_m32(s[i] + a + b), 3);
      s[i] = a;
      b = _rotl(_m32(l[j] + a + b), _m32(a + b));
      l[j] = b;
      i = (i + 1) % t;
      j = (j + 1) % c;
    }
    return s;
  }

  @override
  void reset() {}

  @override
  Uint8List process(Uint8List data) {
    final out = Uint8List(blockSize);
    processBlock(data, 0, out, 0);
    return out;
  }

  @override
  int processBlock(Uint8List inp, int inpOff, Uint8List out, int outOff) {
    var a = _leWord(inp, inpOff);
    var b = _leWord(inp, inpOff + 4);
    final s = _s;
    if (_encrypt) {
      a = _m32(a + s[0]);
      b = _m32(b + s[1]);
      for (var r = 1; r <= rounds; r++) {
        a = _m32(_rotl(a ^ b, b) + s[2 * r]);
        b = _m32(_rotl(b ^ a, a) + s[2 * r + 1]);
      }
    } else {
      for (var r = rounds; r >= 1; r--) {
        b = _m32(_rotr(_m32(b - s[2 * r + 1]), a) ^ a);
        a = _m32(_rotr(_m32(a - s[2 * r]), b) ^ b);
      }
      b = _m32(b - s[1]);
      a = _m32(a - s[0]);
    }
    _writeLeWord(out, outOff, a);
    _writeLeWord(out, outOff + 4, b);
    return blockSize;
  }
}

/// RC6-32/20/16：16 字节分组、默认 20 轮（与 Bouncy Castle 一致的小端组字）。
class Rc6Engine implements BlockCipher {
  Rc6Engine({this.rounds = 20});

  static const int _p32 = 0xB7E15163;
  static const int _q32 = 0x9E3779B9;

  final int rounds;
  late List<int> _s;
  bool _encrypt = true;

  @override
  String get algorithmName => 'RC6';

  @override
  int get blockSize => 16;

  @override
  void init(bool forEncryption, CipherParameters? params) {
    _s = _schedule((params as KeyParameter).key);
    _encrypt = forEncryption;
  }

  List<int> _schedule(Uint8List key) {
    final b = key.length;
    final c = (b / 4).ceil().clamp(1, 1 << 30);
    final l = List<int>.filled(c, 0);
    for (var i = b - 1; i >= 0; i--) {
      l[i >> 2] = _m32((l[i >> 2] << 8) + (key[i] & 0xFF));
    }
    final s = List<int>.filled(2 * rounds + 4, 0);
    s[0] = _p32;
    for (var i = 1; i < s.length; i++) {
      s[i] = _m32(s[i - 1] + _q32);
    }
    var a = 0;
    var bb = 0;
    var i = 0;
    var j = 0;
    final iter = 3 * (l.length > s.length ? l.length : s.length);
    for (var k = 0; k < iter; k++) {
      a = s[i] = _rotl(_m32(s[i] + a + bb), 3);
      bb = l[j] = _rotl(_m32(l[j] + a + bb), _m32(a + bb));
      i = (i + 1) % s.length;
      j = (j + 1) % l.length;
    }
    return s;
  }

  /// f(w) = rotl(w * (2w + 1), 5)。
  int _f(int w) {
    final product = (w * _m32(2 * w + 1)) & _mask32;
    return _rotl(product, 5);
  }

  @override
  void reset() {}

  @override
  Uint8List process(Uint8List data) {
    final out = Uint8List(blockSize);
    processBlock(data, 0, out, 0);
    return out;
  }

  @override
  int processBlock(Uint8List inp, int inpOff, Uint8List out, int outOff) {
    final s = _s;
    var a = _leWord(inp, inpOff);
    var b = _leWord(inp, inpOff + 4);
    var c = _leWord(inp, inpOff + 8);
    var d = _leWord(inp, inpOff + 12);
    if (_encrypt) {
      b = _m32(b + s[0]);
      d = _m32(d + s[1]);
      for (var r = 1; r <= rounds; r++) {
        final t = _f(b);
        final u = _f(d);
        a = _m32(_rotl(a ^ t, u) + s[2 * r]);
        c = _m32(_rotl(c ^ u, t) + s[2 * r + 1]);
        final tmp = a;
        a = b;
        b = c;
        c = d;
        d = tmp;
      }
      final result = <int>[
        _m32(a + s[2 * rounds + 2]),
        b,
        _m32(c + s[2 * rounds + 3]),
        d,
      ];
      for (var i = 0; i < 4; i++) {
        _writeLeWord(out, outOff + i * 4, result[i]);
      }
    } else {
      c = _m32(c - s[2 * rounds + 3]);
      a = _m32(a - s[2 * rounds + 2]);
      for (var r = rounds; r >= 1; r--) {
        final tmp = d;
        d = c;
        c = b;
        b = a;
        a = tmp;
        final t = _f(b);
        final u = _f(d);
        c = _m32(_rotr(_m32(c - s[2 * r + 1]), t) ^ u);
        a = _m32(_rotr(_m32(a - s[2 * r]), u) ^ t);
      }
      final result = <int>[a, _m32(b - s[0]), c, _m32(d - s[1])];
      for (var i = 0; i < 4; i++) {
        _writeLeWord(out, outOff + i * 4, result[i]);
      }
    }
    return blockSize;
  }
}

/// SM4（GB/T 32907-2016）：16 字节分组、128 位密钥、32 轮。
class Sm4Engine implements BlockCipher {
  Sm4Engine();

  static const List<int> _sbox = <int>[
    0xd6, 0x90, 0xe9, 0xfe, 0xcc, 0xe1, 0x3d, 0xb7, 0x16, 0xb6, 0x14, 0xc2,
    0x28, 0xfb, 0x2c, 0x05, 0x2b, 0x67, 0x9a, 0x76, 0x2a, 0xbe, 0x04, 0xc3,
    0xaa, 0x44, 0x13, 0x26, 0x49, 0x86, 0x06, 0x99, 0x9c, 0x42, 0x50, 0xf4,
    0x91, 0xef, 0x98, 0x7a, 0x33, 0x54, 0x0b, 0x43, 0xed, 0xcf, 0xac, 0x62,
    0xe4, 0xb3, 0x1c, 0xa9, 0xc9, 0x08, 0xe8, 0x95, 0x80, 0xdf, 0x94, 0xfa,
    0x75, 0x8f, 0x3f, 0xa6, 0x47, 0x07, 0xa7, 0xfc, 0xf3, 0x73, 0x17, 0xba,
    0x83, 0x59, 0x3c, 0x19, 0xe6, 0x85, 0x4f, 0xa8, 0x68, 0x6b, 0x81, 0xb2,
    0x71, 0x64, 0xda, 0x8b, 0xf8, 0xeb, 0x0f, 0x4b, 0x70, 0x56, 0x9d, 0x35,
    0x1e, 0x24, 0x0e, 0x5e, 0x63, 0x58, 0xd1, 0xa2, 0x25, 0x22, 0x7c, 0x3b,
    0x01, 0x21, 0x78, 0x87, 0xd4, 0x00, 0x46, 0x57, 0x9f, 0xd3, 0x27, 0x52,
    0x4c, 0x36, 0x02, 0xe7, 0xa0, 0xc4, 0xc8, 0x9e, 0xea, 0xbf, 0x8a, 0xd2,
    0x40, 0xc7, 0x38, 0xb5, 0xa3, 0xf7, 0xf2, 0xce, 0xf9, 0x61, 0x15, 0xa1,
    0xe0, 0xae, 0x5d, 0xa4, 0x9b, 0x34, 0x1a, 0x55, 0xad, 0x93, 0x32, 0x30,
    0xf5, 0x8c, 0xb1, 0xe3, 0x1d, 0xf6, 0xe2, 0x2e, 0x82, 0x66, 0xca, 0x60,
    0xc0, 0x29, 0x23, 0xab, 0x0d, 0x53, 0x4e, 0x6f, 0xd5, 0xdb, 0x37, 0x45,
    0xde, 0xfd, 0x8e, 0x2f, 0x03, 0xff, 0x6a, 0x72, 0x6d, 0x6c, 0x5b, 0x51,
    0x8d, 0x1b, 0xaf, 0x92, 0xbb, 0xdd, 0xbc, 0x7f, 0x11, 0xd9, 0x5c, 0x41,
    0x1f, 0x10, 0x5a, 0xd8, 0x0a, 0xc1, 0x31, 0x88, 0xa5, 0xcd, 0x7b, 0xbd,
    0x2d, 0x74, 0xd0, 0x12, 0xb8, 0xe5, 0xb4, 0xb0, 0x89, 0x69, 0x97, 0x4a,
    0x0c, 0x96, 0x77, 0x7e, 0x65, 0xb9, 0xf1, 0x09, 0xc5, 0x6e, 0xc6, 0x84,
    0x18, 0xf0, 0x7d, 0xec, 0x3a, 0xdc, 0x4d, 0x20, 0x79, 0xee, 0x5f, 0x3e,
    0xd7, 0xcb, 0x39, 0x48,
  ];

  static const List<int> _ck = <int>[
    0x00070e15, 0x1c232a31, 0x383f464d, 0x545b6269, 0x70777e85, 0x8c939aa1,
    0xa8afb6bd, 0xc4cbd2d9, 0xe0e7eef5, 0xfc030a11, 0x181f262d, 0x343b4249,
    0x50575e65, 0x6c737a81, 0x888f969d, 0xa4abb2b9, 0xc0c7ced5, 0xdce3eaf1,
    0xf8ff060d, 0x141b2229, 0x30373e45, 0x4c535a61, 0x686f767d, 0x848b9299,
    0xa0a7aeb5, 0xbcc3cad1, 0xd8dfe6ed, 0xf4fb0209, 0x10171e25, 0x2c333a41,
    0x484f565d, 0x646b7279,
  ];

  static const List<int> _fk = <int>[
    0xa3b1bac6,
    0x56aa3350,
    0x677d9197,
    0xb27022dc,
  ];

  final List<int> _rk = List<int>.filled(32, 0);
  bool _encrypt = true;

  @override
  String get algorithmName => 'SM4';

  @override
  int get blockSize => 16;

  int _tau(int x) {
    final b =
        (_sbox[(x >> 24) & 0xFF] << 24) |
        (_sbox[(x >> 16) & 0xFF] << 16) |
        (_sbox[(x >> 8) & 0xFF] << 8) |
        _sbox[x & 0xFF];
    return _m32(b);
  }

  int _tauL1(int x) {
    final b = _tau(x);
    return _m32(b ^ _rotl(b, 2) ^ _rotl(b, 10) ^ _rotl(b, 18) ^ _rotl(b, 24));
  }

  int _tauL2(int x) {
    final b = _tau(x);
    return _m32(b ^ _rotl(b, 13) ^ _rotl(b, 23));
  }

  @override
  void init(bool forEncryption, CipherParameters? params) {
    final key = (params as KeyParameter).key;
    if (key.length != 16) {
      throw CipherFailure('SM4 key must be 16 bytes, got ${key.length}');
    }
    final k = <int>[
      _m32(_beWord(key, 0) ^ _fk[0]),
      _m32(_beWord(key, 4) ^ _fk[1]),
      _m32(_beWord(key, 8) ^ _fk[2]),
      _m32(_beWord(key, 12) ^ _fk[3]),
    ];
    for (var i = 0; i < 32; i++) {
      final t = _m32(k[(i + 1) % 4] ^ k[(i + 2) % 4] ^ k[(i + 3) % 4] ^ _ck[i]);
      k[i % 4] = _m32(k[i % 4] ^ _tauL2(t));
      _rk[i] = k[i % 4];
    }
    _encrypt = forEncryption;
  }

  @override
  void reset() {}

  @override
  Uint8List process(Uint8List data) {
    final out = Uint8List(blockSize);
    processBlock(data, 0, out, 0);
    return out;
  }

  @override
  int processBlock(Uint8List inp, int inpOff, Uint8List out, int outOff) {
    final x = <int>[
      _beWord(inp, inpOff),
      _beWord(inp, inpOff + 4),
      _beWord(inp, inpOff + 8),
      _beWord(inp, inpOff + 12),
    ];
    for (var i = 0; i < 32; i += 4) {
      // 解密时轮密钥按逆序使用：rk[31-i], rk[30-i], rk[29-i], rk[28-i]
      final base = _encrypt ? i : 31 - i;
      final k0 = _rk[_encrypt ? base : base];
      final k1 = _rk[_encrypt ? base + 1 : base - 1];
      final k2 = _rk[_encrypt ? base + 2 : base - 2];
      final k3 = _rk[_encrypt ? base + 3 : base - 3];
      x[0] = _m32(x[0] ^ _tauL1(x[1] ^ x[2] ^ x[3] ^ k0));
      x[1] = _m32(x[1] ^ _tauL1(x[2] ^ x[3] ^ x[0] ^ k1));
      x[2] = _m32(x[2] ^ _tauL1(x[3] ^ x[0] ^ x[1] ^ k2));
      x[3] = _m32(x[3] ^ _tauL1(x[0] ^ x[1] ^ x[2] ^ k3));
    }
    // 反序输出 X35 X34 X33 X32
    _writeBeWord(out, outOff, x[3]);
    _writeBeWord(out, outOff + 4, x[2]);
    _writeBeWord(out, outOff + 8, x[1]);
    _writeBeWord(out, outOff + 12, x[0]);
    return blockSize;
  }
}

/// Rabbit 流密码（RFC 4503，与 CryptoJS.Rabbit 位级一致）：128 位密钥 + 64 位 IV。
class RabbitEngine implements StreamCipher {
  final List<int> _x = List<int>.filled(8, 0);
  final List<int> _c = List<int>.filled(8, 0);
  int _carry = 0;

  /// 当前 16 字节密钥流与已消费的字节数。
  final Uint8List _keystream = Uint8List(16);
  int _position = 16;

  bool _ready = false;

  @override
  String get algorithmName => 'Rabbit';

  @override
  void init(bool forEncryption, CipherParameters? params) {
    Uint8List key;
    Uint8List? iv;
    if (params is ParametersWithIV) {
      iv = params.iv;
      key = (params.parameters as KeyParameter).key;
    } else {
      key = (params as KeyParameter).key;
    }
    if (key.length != 16) {
      throw CipherFailure('Rabbit key must be 16 bytes, got ${key.length}');
    }
    if (iv != null && iv.length != 8) {
      throw CipherFailure('Rabbit IV must be 8 bytes, got ${iv.length}');
    }
    final k = <int>[
      _leWord(key, 0),
      _leWord(key, 4),
      _leWord(key, 8),
      _leWord(key, 12),
    ];
    final x = _x;
    final c = _c;
    x[0] = k[0];
    x[1] = _m32((k[3] << 16) | (k[2] >> 16));
    x[2] = k[1];
    x[3] = _m32((k[0] << 16) | (k[3] >> 16));
    x[4] = k[2];
    x[5] = _m32((k[1] << 16) | (k[0] >> 16));
    x[6] = k[3];
    x[7] = _m32((k[2] << 16) | (k[1] >> 16));

    c[0] = _m32((k[2] << 16) | (k[2] >> 16));
    c[1] = _m32((k[0] & 0xFFFF0000) | (k[1] & 0x0000FFFF));
    c[2] = _m32((k[3] << 16) | (k[3] >> 16));
    c[3] = _m32((k[1] & 0xFFFF0000) | (k[2] & 0x0000FFFF));
    c[4] = _m32((k[0] << 16) | (k[0] >> 16));
    c[5] = _m32((k[2] & 0xFFFF0000) | (k[3] & 0x0000FFFF));
    c[6] = _m32((k[1] << 16) | (k[1] >> 16));
    c[7] = _m32((k[3] & 0xFFFF0000) | (k[0] & 0x0000FFFF));
    _carry = 0;

    for (var i = 0; i < 4; i++) {
      _nextState();
    }
    for (var i = 0; i < 8; i++) {
      c[i] ^= x[(i + 4) & 7];
    }

    if (iv != null) {
      final i0 = _leWord(iv, 0);
      final i2 = _leWord(iv, 4);
      final i1 = _m32((i0 >> 16) | (i2 & 0xFFFF0000));
      final i3 = _m32((i2 << 16) | (i0 & 0x0000FFFF));
      const index = <int>[0, 1, 2, 3, 0, 1, 2, 3];
      final parts = <int>[i0, i1, i2, i3];
      for (var i = 0; i < 8; i++) {
        c[i] ^= parts[index[i]];
      }
      for (var i = 0; i < 4; i++) {
        _nextState();
      }
    }

    _position = 16;
    _ready = true;
  }

  @override
  void reset() {
    _ready = false;
    _position = 16;
  }

  /// 一轮状态演进：计数器进位、g 函数、状态更新。
  void _nextState() {
    final x = _x;
    final c = _c;
    const step = <int>[
      0x4D34D34D,
      0xD34D34D3,
      0x34D34D34,
      0x4D34D34D,
      0xD34D34D3,
      0x34D34D34,
      0x4D34D34D,
      0xD34D34D3,
    ];
    var carry = _carry;
    for (var i = 0; i < 8; i++) {
      final sum = (c[i] & _mask32) + step[i] + carry;
      c[i] = sum & _mask32;
      carry = sum > _mask32 ? 1 : 0;
    }
    _carry = carry;

    final g = List<int>.filled(8, 0);
    for (var i = 0; i < 8; i++) {
      final gx = _m32(x[i] + c[i]);
      final ga = gx & 0xFFFF;
      final gb = gx >> 16;
      final gh = _m32(_m32(((ga * ga) >> 17) + ga * gb) >> 15) + gb * gb;
      final gl = _m32(_m32((gx & 0xFFFF0000) * gx) + _m32((gx & 0xFFFF) * gx));
      g[i] = _m32(gh ^ gl);
    }

    x[0] = _m32(g[0] + _rot16(g[7]) + _rot16(g[6]));
    x[1] = _m32(g[1] + _rot8(g[0]) + g[7]);
    x[2] = _m32(g[2] + _rot16(g[1]) + _rot16(g[0]));
    x[3] = _m32(g[3] + _rot8(g[2]) + g[1]);
    x[4] = _m32(g[4] + _rot16(g[3]) + _rot16(g[2]));
    x[5] = _m32(g[5] + _rot8(g[4]) + g[3]);
    x[6] = _m32(g[6] + _rot16(g[5]) + _rot16(g[4]));
    x[7] = _m32(g[7] + _rot8(g[6]) + g[5]);
  }

  int _rot16(int value) => _m32((value << 16) | (value >> 16));

  int _rot8(int value) => _m32((value << 8) | (value >> 24));

  /// 生成 16 字节密钥流。
  void _generateKeystream() {
    _nextState();
    final x = _x;
    final words = <int>[
      _m32(x[0] ^ (x[5] >> 16) ^ (x[3] << 16)),
      _m32(x[2] ^ (x[7] >> 16) ^ (x[5] << 16)),
      _m32(x[4] ^ (x[1] >> 16) ^ (x[7] << 16)),
      _m32(x[6] ^ (x[3] >> 16) ^ (x[1] << 16)),
    ];
    for (var i = 0; i < 4; i++) {
      _writeLeWord(_keystream, i * 4, words[i]);
    }
    _position = 0;
  }

  int _nextByte() {
    if (_position >= 16) _generateKeystream();
    return _keystream[_position++];
  }

  @override
  Uint8List process(Uint8List data) {
    final out = Uint8List(data.length);
    processBytes(data, 0, data.length, out, 0);
    return out;
  }

  @override
  int returnByte(int inp) => _nextByte() ^ inp;

  @override
  void processBytes(
    Uint8List inp,
    int inpOff,
    int len,
    Uint8List out,
    int outOff,
  ) {
    if (!_ready) throw CipherFailure('Rabbit is not initialized');
    for (var i = 0; i < len; i++) {
      out[outOff + i] = inp[inpOff + i] ^ _nextByte();
    }
  }
}
