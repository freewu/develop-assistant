import 'dart:convert';

import 'codec_bytes.dart';

/// JWT 的一段（header / payload）。
class JwtPart {
  const JwtPart({required this.raw, required this.text, this.json});

  /// base64url 原文。
  final String raw;

  /// 解码后的 UTF-8 文本。
  final String text;

  /// JSON 解析结果；不是 JSON 时为 null。
  final Object? json;
}

/// 解析结果。签名只做 hex 展示，不做校验。
class JwtDecoded {
  const JwtDecoded({
    required this.header,
    required this.payload,
    required this.signatureRaw,
    required this.signatureHex,
  });

  final JwtPart header;
  final JwtPart payload;

  /// 原 base64url 签名（`none` 时为空串）。
  final String signatureRaw;

  /// 签名字节的 hex 表示。
  final String signatureHex;
}

final RegExp _base64UrlPattern = RegExp(r'^[A-Za-z0-9_-]*$');

JwtPart _decodePart(String raw, String label) {
  if (!_base64UrlPattern.hasMatch(raw)) {
    throw FormatException('$label 不是合法的 base64url（只允许 A-Z a-z 0-9 - _）');
  }
  final bytes = base64UrlToBytes(raw);
  final text = utf8.decode(bytes, allowMalformed: true);
  Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    json = null;
  }
  return JwtPart(raw: raw, text: text, json: json);
}

/// 解析完整 JWT（`header.payload.signature`）。
JwtDecoded decodeJwt(String token) {
  final parts = token.trim().split('.');
  if (parts.length < 2) {
    throw const FormatException('JWT 至少要有 header 与 payload 两段，用「.」分隔');
  }
  final header = _decodePart(parts[0], 'header');
  final payload = _decodePart(parts[1], 'payload');
  final signatureRaw = parts.length > 2 ? parts[2] : '';
  final signatureHex = signatureRaw.isEmpty
      ? ''
      : bytesToHex(base64UrlToBytes(signatureRaw));
  return JwtDecoded(
    header: header,
    payload: payload,
    signatureRaw: signatureRaw,
    signatureHex: signatureHex,
  );
}

/// 把一段内容美化输出：JSON 用两空格缩进，否则原样返回。
String prettyJwtPart(JwtPart part) {
  final json = part.json;
  if (json == null) return part.text;
  return const JsonEncoder.withIndent('  ').convert(json);
}

/// 从 payload 里取时间类声明（exp / iat / nbf，单位秒）对应的本地时间。
DateTime? jwtClaimTime(JwtPart payload, String claim) {
  final json = payload.json;
  if (json is! Map) return null;
  final value = json[claim];
  if (value is! num) return null;
  final seconds = value.toInt();
  if (seconds <= 0) return null;
  return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
}
