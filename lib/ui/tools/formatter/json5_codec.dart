/// JSON5 解析 / 格式化 / 压缩（纯 Dart，不依赖 Flutter）。
///
/// 解析支持 JSON5 超集语法：注释、单引号字符串、无引号键、尾逗号、十六进制 /
/// 正号 / Infinity / NaN 数字、多行字符串；序列化行为对齐 npm `json5`：
/// 缩进模式输出尾逗号，键名能不加引号就不加。

/// 解析 JSON5 文本，返回 Dart 原生对象（Map / List / String / num / bool / null）。
library;

Object? j5Parse(String text) {
  final parser = _J5Parser(text);
  final value = parser.parseValue();
  parser.skipWhitespace();
  if (parser.pos < parser.length) {
    parser.fail('多余的内容');
  }
  return value;
}

/// 格式化 JSON5 文本（缩进 + 尾逗号）。
String j5Pretty(String text, {int indentSize = 2}) {
  final gap = ' ' * indentSize.clamp(1, 8).toInt();
  return j5Stringify(j5Parse(text), gap: gap);
}

/// 压缩 JSON5 为一行（无缩进、无尾逗号）。
String j5Compact(String text) => j5Stringify(j5Parse(text));

/// 把 Dart 值序列化为 JSON5 文本。[gap] 为空时输出单行紧凑格式。
String j5Stringify(Object? value, {String? gap}) {
  return _J5Writer(gap).write(value, 0);
}

// ---------------------------------------------------------------------------
// 解析
// ---------------------------------------------------------------------------

class _J5Parser {
  _J5Parser(this.src);

  final String src;
  int pos = 0;

  int get length => src.length;

  Never fail(String message) {
    final before = src.substring(0, pos);
    var line = 1;
    var col = 1;
    for (var i = 0; i < before.length; i++) {
      if (before.codeUnitAt(i) == 0x0a) {
        line += 1;
        col = 1;
      } else {
        col += 1;
      }
    }
    throw FormatException('$message (第 $line 行第 $col 列)');
  }

  void skipWhitespace() {
    while (pos < length) {
      final ch = src[pos];
      final code = ch.codeUnitAt(0);
      if (ch == ' ' ||
          ch == '\t' ||
          ch == '\n' ||
          ch == '\r' ||
          ch == '\u000B' ||
          ch == '\u000C' ||
          code == 0x00a0 ||
          code == 0x2028 ||
          code == 0x2029 ||
          code == 0xfeff) {
        pos += 1;
        continue;
      }
      if (ch == '/' && pos + 1 < length) {
        final next = src[pos + 1];
        if (next == '/') {
          pos += 2;
          while (pos < length && src[pos] != '\n' && src[pos] != '\r') {
            pos += 1;
          }
          continue;
        }
        if (next == '*') {
          final end = src.indexOf('*/', pos + 2);
          if (end < 0) fail('块注释未闭合');
          pos = end + 2;
          continue;
        }
      }
      break;
    }
  }

  Object? parseValue() {
    skipWhitespace();
    if (pos >= length) fail('缺少值');
    final ch = src[pos];
    if (ch == '{') return _parseObject();
    if (ch == '[') return _parseArray();
    if (ch == '"' || ch == "'") return _parseString();
    if (ch == '+' || ch == '-' || ch == '.' || _isDigit(ch)) {
      return _parseNumber();
    }
    if (ch == 't' || ch == 'f' || ch == 'n') {
      return _parseLiteral();
    }
    if (ch == 'I' || ch == 'N' || ch == '+') return _parseNumber();
    fail('无法识别的值');
  }

  Map<String, Object?> _parseObject() {
    pos += 1; // {
    final map = <String, Object?>{};
    skipWhitespace();
    if (pos < length && src[pos] == '}') {
      pos += 1;
      return map;
    }
    while (true) {
      skipWhitespace();
      if (pos >= length) fail('对象未闭合');
      final ch = src[pos];
      String key;
      if (ch == '"' || ch == "'") {
        key = _parseString();
      } else if (_isIdStart(ch)) {
        final start = pos;
        pos += 1;
        while (pos < length && _isIdPart(src[pos])) {
          pos += 1;
        }
        key = src.substring(start, pos);
      } else {
        fail('对象的键无效');
      }
      skipWhitespace();
      if (pos >= length || src[pos] != ':') fail('缺少冒号');
      pos += 1;
      map[key] = parseValue();
      skipWhitespace();
      if (pos >= length) fail('对象未闭合');
      if (src[pos] == ',') {
        pos += 1;
        skipWhitespace();
        if (pos < length && src[pos] == '}') {
          pos += 1;
          return map;
        }
        continue;
      }
      if (src[pos] == '}') {
        pos += 1;
        return map;
      }
      fail('对象中缺少逗号或右花括号');
    }
  }

  List<Object?> _parseArray() {
    pos += 1; // [
    final list = <Object?>[];
    skipWhitespace();
    if (pos < length && src[pos] == ']') {
      pos += 1;
      return list;
    }
    while (true) {
      list.add(parseValue());
      skipWhitespace();
      if (pos >= length) fail('数组未闭合');
      if (src[pos] == ',') {
        pos += 1;
        skipWhitespace();
        if (pos < length && src[pos] == ']') {
          pos += 1;
          return list;
        }
        continue;
      }
      if (src[pos] == ']') {
        pos += 1;
        return list;
      }
      fail('数组中缺少逗号或右方括号');
    }
  }

  String _parseString() {
    final quote = src[pos];
    pos += 1;
    final buffer = StringBuffer();
    while (pos < length) {
      final ch = src[pos];
      if (ch == quote) {
        pos += 1;
        return buffer.toString();
      }
      if (ch == '\\') {
        pos += 1;
        if (pos >= length) fail('字符串未闭合');
        final esc = src[pos];
        pos += 1;
        switch (esc) {
          case '"':
          case "'":
          case '\\':
          case '/':
            buffer.write(esc);
          case 'b':
            buffer.writeCharCode(0x08);
          case 'f':
            buffer.writeCharCode(0x0c);
          case 'n':
            buffer.write('\n');
          case 'r':
            buffer.write('\r');
          case 't':
            buffer.write('\t');
          case 'v':
            buffer.writeCharCode(0x0b);
          case '0':
            if (pos < length && _isDigit(src[pos])) {
              fail('字符串中的 \\0 后不能跟数字');
            }
            buffer.writeCharCode(0);
          case 'x':
            buffer.writeCharCode(_readHex(2));
          case 'u':
            buffer.writeCharCode(_readHex(4));
          case '\n':
          case '\u2028':
          case '\u2029':
            break; // 行继续
          case '\r':
            if (pos < length && src[pos] == '\n') pos += 1;
          default:
            buffer.write(esc);
        }
        continue;
      }
      if (ch == '\n' || ch == '\r') fail('字符串内不能直接换行');
      buffer.write(ch);
      pos += 1;
    }
    fail('字符串未闭合');
  }

  int _readHex(int digits) {
    if (pos + digits > length) fail('十六进制转义不完整');
    final hex = src.substring(pos, pos + digits);
    if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(hex)) fail('十六进制转义无效');
    pos += digits;
    return int.parse(hex, radix: 16);
  }

  Object? _parseLiteral() {
    for (final entry in const <(String, Object?)>[
      ('true', true),
      ('false', false),
      ('null', null),
    ]) {
      if (src.startsWith(entry.$1, pos)) {
        final end = pos + entry.$1.length;
        if (end < length && _isIdPart(src[end])) fail('无效的字面量');
        pos = end;
        return entry.$2;
      }
    }
    if (src.startsWith('Infinity', pos)) {
      pos += 'Infinity'.length;
      return double.infinity;
    }
    if (src.startsWith('NaN', pos)) {
      pos += 'NaN'.length;
      return double.nan;
    }
    fail('无效的字面量');
  }

  num _parseNumber() {
    final start = pos;
    var sign = 1;
    if (pos < length && (src[pos] == '+' || src[pos] == '-')) {
      if (src[pos] == '-') sign = -1;
      pos += 1;
    }
    if (src.startsWith('Infinity', pos)) {
      pos += 'Infinity'.length;
      return sign < 0 ? double.negativeInfinity : double.infinity;
    }
    if (src.startsWith('NaN', pos)) {
      pos += 'NaN'.length;
      return double.nan;
    }
    if (pos + 1 < length &&
        src[pos] == '0' &&
        (src[pos + 1] == 'x' || src[pos + 1] == 'X')) {
      pos += 2;
      final hexStart = pos;
      while (pos < length && RegExp(r'[0-9a-fA-F]').hasMatch(src[pos])) {
        pos += 1;
      }
      if (pos == hexStart) fail('十六进制数字无效');
      final value = int.parse(src.substring(hexStart, pos), radix: 16);
      return sign < 0 ? -value : value;
    }
    var hasDigits = false;
    while (pos < length && _isDigit(src[pos])) {
      hasDigits = true;
      pos += 1;
    }
    if (pos < length && src[pos] == '.') {
      pos += 1;
      while (pos < length && _isDigit(src[pos])) {
        hasDigits = true;
        pos += 1;
      }
    }
    if (!hasDigits) fail('数字无效');
    var isFloat = false;
    if (pos < length && (src[pos] == 'e' || src[pos] == 'E')) {
      final save = pos;
      pos += 1;
      if (pos < length && (src[pos] == '+' || src[pos] == '-')) pos += 1;
      final expStart = pos;
      while (pos < length && _isDigit(src[pos])) {
        pos += 1;
      }
      if (pos == expStart) {
        pos = save;
      } else {
        isFloat = true;
      }
    }
    final raw = src.substring(start, pos);
    if (!isFloat && !raw.contains('.')) {
      final intValue = int.tryParse(raw);
      if (intValue != null) return intValue;
    }
    final doubleValue = double.tryParse(raw);
    if (doubleValue == null || doubleValue.isNaN) fail('数字无效');
    return doubleValue;
  }

  static bool _isDigit(String ch) {
    final code = ch.codeUnitAt(0);
    return code >= 0x30 && code <= 0x39;
  }
}

bool _isIdStart(String ch) {
  final code = ch.codeUnitAt(0);
  if ((code >= 0x41 && code <= 0x5a) || (code >= 0x61 && code <= 0x7a)) {
    return true;
  }
  return ch == r'$' || ch == '_' || code >= 0x80;
}

bool _isIdPart(String ch) {
  final code = ch.codeUnitAt(0);
  if (code >= 0x30 && code <= 0x39) return true;
  return _isIdStart(ch);
}

// ---------------------------------------------------------------------------
// 序列化
// ---------------------------------------------------------------------------

class _J5Writer {
  _J5Writer(this.gap);

  final String? gap;

  String write(Object? value, int depth) {
    if (value == null) return 'null';
    if (value is bool) return value ? 'true' : 'false';
    if (value is num) return _formatNumber(value);
    if (value is String) return _quoteString(value);
    if (value is List) {
      if (value.isEmpty) return '[]';
      final parts = value.map((v) => write(v, depth + 1)).toList();
      if (gap == null) return '[${parts.join(",")}]';
      final indent = gap! * (depth + 1);
      final joined = parts.join(',\n$indent');
      return '[\n$indent$joined,\n${gap! * depth}]';
    }
    if (value is Map) {
      final entries = value.entries.toList();
      if (entries.isEmpty) return '{}';
      final parts = <String>[];
      for (final e in entries) {
        final key = _writeKey('${e.key}');
        final colon = gap == null ? ':' : ': ';
        parts.add('$key$colon${write(e.value, depth + 1)}');
      }
      if (gap == null) return '{${parts.join(",")}}';
      final indent = gap! * (depth + 1);
      final joined = parts.join(',\n$indent');
      return '{\n$indent$joined,\n${gap! * depth}}';
    }
    throw FormatException('JSON5 无法序列化的值: $value');
  }

  String _writeKey(String key) {
    if (key.isEmpty) return _quoteString(key);
    final first = key[0];
    if (!_isIdStart(first)) return _quoteString(key);
    for (var i = 1; i < key.length; i++) {
      if (!_isIdPart(key[i])) return _quoteString(key);
    }
    return key;
  }

  String _formatNumber(num value) {
    if (value is int) return value.toString();
    final d = value.toDouble();
    if (d.isNaN) return 'NaN';
    if (d.isInfinite) return d.isNegative ? '-Infinity' : 'Infinity';
    if (d == 0) return '0';
    if (d.abs() < 1e21 && d == d.truncateToDouble()) {
      return d.toInt().toString();
    }
    return d.toString();
  }
}

String _quoteString(String value) {
  var single = 0;
  var double = 0;
  for (var i = 0; i < value.length; i++) {
    final ch = value[i];
    if (ch == "'") single += 1;
    if (ch == '"') double += 1;
  }
  final quote = (0.1 + single) <= (0.2 + double) ? "'" : '"';
  final buffer = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    final ch = value[i];
    final code = ch.codeUnitAt(0);
    if (ch == quote) {
      buffer.write('\\$quote');
    } else if (ch == '\\') {
      buffer.write(r'\\');
    } else if (ch == '\u0000') {
      final next = i + 1 < value.length ? value[i + 1] : '';
      if (next.isNotEmpty && _J5Parser._isDigit(next)) {
        buffer.write(r'\x00');
      } else {
        buffer.write(r'\0');
      }
    } else if (ch == '\u0008') {
      buffer.write(r'\b');
    } else if (ch == '\u000C') {
      buffer.write(r'\f');
    } else if (ch == '\n') {
      buffer.write(r'\n');
    } else if (ch == '\r') {
      buffer.write(r'\r');
    } else if (ch == '\t') {
      buffer.write(r'\t');
    } else if (ch == '\u000B') {
      buffer.write(r'\v');
    } else if (code == 0x2028) {
      buffer.write(r'\u2028');
    } else if (code == 0x2029) {
      buffer.write(r'\u2029');
    } else if (code < 0x20) {
      buffer.write('\\x${code.toRadixString(16).padLeft(2, '0')}');
    } else {
      buffer.write(ch);
    }
  }
  return '$quote$buffer$quote';
}
