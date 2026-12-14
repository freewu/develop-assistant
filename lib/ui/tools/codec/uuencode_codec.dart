import 'dart:convert';
import 'dart:typed_data';

/// UUencode 每行最多编码的字节数（标准值）。
const int kUuLineBytes = 45;

/// 字节串 → UUencode 文本（多行用 `\n` 连接，末尾不带换行）。
///
/// 行首字符是 `空格 + 本行字节数`，随后每 3 字节编成 4 个字符（6bit 一组，
/// 每组 `+32`），不足 3 字节的部分补 0。
String uuEncodeBytes(List<int> bytes) {
  if (bytes.isEmpty) return '';
  final lines = <String>[];
  for (var i = 0; i < bytes.length; i += kUuLineBytes) {
    final n = i + kUuLineBytes <= bytes.length
        ? kUuLineBytes
        : bytes.length - i;
    final buffer = StringBuffer()..writeCharCode(32 + n);
    for (var j = i; j < i + n; j += 3) {
      final b0 = j < bytes.length ? bytes[j] : 0;
      final b1 = j + 1 < bytes.length ? bytes[j + 1] : 0;
      final b2 = j + 2 < bytes.length ? bytes[j + 2] : 0;
      final group = (b0 << 16) | (b1 << 8) | b2;
      buffer
        ..writeCharCode(32 + ((group >> 18) & 63))
        ..writeCharCode(32 + ((group >> 12) & 63))
        ..writeCharCode(32 + ((group >> 6) & 63))
        ..writeCharCode(32 + (group & 63));
    }
    lines.add(buffer.toString());
  }
  return lines.join('\n');
}

/// UUencode 文本 → 字节串。
///
/// 首字符不在 `32..95` 的行（如 `begin` / `end` 头尾行）会被跳过；`` ` ``
/// 当作补位的 0 处理。
Uint8List uuDecodeBytes(String text) {
  final out = <int>[];
  for (final line in text.split(RegExp(r'\r?\n'))) {
    if (line.isEmpty) continue;
    final first = line.codeUnitAt(0);
    if (first < 32 || first > 95) continue;
    if (first == 32 && line.length == 1) continue;
    final count = first - 32;
    final values = <int>[];
    for (var i = 1; i < line.length; i++) {
      final code = line.codeUnitAt(i);
      if (code < 32 || code > 96) {
        throw FormatException('UUencode 数据含有非法字符 "${line[i]}"');
      }
      values.add(code == 96 ? 0 : code - 32);
    }
    var produced = 0;
    for (var i = 0; i + 3 < values.length && produced < count; i += 4) {
      final v0 = values[i];
      final v1 = values[i + 1];
      final v2 = values[i + 2];
      final v3 = values[i + 3];
      final b1 = ((v0 << 2) | (v1 >> 4)) & 0xff;
      final b2 = ((v1 << 4) | (v2 >> 2)) & 0xff;
      final b3 = ((v2 << 6) | v3) & 0xff;
      if (produced < count) {
        out.add(b1);
        produced++;
      }
      if (produced < count) {
        out.add(b2);
        produced++;
      }
      if (produced < count) {
        out.add(b3);
        produced++;
      }
    }
  }
  return Uint8List.fromList(out);
}

/// 文本（UTF-8）→ UUencode。
String encodeUu(String text) => uuEncodeBytes(utf8.encode(text));

/// UUencode → 文本（UTF-8，二进制内容会显示为替换符）。
String decodeUu(String text) =>
    utf8.decode(uuDecodeBytes(text), allowMalformed: true);
