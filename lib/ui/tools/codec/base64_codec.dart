import 'dart:convert';

/// Base64 编码方式。
enum Base64Style {
  /// RFC 4648 标准字母表，带 `=` 补位。
  standard,

  /// URL 安全变体：`+` / `/` 换成 `-` / `_`，去掉补位。
  urlSafe,
}

/// 文本（UTF-8）→ Base64。
String encodeBase64(String text, {Base64Style style = Base64Style.standard}) {
  final encoded = base64Encode(utf8.encode(text));
  if (style == Base64Style.standard) return encoded;
  return encoded.replaceAll('+', '-').replaceAll('/', '_').replaceAll('=', '');
}

/// Base64 → 文本（UTF-8）。
///
/// 兼容 URL 安全的 `-` `_` 与缺失的补位；内容不合法或不是 UTF-8 时抛
/// [FormatException]。
String decodeBase64(String text) {
  final cleaned = text.trim().replaceAll(RegExp(r'\s+'), '');
  final normalized = cleaned.replaceAll('-', '+').replaceAll('_', '/');
  final rest = normalized.length % 4;
  if (rest == 1) throw const FormatException('长度不合法，不是有效的 Base64');
  final padded = rest == 0
      ? normalized
      : normalized.padRight(normalized.length + (4 - rest), '=');
  return utf8.decode(base64Decode(padded));
}
