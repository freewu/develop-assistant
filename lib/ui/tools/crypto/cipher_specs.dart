import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import 'cipher_core.dart';

/// 各对称算法的 [CipherSpec]：放在一起，工具页只引用常量，不直接依赖 pointycastle。
///
/// 密钥长度、分组大小、IV / nonce 要求都与 magic-tools 的对应工具一致：
/// 密钥按 UTF-8 文本取字节且长度必须精确匹配（RC4 除外），偏移量同样是 16/8 字节文本。

/// AES：128 / 192 / 256 位密钥，支持 GCM。
const CipherSpec kAesSpec = CipherSpec(
  name: 'AES',
  blockCipher: _aes,
  keyLengths: [16, 24, 32],
  ivLength: 16,
  modes: CipherMode.values,
);

/// DES：8 字节密钥（64 位含校验位，本工具直接用满）。
///
/// pointycastle 4.x 只保留了三重 DES 引擎，但 EDE 在 k1 = k2 = k3 时等价于单 DES，
/// 所以把 8 字节密钥重复三次当作 24 字节密钥交给 [DESedeEngine]。
const CipherSpec kDesSpec = CipherSpec(
  name: 'DES',
  blockCipher: _desede,
  blockSize: 8,
  keyLengths: [8],
  ivLength: 8,
  keyTransform: _desKey3,
);

/// 3DES：16 字节（双倍长）或 24 字节（三倍长）密钥。
const CipherSpec kTripleDesSpec = CipherSpec(
  name: '3DES',
  blockCipher: _desede,
  blockSize: 8,
  keyLengths: [16, 24],
  ivLength: 8,
);

/// RC2：RFC 2268，8 字节分组，密钥档位同 AES 家族。
const CipherSpec kRc2Spec = CipherSpec(
  name: 'RC2',
  blockCipher: _rc2,
  blockSize: 8,
  keyLengths: [16, 24, 32],
  ivLength: 8,
);

/// Blowfish：8 字节分组，密钥档位同 AES 家族。
const CipherSpec kBlowfishSpec = CipherSpec(
  name: 'Blowfish',
  blockCipher: _blowfish,
  blockSize: 8,
  keyLengths: [16, 24, 32],
  ivLength: 8,
);

/// RC4：流式，密钥任意长度（1~256 字节），没有偏移量 / 模式 / 填充。
const CipherSpec kRc4Spec = CipherSpec(
  name: 'RC4',
  streamCipher: _rc4,
  keyLengths: [],
  anyKeyLength: true,
  stream: true,
);

/// ChaCha20：RFC 7539（12 字节 nonce），32 字节密钥，计数器从 0 开始。
const CipherSpec kChaCha20Spec = CipherSpec(
  name: 'ChaCha20',
  streamCipher: _chacha7539,
  keyLengths: [32],
  ivLength: 12,
  stream: true,
);

// 引擎工厂写成顶层函数，才能放进 const CipherSpec。
BlockCipher _aes() => AESEngine();
Uint8List _desKey3(Uint8List key) =>
    Uint8List.fromList([...key, ...key, ...key]);
BlockCipher _desede() => DESedeEngine();
BlockCipher _rc2() => RC2Engine();
BlockCipher _blowfish() => BlowfishEngine();
StreamCipher _rc4() => RC4Engine();
StreamCipher _chacha7539() => ChaCha7539Engine();
