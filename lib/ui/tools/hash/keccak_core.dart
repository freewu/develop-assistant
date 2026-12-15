import 'dart:convert';

import '../codec/codec_bytes.dart';

/// Keccak-f[1600] 引擎 + SHA-3 / SHAKE / 原始 Keccak 包装。
///
/// 与 magic-tools 的 `Hash/keccak.ts` 逐字节等价：
/// - NIST SHA3：域字节 `0x06`，固定输出长度；
/// - SHAKE128/256：域字节 `0x1F`，输出长度由调用方以 bit 指定；
/// - 原始 Keccak：域字节 `0x01`（以太坊使用的 Keccak-256 即此系列）。
///
/// 纯 BigInt 实现，不依赖 Flutter，便于直接单测。

final BigInt _mask64 = (BigInt.one << 64) - BigInt.one;

/// 轮常数 RC[0..23]。
final List<BigInt> _rc = <BigInt>[
  BigInt.parse('0000000000000001', radix: 16),
  BigInt.parse('0000000000008082', radix: 16),
  BigInt.parse('800000000000808a', radix: 16),
  BigInt.parse('8000000080008000', radix: 16),
  BigInt.parse('000000000000808b', radix: 16),
  BigInt.parse('0000000080000001', radix: 16),
  BigInt.parse('8000000080008081', radix: 16),
  BigInt.parse('8000000000008009', radix: 16),
  BigInt.parse('000000000000008a', radix: 16),
  BigInt.parse('0000000000000088', radix: 16),
  BigInt.parse('0000000080008009', radix: 16),
  BigInt.parse('000000008000000a', radix: 16),
  BigInt.parse('000000008000808b', radix: 16),
  BigInt.parse('800000000000008b', radix: 16),
  BigInt.parse('8000000000008089', radix: 16),
  BigInt.parse('8000000000008003', radix: 16),
  BigInt.parse('8000000000008002', radix: 16),
  BigInt.parse('8000000000000080', radix: 16),
  BigInt.parse('000000000000800a', radix: 16),
  BigInt.parse('800000008000000a', radix: 16),
  BigInt.parse('8000000080008081', radix: 16),
  BigInt.parse('8000000000008080', radix: 16),
  BigInt.parse('0000000080000001', radix: 16),
  BigInt.parse('8000000080008008', radix: 16),
];

/// 每个 lane 的循环位移量 r[y][x]。
const List<List<int>> _rot = <List<int>>[
  <int>[0, 1, 62, 28, 27],
  <int>[36, 44, 6, 55, 20],
  <int>[3, 10, 43, 25, 39],
  <int>[41, 45, 15, 21, 8],
  <int>[18, 2, 61, 56, 14],
];

BigInt _rotl(BigInt x, int n) {
  if (n == 0) return x;
  return ((x << n) | (x >> (64 - n))) & _mask64;
}

/// Keccak-f[1600] 置换（就地）。
void _keccakF(List<List<BigInt>> s) {
  final c = List<BigInt>.filled(5, BigInt.zero);
  final d = List<BigInt>.filled(5, BigInt.zero);
  for (int round = 0; round < 24; round++) {
    for (int x = 0; x < 5; x++) {
      c[x] = s[0][x] ^ s[1][x] ^ s[2][x] ^ s[3][x] ^ s[4][x];
    }
    for (int x = 0; x < 5; x++) {
      d[x] = c[(x + 4) % 5] ^ _rotl(c[(x + 1) % 5], 1);
    }
    for (int y = 0; y < 5; y++) {
      for (int x = 0; x < 5; x++) {
        s[y][x] ^= d[x];
      }
    }
    final b = List<List<BigInt>>.generate(
      5,
      (_) => List<BigInt>.filled(5, BigInt.zero),
    );
    for (int y = 0; y < 5; y++) {
      for (int x = 0; x < 5; x++) {
        b[(2 * x + 3 * y) % 5][y] = _rotl(s[y][x], _rot[y][x]);
      }
    }
    for (int y = 0; y < 5; y++) {
      for (int x = 0; x < 5; x++) {
        final notNext = (~b[y][(x + 1) % 5]) & _mask64;
        s[y][x] = b[y][x] ^ (notNext & b[y][(x + 2) % 5]);
      }
    }
    s[0][0] ^= _rc[round];
  }
}

void _xorByte(List<List<BigInt>> s, int p, int b) {
  final lane = p ~/ 8;
  final x = lane % 5;
  final y = lane ~/ 5;
  s[y][x] ^= BigInt.from(b) << (8 * (p % 8));
}

int _readByte(List<List<BigInt>> s, int p) {
  final lane = p ~/ 8;
  final x = lane % 5;
  final y = lane ~/ 5;
  return ((s[y][x] >> (8 * (p % 8))) & BigInt.from(0xff)).toInt();
}

/// 通用海绵：吸收速度 [rate]（字节）、填充域字节 [suffix]、输出 [outBytes] 字节。
///
/// 供 cSHAKE / KMAC / TupleHash 等 SP 800-185 算法直接调用。
List<int> keccakBytes(
  List<int> message, {
  required int rate,
  required int suffix,
  required int outBytes,
}) {
  final s = List<List<BigInt>>.generate(
    5,
    (_) => List<BigInt>.filled(5, BigInt.zero),
  );

  int pos = 0;
  int rem = message.length;
  while (rem >= rate) {
    for (int p = 0; p < rate; p++) {
      _xorByte(s, p, message[pos + p]);
    }
    _keccakF(s);
    pos += rate;
    rem -= rate;
  }
  for (int p = 0; p < rem; p++) {
    _xorByte(s, p, message[pos + p]);
  }
  _xorByte(s, rem, suffix);
  _xorByte(s, rate - 1, 0x80);
  _keccakF(s);

  final out = List<int>.filled(outBytes, 0);
  int done = 0;
  while (done < outBytes) {
    final n = rate < outBytes - done ? rate : outBytes - done;
    for (int p = 0; p < n; p++) {
      out[done + p] = _readByte(s, p);
    }
    done += n;
    if (done < outBytes) _keccakF(s);
  }
  return out;
}

String _digestHex(List<int> bytes, int rate, int suffix, int outBytes) =>
    bytesToHex(
      keccakBytes(bytes, rate: rate, suffix: suffix, outBytes: outBytes),
    );

List<int> _utf8(String text) => utf8.encode(text);

// -------- NIST SHA-3 (FIPS 202) --------
String sha3224(String text) => _digestHex(_utf8(text), 144, 0x06, 28);
String sha3256(String text) => _digestHex(_utf8(text), 136, 0x06, 32);
String sha3384(String text) => _digestHex(_utf8(text), 104, 0x06, 48);
String sha3512(String text) => _digestHex(_utf8(text), 72, 0x06, 64);

// -------- SHAKE (FIPS 202 可扩展输出) --------
String _shake(String text, int rate, int outBits) {
  if (outBits <= 0 || outBits % 8 != 0) {
    throw const FormatException('SHAKE 输出长度必须为 8 的正整数倍 (bit)');
  }
  return _digestHex(_utf8(text), rate, 0x1F, outBits ~/ 8);
}

String shake128(String text, int outBits) => _shake(text, 168, outBits);
String shake256(String text, int outBits) => _shake(text, 136, outBits);

// -------- 原始 Keccak (域字节 0x01, 如以太坊) --------
String keccak224(String text) => _digestHex(_utf8(text), 144, 0x01, 28);
String keccak256(String text) => _digestHex(_utf8(text), 136, 0x01, 32);
String keccak384(String text) => _digestHex(_utf8(text), 104, 0x01, 48);
String keccak512(String text) => _digestHex(_utf8(text), 72, 0x01, 64);
