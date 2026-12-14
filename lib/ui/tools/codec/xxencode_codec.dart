import 'dart:convert';
import 'dart:typed_data';

/// XXencode 的字母表与每行字节数。
///
/// 每行行首字符 = 字母表[本行字节数]，随后每 3 字节编成 4 个 6bit 字符。
const String kXxAlphabet =
    r'+-0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
const int kXxLineBytes = 45;

/// 字节串 → XXencode 文本（多行用 `\n` 连接，末尾不带换行）。
String xxEncodeBytes(List<int> bytes) {
  if (bytes.isEmpty) return '';
  final lines = <String>[];
  for (var i = 0; i < bytes.length; i += kXxLineBytes) {
    final n = i + kXxLineBytes <= bytes.length
        ? kXxLineBytes
        : bytes.length - i;
    final buffer = StringBuffer(kXxAlphabet[n]);
    for (var j = i; j < i + n; j += 3) {
      final b0 = j < bytes.length ? bytes[j] : 0;
      final b1 = j + 1 < bytes.length ? bytes[j + 1] : 0;
      final b2 = j + 2 < bytes.length ? bytes[j + 2] : 0;
      buffer.write(kXxAlphabet[b0 >> 2]);
      buffer.write(kXxAlphabet[((b0 << 4) | (b1 >> 4)) & 63]);
      buffer.write(kXxAlphabet[((b1 << 2) | (b2 >> 6)) & 63]);
      buffer.write(kXxAlphabet[b2 & 63]);
    }
    lines.add(buffer.toString());
  }
  return lines.join('\n');
}

/// XXencode 文本 → 字节串。
///
/// 兼容经典文件里的 `begin` / `end` / `` ` `` 头尾行；以 4k+1 长度的行按
/// 「行首长度前缀」解析，4k 长度的行按纯数据处理。
Uint8List xxDecodeBytes(String text) {
  final out = <int>[];
  for (final rawLine in text.split(RegExp(r'\r?\n'))) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    if (!kXxAlphabet.contains(line[0])) continue;
    if (line.startsWith('begin ') ||
        line.startsWith('end') ||
        line.startsWith('`')) {
      continue;
    }
    var expected = -1;
    late final String data;
    if (line.length % 4 == 1) {
      expected = kXxAlphabet.indexOf(line[0]);
      data = line.substring(1);
    } else if (line.length % 4 == 0) {
      data = line;
    } else {
      throw FormatException('XXencode 行长度不合法（长度 ${line.length}）');
    }

    final values = <int>[];
    for (final char in data.split('')) {
      final value = kXxAlphabet.indexOf(char);
      if (value == -1) {
        throw FormatException('XXencode 数据含有非法字符 "$char"');
      }
      values.add(value);
    }

    var produced = 0;
    for (
      var i = 0;
      i + 3 < values.length && (expected < 0 || produced < expected);
      i += 4
    ) {
      final v0 = values[i];
      final v1 = values[i + 1];
      final v2 = values[i + 2];
      final v3 = values[i + 3];
      final b1 = ((v0 << 2) | (v1 >> 4)) & 0xff;
      final b2 = ((v1 << 4) | (v2 >> 2)) & 0xff;
      final b3 = ((v2 << 6) | v3) & 0xff;
      if (expected < 0 || produced < expected) {
        out.add(b1);
        produced++;
      }
      if (expected < 0 || produced < expected) {
        out.add(b2);
        produced++;
      }
      if (expected < 0 || produced < expected) {
        out.add(b3);
        produced++;
      }
    }
  }
  return Uint8List.fromList(out);
}

/// 文本（UTF-8）→ XXencode。
String encodeXx(String text) => xxEncodeBytes(utf8.encode(text));

/// XXencode → 文本（UTF-8，二进制内容会显示为替换符）。
String decodeXx(String text) =>
    utf8.decode(xxDecodeBytes(text), allowMalformed: true);
