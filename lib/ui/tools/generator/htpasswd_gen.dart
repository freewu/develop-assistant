/// htpasswd 生成核心算法（纯 Dart，不依赖 Flutter）。
///
/// 支持的加密方式与 `htpasswd` 命令对应：
/// - `bcrypt`（`$2y$`）   -> `htpasswd -B`
/// - `apr1`（Apache MD5） -> `htpasswd -m`
/// - `sha1`（`{SHA}`）    -> `htpasswd -s`
/// - `plain`（明文）      -> `htpasswd -p`
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;

import '../value/bcrypt_core.dart';

/// htpasswd 支持的加密方式。
enum HtpasswdMethod { bcrypt, apr1, sha1, plain }

const HtpasswdMethod kDefaultHtpasswdMethod = HtpasswdMethod.bcrypt;
const int kDefaultBcryptRounds = 10;
const int kBcryptRoundsMin = 4;
const int kBcryptRoundsMax = 15;
const String kForbiddenHtpasswdChars = ':\r\n';

/// 错误类型（界面按类型本地化）。
enum HtpasswdErrorKind {
  emptyUsername,
  emptyPassword,
  usernameColon,
  usernameNewline,
  passwordColon,
  passwordNewline,
  invalidApr1Salt,
  unsupportedMethod,
}

/// htpasswd 生成过程中的业务错误。
class HtpasswdError implements Exception {
  const HtpasswdError(this.kind, this.message);

  final HtpasswdErrorKind kind;
  final String message;

  @override
  String toString() => message;
}

/// crypt(3) 风格盐字符集（`$apr1$` / bcrypt 都使用）。
const String kItoa64 =
    './0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';

final Random _random = Random.secure();

int _randomInt(int max) => _random.nextInt(max);

/// 生成随机盐（默认 8 字符，与 htpasswd 相同）。
String randomSalt([int len = 8]) {
  final b = StringBuffer();
  for (var i = 0; i < len; i++) {
    b.write(kItoa64[_randomInt(64)]);
  }
  return b.toString();
}

/// 计算 MD5 摘要（16 字节）。
Uint8List md5Bytes(List<int> input) =>
    Uint8List.fromList(crypto.md5.convert(input).bytes);

String _to64(int value, int count) {
  var result = '';
  var v = value & 0xffffffff;
  while (count-- > 0) {
    result += kItoa64[v & 63];
    v = v >> 6;
  }
  return result;
}

const List<int> _apr1Magic = <int>[0x24, 0x61, 0x70, 0x72, 0x31, 0x24];

/// 生成 Apache MD5 密码哈希。
///
/// [salt] 为 1~8 个 `[./0-9A-Za-z]` 字符，缺省随机生成。
String apr1Hash(String password, [String? salt]) {
  final pw = utf8.encode(password);
  final s = salt ?? randomSalt(8);
  if (!RegExp(r'^[./0-9A-Za-z]{1,8}$').hasMatch(s)) {
    throw const HtpasswdError(
      HtpasswdErrorKind.invalidApr1Salt,
      'APR1 盐只能包含 1-8 个 [./0-9A-Za-z] 字符',
    );
  }
  final saltBytes = utf8.encode(s);

  // 交替摘要: MD5(密码 + 盐 + 密码)
  final alt = md5Bytes(<int>[...pw, ...saltBytes, ...pw]);

  // 第一段流: 密码 + "$apr1$" + 盐 + 交替摘要（循环，截取到密码长度）
  final stream = <int>[];
  stream.addAll(pw);
  stream.addAll(_apr1Magic);
  stream.addAll(saltBytes);
  var pl = pw.length;
  while (pl > 0) {
    final n = pl > 16 ? 16 : pl;
    for (var i = 0; i < n; i++) {
      stream.add(alt[i]);
    }
    pl -= 16;
  }
  // 按密码字节长度的二进制位：奇位补 0x00，偶位补密码首字节
  for (var i = pw.length; i > 0; i = i >> 1) {
    stream.add(i.isOdd ? 0 : pw[0]);
  }
  var finalDigest = md5Bytes(stream);

  // 1000 轮迭代
  for (var i = 0; i < 1000; i++) {
    final parts = <int>[];
    if (i.isEven) {
      parts.addAll(finalDigest);
    } else {
      parts.addAll(pw);
    }
    if (i % 3 != 0) parts.addAll(saltBytes);
    if (i % 7 != 0) parts.addAll(pw);
    if (i.isEven) {
      parts.addAll(pw);
    } else {
      parts.addAll(finalDigest);
    }
    finalDigest = md5Bytes(parts);
  }

  // 按固定顺序（0,6,12 / 1,7,13 / ...）输出 22 字符
  final enc =
      _to64(
        (finalDigest[0] << 16) | (finalDigest[6] << 8) | finalDigest[12],
        4,
      ) +
      _to64(
        (finalDigest[1] << 16) | (finalDigest[7] << 8) | finalDigest[13],
        4,
      ) +
      _to64(
        (finalDigest[2] << 16) | (finalDigest[8] << 8) | finalDigest[14],
        4,
      ) +
      _to64(
        (finalDigest[3] << 16) | (finalDigest[9] << 8) | finalDigest[15],
        4,
      ) +
      _to64(
        (finalDigest[4] << 16) | (finalDigest[10] << 8) | finalDigest[5],
        4,
      ) +
      _to64(finalDigest[11], 2);

  return '\$apr1\$$s\$$enc';
}

/// SHA1 摘要的 Base64（用于 `{SHA}` 前缀格式）。
String sha1Base64(String password) {
  final digest = crypto.sha1.convert(utf8.encode(password));
  return base64.encode(digest.bytes);
}

/// bcrypt 哈希（统一输出 `$2y$` 前缀，同 `htpasswd -B`）。
String bcryptHash(String password, [int rounds = kDefaultBcryptRounds]) {
  final r = rounds.round().clamp(kBcryptRoundsMin, kBcryptRoundsMax).toInt();
  final hash = genBcrypt(password, cost: r);
  return hash.replaceFirst(RegExp(r'^\$2[aby]\$'), r'$2y$');
}

/// 行生成选项。
class HtpasswdOptions {
  const HtpasswdOptions({required this.method, this.rounds, this.salt});

  final HtpasswdMethod method;

  /// 仅 bcrypt 生效：成本（默认 10）。
  final int? rounds;

  /// 仅 apr1 生效：盐（默认随机）。
  final String? salt;
}

void _validatePart(
  String value, {
  required HtpasswdErrorKind emptyKind,
  required HtpasswdErrorKind colonKind,
  required HtpasswdErrorKind newlineKind,
}) {
  final name = emptyKind == HtpasswdErrorKind.emptyUsername ? '用户名' : '密码';
  if (value.isEmpty) {
    throw HtpasswdError(emptyKind, '$name不能为空');
  }
  if (value.contains(':')) {
    throw HtpasswdError(colonKind, '$name不能包含冒号 (:), htpasswd 文件以 ":" 分隔且按行存储');
  }
  if (value.contains('\n') || value.contains('\r')) {
    throw HtpasswdError(newlineKind, '$name不能包含换行符, htpasswd 文件以 ":" 分隔且按行存储');
  }
}

/// 生成一行 htpasswd 记录：`用户名:密码哈希`。
String buildHtpasswdLine(
  String username,
  String password,
  HtpasswdOptions opts,
) {
  _validatePart(
    username,
    emptyKind: HtpasswdErrorKind.emptyUsername,
    colonKind: HtpasswdErrorKind.usernameColon,
    newlineKind: HtpasswdErrorKind.usernameNewline,
  );
  _validatePart(
    password,
    emptyKind: HtpasswdErrorKind.emptyPassword,
    colonKind: HtpasswdErrorKind.passwordColon,
    newlineKind: HtpasswdErrorKind.passwordNewline,
  );
  String hash;
  switch (opts.method) {
    case HtpasswdMethod.bcrypt:
      hash = bcryptHash(password, opts.rounds ?? kDefaultBcryptRounds);
    case HtpasswdMethod.apr1:
      hash = apr1Hash(password, opts.salt);
    case HtpasswdMethod.sha1:
      hash = '{SHA}${sha1Base64(password)}';
    case HtpasswdMethod.plain:
      hash = password;
  }
  return '$username:$hash';
}

/// 组装 `.htpasswd` 文件内容（自动补结尾换行）。
String buildHtpasswdFile(List<String> lines) {
  if (lines.isEmpty) return '';
  return '${lines.join('\n')}\n';
}
