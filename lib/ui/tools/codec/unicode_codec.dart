/// ASCII ↔ `&#nnn;` 形式的 Unicode 实体（按 UTF-16 码元逐个转换）。
library;

/// 文本 → `&#nnn;` 实体串。
String encodeUnicodeEntity(String value) {
  if (value.trim().isEmpty) return '';
  final buffer = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    buffer.write('&#${value.codeUnitAt(i)};');
  }
  return buffer.toString();
}

/// `&#nnn;` 实体串 → 文本；输入里没有实体时返回空串（与原实现一致）。
String decodeUnicodeEntity(String value) {
  if (value.trim().isEmpty) return '';
  final matches = RegExp(r'&#(\d+);').allMatches(value);
  if (matches.isEmpty) return '';
  final buffer = StringBuffer();
  for (final match in matches) {
    buffer.writeCharCode(int.parse(match.group(1)!));
  }
  return buffer.toString();
}
