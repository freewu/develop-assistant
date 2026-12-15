import 'dart:convert';

/// 校验类工具共享的字节工具：十六进制解析 / UTF-8 编码 / 单字节各进制格式化。

final RegExp _separator = RegExp(r'[\s,;:|_\-]+');
final RegExp _hexByte = RegExp(r'^[0-9a-f]{1,2}$', caseSensitive: false);

/// 解析十六进制文本为字节数组。
///
/// 支持空格 / 逗号 / 分号 / 冒号 / 竖线 / 下划线 / 短横线 / 换行分隔，
/// 每段可带 `0x` 前缀，单字节 1-2 位十六进制（`1 F` 表示 `0x01 0x0F`）。
List<int> parseHexBytes(String input) {
  final text = input.trim();
  if (text.isEmpty) return <int>[];
  final bytes = <int>[];
  for (final raw in text.split(_separator)) {
    final token = raw.trim().replaceFirst(
      RegExp(r'^0x', caseSensitive: false),
      '',
    );
    if (token.isEmpty) {
      throw FormatException('非法输入: "$raw"');
    }
    if (!_hexByte.hasMatch(token)) {
      throw FormatException('非法字节: "$raw" (需 1-2 位十六进制)');
    }
    bytes.add(int.parse(token, radix: 16));
  }
  return bytes;
}

/// 文本 → UTF-8 字节数组。
List<int> strToUtf8Bytes(String text) => utf8.encode(text);

/// 按输入模式解析为字节数组。
List<int> parseInput(String input, String mode) =>
    mode == 'hex' ? parseHexBytes(input) : strToUtf8Bytes(input);

String byteToHex(int b) => b.toRadixString(16).toUpperCase().padLeft(2, '0');

String byteToDec(int b) => b.toString();

String byteToOct(int b) => b.toRadixString(8).padLeft(3, '0');

String byteToBin(int b) => b.toRadixString(2).padLeft(8, '0');

/// 期望校验值解析：返回 -1 非法 / -2 空 / 否则字节值。
int parseExpectedByte(String input) {
  final token = input.trim().replaceFirst(
    RegExp(r'^0x', caseSensitive: false),
    '',
  );
  if (token.isEmpty) return -2;
  if (!_hexByte.hasMatch(token)) return -1;
  return int.parse(token, radix: 16);
}
