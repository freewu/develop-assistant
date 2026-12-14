import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// 加解密工具链的公共底座：模式、填充与「密钥 + 偏移量 → 密文」的统一入口。
///
/// 这一层不依赖 Flutter，可以直接在 `test/crypto_test.dart` 里用标准向量验证，
/// 界面部分见 `cipher_workbench.dart`。

/// 分组模式。[gcm] 只有 AES 支持（认证加密，输出末尾带 16 字节 tag）。
enum CipherMode {
  cbc('CBC'),
  cfb('CFB'),
  ctr('CTR'),
  ofb('OFB'),
  ecb('ECB'),
  gcm('GCM');

  const CipherMode(this.label);

  final String label;

  /// ECB 与 GCM 之外都要 IV；GCM 的 IV（nonce）单独校验长度。
  bool get needsIv => this != CipherMode.ecb;

  /// 是否把整体数据当作流处理（不需要按块对齐，填充也无意义）。
  bool get isStreamlike => this == CipherMode.cfb || this == CipherMode.ctr || this == CipherMode.ofb;

  static CipherMode parse(String value) => CipherMode.values.firstWhere(
    (mode) => mode.label == value,
    orElse: () => CipherMode.cbc,
  );
}

/// 填充方案，与 magic-tools（CryptoJS）保持同一套命名。
enum CipherPadding {
  pkcs7('Pkcs7'),
  ansiX923('AnsiX923'),
  iso10126('Iso10126'),
  iso97971('Iso97971'),
  zero('ZeroPadding');

  const CipherPadding(this.label);

  final String label;

  static CipherPadding parse(String value) => CipherPadding.values.firstWhere(
    (padding) => padding.label == value,
    orElse: () => CipherPadding.pkcs7,
  );
}

/// 密文 / 明文的展示编码。
enum CipherFormat {
  hex('HEX'),
  base64('Base64');

  const CipherFormat(this.label);

  final String label;

  static CipherFormat parse(String value) => CipherFormat.values.firstWhere(
    (format) => format.label.toLowerCase() == value.toLowerCase(),
    orElse: () => CipherFormat.base64,
  );
}

/// 加解密过程中的可读错误（密钥长度不对、密文损坏等），界面直接展示 [message]。
class CipherFailure implements Exception {
  CipherFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 一个对称算法的规格：引擎、块大小、允许的密钥长度、IV / nonce 要求。
class CipherSpec {
  const CipherSpec({
    required this.name,
    this.blockCipher,
    this.streamCipher,
    this.blockSize = 16,
    required this.keyLengths,
    this.ivLength,
    this.modes = const [CipherMode.cbc, CipherMode.cfb, CipherMode.ctr, CipherMode.ofb, CipherMode.ecb],
    this.paddings = CipherPadding.values,
    this.stream = false,
    this.anyKeyLength = false,
    this.keyTransform,
  });

  /// 算法名（展示与测试用）。
  final String name;

  /// 分组算法引擎；[stream] 为 false 时必填。
  final BlockCipher Function()? blockCipher;

  /// 流算法引擎（RC4 / ChaCha20）；[stream] 为 true 时必填，此时忽略 [modes] / [paddings]。
  final StreamCipher Function()? streamCipher;

  /// 分组字节数（流算法不用）。
  final int blockSize;

  /// 允许的密钥长度（字节）。
  final List<int> keyLengths;

  /// IV / nonce 长度（字节）；null 表示不需要。
  final int? ivLength;

  /// 支持的分组模式。
  final List<CipherMode> modes;

  /// 支持的填充方案。
  final List<CipherPadding> paddings;

  /// 是否流式算法（RC4、ChaCha20）。
  final bool stream;

  /// 引擎初始化前对密钥做的变换（如单 DES 用 K|K|K 走 3DES 引擎）。
  final Uint8List Function(Uint8List key)? keyTransform;

  /// 密钥长度是否不限（RC4：1~256 字节任意长度）。为 true 时忽略 [keyLengths]。
  final bool anyKeyLength;

  /// IV 是否真正参与运算（ECB 不需要 IV）。
  bool needsIv(CipherMode mode) => ivLength != null && mode.needsIv;

  /// 该模式下 IV / nonce 需要的字节数；不需要则为 null。
  ///
  /// GCM 按 RFC 5288 建议固定 12 字节，其余块模式用算法本身的块大小。
  int? ivLengthFor(CipherMode mode) {
    if (ivLength == null || !mode.needsIv) return null;
    return mode == CipherMode.gcm ? 12 : ivLength;
  }

  String get keyLengthHint => keyLengths.join(' / ');
}

/// 加解密一次调用需要的全部参数。
class CipherRequest {
  const CipherRequest({
    required this.encrypt,
    required this.data,
    required this.key,
    this.iv,
    this.mode = CipherMode.cbc,
    this.padding = CipherPadding.pkcs7,
  });

  final bool encrypt;
  final Uint8List data;
  final Uint8List key;
  final Uint8List? iv;
  final CipherMode mode;
  final CipherPadding padding;
}

/// 按 [spec] 加解密。出错统一抛 [CipherFailure]。
Uint8List cipherProcess(CipherSpec spec, CipherRequest plain) {
  _checkKey(spec, plain.key);
  final request = spec.keyTransform == null
      ? plain
      : CipherRequest(
          encrypt: plain.encrypt,
          data: plain.data,
          key: spec.keyTransform!(plain.key),
          iv: plain.iv,
          mode: plain.mode,
          padding: plain.padding,
        );
  if (spec.stream) {
    return _processStream(spec, request);
  }
  final mode = request.mode;
  if (mode == CipherMode.gcm) {
    return _processGcm(spec, request);
  }
  final iv = _checkIv(spec, request, mode);
  final blockSize = spec.blockSize;
  final input = request.encrypt
      ? padBytes(request.data, blockSize, request.padding)
      : request.data;
  if (input.length % blockSize != 0) {
    throw CipherFailure('ciphertext length (${input.length}) is not a multiple of $blockSize');
  }

  final engine = spec.blockCipher!();
  final cipher = _wrapMode(engine, mode);
  // ECB 没有偏移量，引擎只接受裸 KeyParameter。
  final params = iv == null
      ? KeyParameter(request.key)
      : ParametersWithIV<KeyParameter>(KeyParameter(request.key), iv);
  cipher.init(request.encrypt, params);

  final out = Uint8List(input.length);
  for (var offset = 0; offset < input.length; offset += blockSize) {
    cipher.processBlock(input, offset, out, offset);
  }
  if (request.encrypt) return out;
  return unpadBytes(out, blockSize, request.padding);
}

Uint8List _processStream(CipherSpec spec, CipherRequest request) {
  final cipher = spec.streamCipher!();
  final iv = request.iv;
  if (spec.ivLength != null) {
    if (iv == null || iv.length != spec.ivLength) {
      throw CipherFailure('nonce must be ${spec.ivLength} bytes');
    }
    cipher.init(
      request.encrypt,
      ParametersWithIV<KeyParameter>(KeyParameter(request.key), iv),
    );
  } else {
    cipher.init(request.encrypt, KeyParameter(request.key));
  }
  return cipher.process(request.data);
}

Uint8List _processGcm(CipherSpec spec, CipherRequest request) {
  final iv = request.iv;
  if (iv == null || iv.isEmpty) throw CipherFailure('GCM needs a nonce');
  final engine = GCMBlockCipher(spec.blockCipher!());
  engine.init(
    request.encrypt,
    AEADParameters(KeyParameter(request.key), 128, iv, Uint8List(0)),
  );
  return engine.process(request.data);
}

BlockCipher _wrapMode(BlockCipher engine, CipherMode mode) => switch (mode) {
  CipherMode.ecb => ECBBlockCipher(engine),
  CipherMode.cbc => CBCBlockCipher(engine),
  CipherMode.cfb => CFBBlockCipher(engine, engine.blockSize),
  CipherMode.ctr => SICBlockCipher(engine.blockSize, SICStreamCipher(engine)),
  CipherMode.ofb => OFBBlockCipher(engine, engine.blockSize),
  CipherMode.gcm => GCMBlockCipher(engine),
};

void _checkKey(CipherSpec spec, Uint8List key) {
  if (spec.anyKeyLength) {
    if (key.isEmpty || key.length > 256) {
      throw CipherFailure('${spec.name} key must be 1..256 bytes, got ${key.length}');
    }
    return;
  }
  if (!spec.keyLengths.contains(key.length)) {
    throw CipherFailure(
      '${spec.name} key must be ${spec.keyLengths.join(' / ')} bytes, got ${key.length}',
    );
  }
}

Uint8List? _checkIv(CipherSpec spec, CipherRequest request, CipherMode mode) {
  if (!spec.needsIv(mode)) return null;
  final iv = request.iv;
  final expected = spec.ivLengthFor(mode)!;
  if (iv == null || iv.length != expected) {
    throw CipherFailure('${mode.label} IV must be $expected bytes');
  }
  return iv;
}

/// 按 [padding] 补齐到 [blockSize] 的整数倍（一定至少补 1 字节，ZeroPadding 除外）。
Uint8List padBytes(Uint8List data, int blockSize, CipherPadding padding) {
  final rest = data.length % blockSize;
  if (padding == CipherPadding.zero) {
    if (rest == 0) return data;
    final out = Uint8List(data.length + blockSize - rest)..setAll(0, data);
    return out;
  }
  final padLength = blockSize - rest;
  final out = Uint8List(data.length + padLength)..setAll(0, data);
  switch (padding) {
    case CipherPadding.pkcs7:
      for (var i = 0; i < padLength; i++) {
        out[data.length + i] = padLength;
      }
    case CipherPadding.ansiX923:
      out[out.length - 1] = padLength;
    case CipherPadding.iso10126:
      final random = Random.secure();
      for (var i = 0; i < padLength - 1; i++) {
        out[data.length + i] = random.nextInt(256);
      }
      out[out.length - 1] = padLength;
    case CipherPadding.iso97971:
      out[data.length] = 0x80;
    case CipherPadding.zero:
      break;
  }
  return out;
}

/// 去掉 [padding] 补上的字节。
Uint8List unpadBytes(Uint8List data, int blockSize, CipherPadding padding) {
  if (data.isEmpty) throw CipherFailure('ciphertext is empty');
  switch (padding) {
    case CipherPadding.zero:
      var end = data.length;
      while (end > 0 && data[end - 1] == 0) {
        end--;
      }
      return Uint8List.sublistView(data, 0, end);
    case CipherPadding.iso97971:
      var end = data.length;
      while (end > 0 && data[end - 1] == 0) {
        end--;
      }
      if (end == 0 || data[end - 1] != 0x80) {
        throw CipherFailure('invalid ISO97971 padding');
      }
      return Uint8List.sublistView(data, 0, end - 1);
    case CipherPadding.pkcs7:
      final padLength = data.last;
      if (padLength < 1 || padLength > blockSize) {
        throw CipherFailure('invalid PKCS7 padding');
      }
      for (var i = 0; i < padLength; i++) {
        if (data[data.length - 1 - i] != padLength) {
          throw CipherFailure('invalid PKCS7 padding');
        }
      }
      return Uint8List.sublistView(data, 0, data.length - padLength);
    case CipherPadding.ansiX923:
      final padLength = data.last;
      if (padLength < 1 || padLength > blockSize) {
        throw CipherFailure('invalid AnsiX923 padding');
      }
      for (var i = 1; i < padLength; i++) {
        if (data[data.length - 1 - i] != 0) {
          throw CipherFailure('invalid AnsiX923 padding');
        }
      }
      return Uint8List.sublistView(data, 0, data.length - padLength);
    case CipherPadding.iso10126:
      final padLength = data.last;
      if (padLength < 1 || padLength > blockSize) {
        throw CipherFailure('invalid Iso10126 padding');
      }
      return Uint8List.sublistView(data, 0, data.length - padLength);
  }
}
