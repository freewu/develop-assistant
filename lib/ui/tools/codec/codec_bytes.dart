import 'dart:convert';
import 'dart:typed_data';

/// 字节串 → 小写 hex。
String bytesToHex(List<int> bytes) {
  final buffer = StringBuffer();
  for (final byte in bytes) {
    buffer.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

/// hex → 字节串；容忍空白与大小写，非法字符或奇数长度抛 [FormatException]。
Uint8List hexToBytes(String hex) {
  final clean = hex.replaceAll(RegExp(r'\s+'), '');
  if (clean.length.isOdd) {
    throw const FormatException('Hex 串长度必须是偶数');
  }
  if (!RegExp(r'^[0-9a-fA-F]*$').hasMatch(clean)) {
    throw const FormatException('Hex 串包含非法字符');
  }
  final out = Uint8List(clean.length ~/ 2);
  for (var i = 0; i < clean.length; i += 2) {
    out[i ~/ 2] = int.parse(clean.substring(i, i + 2), radix: 16);
  }
  return out;
}

/// 字节串 → Base64（带补位）。
String bytesToBase64(List<int> bytes) => base64Encode(bytes);

/// Base64 → 字节串；兼容 URL 安全的 `-` `_` 与缺失补位。
Uint8List base64ToBytes(String text) {
  final cleaned = text.replaceAll(RegExp(r'\s+'), '');
  final normalized = cleaned.replaceAll('-', '+').replaceAll('_', '/');
  final rest = normalized.length % 4;
  if (rest == 1) throw const FormatException('不是有效的 Base64 串');
  final padded = rest == 0
      ? normalized
      : normalized.padRight(normalized.length + (4 - rest), '=');
  return Uint8List.fromList(base64Decode(padded));
}

/// Base64url（无补位）编码，JWT 用。
String bytesToBase64Url(List<int> bytes) =>
    base64Url.encode(bytes).replaceAll('=', '');

/// Base64url → 字节串；允许缺失补位。
Uint8List base64UrlToBytes(String text) => base64ToBytes(text);
