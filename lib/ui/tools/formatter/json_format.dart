import 'dart:convert';

/// JSON 格式化 / 压缩（纯 Dart，不依赖 Flutter）。
///
/// 解析用 `dart:convert` 的 [jsonDecode]，序列化自己实现，行为对齐
/// `JSON.stringify`：整数值的小数不带 `.0`、保持键顺序、非 ASCII 原样输出。

/// 格式化 JSON 文本。[indentSize] 为每层缩进空格数（默认 2）。
String jsonPretty(String text, {int indentSize = 2}) {
  final value = jsonDecode(text);
  return _encode(value, ' ' * indentSize.clamp(1, 8), 0);
}

/// 压缩 JSON 为一行。
String jsonCompact(String text) {
  final value = jsonDecode(text);
  return _encode(value, null, 0);
}

String _encode(Object? value, String? gap, int depth) {
  if (value == null) return 'null';
  if (value is bool) return value ? 'true' : 'false';
  if (value is num) return _formatNumber(value);
  if (value is String) return jsonEncode(value);
  if (value is List) {
    if (value.isEmpty) return '[]';
    if (gap == null) {
      return '[${value.map((v) => _encode(v, null, depth + 1)).join(',')}]';
    }
    final pad = gap * (depth + 1);
    final body = value
        .map((v) => '$pad${_encode(v, gap, depth + 1)}')
        .join(',\n');
    return '[\n$body\n${gap * depth}]';
  }
  if (value is Map) {
    if (value.isEmpty) return '{}';
    final entries = value.entries.toList();
    if (gap == null) {
      return '{${entries.map((e) => '${jsonEncode('${e.key}')}:${_encode(e.value, null, depth + 1)}').join(',')}}';
    }
    final pad = gap * (depth + 1);
    final body = entries
        .map(
          (e) =>
              '$pad${jsonEncode('${e.key}')}: ${_encode(e.value, gap, depth + 1)}',
        )
        .join(',\n');
    return '{\n$body\n${gap * depth}}';
  }
  throw FormatException('不支持的 JSON 值: $value');
}

String _formatNumber(num value) {
  if (value is int) return value.toString();
  final d = value.toDouble();
  if (d.isNaN || d.isInfinite) return 'null';
  if (d == 0) return '0';
  if (d.abs() < 1e21 && d == d.truncateToDouble()) {
    return d.toInt().toString();
  }
  return d.toString();
}
