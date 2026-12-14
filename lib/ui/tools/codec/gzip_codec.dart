import 'dart:convert';
import 'dart:io';

import 'codec_bytes.dart';

/// 压缩结果的展示格式。
enum GzipFormat {
  base64('Base64'),
  hex('Hex');

  const GzipFormat(this.label);

  final String label;
}

/// gzip 文件头魔数：`1F 8B`。
bool isGzipBytes(List<int> bytes) =>
    bytes.length >= 2 && bytes[0] == 0x1f && bytes[1] == 0x8b;

/// 文本（UTF-8）→ gzip 字节 → 指定格式的串。
String gzipCompressText(String text, GzipFormat format) {
  final compressed = gzip.encode(utf8.encode(text));
  return _format(compressed, format);
}

/// 把用户输入的展示串还原成 gzip 字节 → 文本。
///
/// 先按 [format] 解析，失败或不是 gzip 数据时自动回退另一种格式。
String gzipDecompressText(String text, GzipFormat format) {
  final orders = format == GzipFormat.hex
      ? const [GzipFormat.hex, GzipFormat.base64]
      : const [GzipFormat.base64, GzipFormat.hex];
  FormatException? lastError;
  for (final candidate in orders) {
    List<int> bytes;
    try {
      bytes = candidate == GzipFormat.hex
          ? hexToBytes(text)
          : base64ToBytes(text);
    } on FormatException catch (error) {
      lastError = error;
      continue;
    }
    if (!isGzipBytes(bytes)) {
      lastError = const FormatException('内容不是有效的 Gzip 数据（缺少 1F 8B 文件头）');
      continue;
    }
    try {
      return utf8.decode(gzip.decode(bytes), allowMalformed: true);
    } on Object catch (error) {
      throw FormatException('Gzip 解压失败：$error');
    }
  }
  throw lastError ?? const FormatException('内容不是有效的 Gzip 数据');
}

String _format(List<int> bytes, GzipFormat format) =>
    format == GzipFormat.hex ? bytesToHex(bytes) : bytesToBase64(bytes);
