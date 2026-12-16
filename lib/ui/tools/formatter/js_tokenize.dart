/// JavaScript 词法分析（纯 Dart，不依赖 Flutter）。
///
/// 手写扫描器，只做格式化 / 压缩 / 混淆所需的最小词法：标识符与关键字、
/// 数字（含 0x / 0b / 0o / 下划线分隔）、字符串、模板字符串、正则
/// （按前一个 token 区分正则与除号）、注释、多字符运算符。

library;

enum JsTokenType { name, number, string, template, regex, comment, punct }

class JsToken {
  JsToken({
    required this.type,
    required this.value,
    required this.nl,
    required this.start,
    required this.end,
    this.block = false,
    this.ctrl = false,
  });

  final JsTokenType type;

  /// 原始文本（字符串保留转义，注释含注释符号）。
  final String value;

  /// 该 token 之前源码中的换行数。
  final int nl;

  /// 在源码中的起止偏移。
  final int start;
  final int end;

  /// 闭合括号标记：`}` 是否是语句块（true）或对象字面量（false），
  /// 由 [tokenizeJs] 计算，供 ASI 与正则上下文判断使用。
  bool block;

  /// 闭合括号标记：`)` 是否结束了一个控制流条件。
  bool ctrl;

  bool get isComment => type == JsTokenType.comment;

  bool get isLineComment =>
      type == JsTokenType.comment && value.startsWith('//');

  @override
  String toString() =>
      'JsToken(${type.name}, ${value.replaceAll('\n', r'\n')})';
}

const Set<String> jsKeywords = {
  'await',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'debugger',
  'default',
  'delete',
  'do',
  'else',
  'enum',
  'export',
  'extends',
  'finally',
  'for',
  'function',
  'if',
  'import',
  'in',
  'instanceof',
  'let',
  'new',
  'of',
  'return',
  'static',
  'super',
  'switch',
  'this',
  'throw',
  'try',
  'typeof',
  'var',
  'void',
  'while',
  'with',
  'yield',
  'true',
  'false',
  'null',
};

const Set<String> _regexAfterKeyword = {
  'return',
  'typeof',
  'instanceof',
  'in',
  'of',
  'new',
  'delete',
  'void',
  'case',
  'do',
  'else',
  'yield',
  'await',
  'throw',
  'default',
};

const Set<String> _controlKeywords = {
  'if',
  'while',
  'for',
  'switch',
  'catch',
  'with',
};

/// 多字符运算符，按长度从长到短匹配。
const List<String> _puncts = [
  '>>>=',
  '===',
  '!==',
  '>>>',
  '**=',
  '<<=',
  '>>=',
  '&&=',
  '||=',
  '??=',
  '...',
  '=>',
  '==',
  '!=',
  '<=',
  '>=',
  '&&',
  '||',
  '??',
  '?.',
  '++',
  '--',
  '+=',
  '-=',
  '*=',
  '/=',
  '%=',
  '&=',
  '|=',
  '^=',
  '**',
  '<<',
  '>>',
  '=',
  '>',
  '<',
  '!',
  '~',
  '+',
  '-',
  '*',
  '%',
  '&',
  '|',
  '^',
  '?',
  ':',
  '.',
  '(',
  ')',
  '[',
  ']',
  '{',
  '}',
  ';',
  ',',
  '/',
];

bool _isWs(String ch) {
  final code = ch.codeUnitAt(0);
  return code == 0x20 ||
      code == 0x09 ||
      code == 0x0a ||
      code == 0x0d ||
      code == 0x0b ||
      code == 0x0c ||
      code == 0xa0 ||
      code == 0xfeff ||
      code == 0x2028 ||
      code == 0x2029;
}

bool _isDigit(String ch) {
  final code = ch.codeUnitAt(0);
  return code >= 0x30 && code <= 0x39;
}

bool _isIdStart(String ch) {
  final code = ch.codeUnitAt(0);
  if ((code >= 0x41 && code <= 0x5a) || (code >= 0x61 && code <= 0x7a)) {
    return true;
  }
  return ch == r'$' || ch == '_' || (code >= 0x80 && !_isWs(ch));
}

bool _isIdPart(String ch) => _isDigit(ch) || _isIdStart(ch);

class _Group {
  const _Group(this.char, {required this.block, required this.ctrl});
  final String char;
  final bool block;
  final bool ctrl;
}

bool _isBlockBrace(JsToken? prev) {
  if (prev == null) return true;
  if (prev.type == JsTokenType.punct) {
    return const {'{', '}', ';', ')', '=>'}.contains(prev.value);
  }
  if (prev.type == JsTokenType.name) {
    return const {'else', 'do', 'try', 'finally'}.contains(prev.value);
  }
  return false;
}

/// 把源码切成 token 列表。注释也会保留（[JsToken.isComment]）。
List<JsToken> tokenizeJs(String source) {
  final out = <JsToken>[];
  final stack = <_Group>[];
  final len = source.length;
  var i = 0;
  var nl = 0;

  JsToken? prevSig() {
    for (var k = out.length - 1; k >= 0; k--) {
      if (out[k].type != JsTokenType.comment) return out[k];
    }
    return null;
  }

  void push(
    JsTokenType type,
    int start,
    int end, {
    bool block = false,
    bool ctrl = false,
  }) {
    out.add(
      JsToken(
        type: type,
        value: source.substring(start, end),
        nl: nl,
        start: start,
        end: end,
        block: block,
        ctrl: ctrl,
      ),
    );
    nl = 0;
  }

  bool regexAllowed(JsToken? prev) {
    if (prev == null) return true;
    if (prev.type == JsTokenType.name) {
      return _regexAfterKeyword.contains(prev.value);
    }
    if (prev.type == JsTokenType.number ||
        prev.type == JsTokenType.string ||
        prev.type == JsTokenType.template ||
        prev.type == JsTokenType.regex) {
      return false;
    }
    if (prev.type != JsTokenType.punct) return false;
    if (prev.value == ')') return prev.ctrl;
    if (prev.value == ']' || prev.value == '++' || prev.value == '--') {
      return false;
    }
    if (prev.value == '}') return prev.block;
    return true;
  }

  while (i < len) {
    final ch = source[i];
    if (ch == '\n') {
      nl += 1;
      i += 1;
      continue;
    }
    if (_isWs(ch)) {
      i += 1;
      continue;
    }
    // 注释
    if (ch == '/' && i + 1 < len && source[i + 1] == '/') {
      var end = source.indexOf('\n', i);
      if (end < 0) end = len;
      push(JsTokenType.comment, i, end);
      i = end;
      continue;
    }
    if (ch == '/' && i + 1 < len && source[i + 1] == '*') {
      final close = source.indexOf('*/', i + 2);
      final end = close < 0 ? len : close + 2;
      push(JsTokenType.comment, i, end);
      i = end;
      continue;
    }
    final prev = prevSig();
    // 字符串
    if (ch == "'" || ch == '"') {
      final end = _scanString(source, i);
      push(JsTokenType.string, i, end);
      i = end;
      continue;
    }
    // 模板字符串
    if (ch == '`') {
      final end = _scanTemplate(source, i);
      push(JsTokenType.template, i, end);
      i = end;
      continue;
    }
    // 正则 / 除号
    if (ch == '/' && (i + 1 >= len || source[i + 1] != '=')) {
      if (regexAllowed(prev)) {
        final end = _scanRegex(source, i);
        if (end > 0) {
          push(JsTokenType.regex, i, end);
          i = end;
          continue;
        }
      }
    }
    // 数字
    if (_isDigit(ch) || (ch == '.' && i + 1 < len && _isDigit(source[i + 1]))) {
      final end = _scanNumber(source, i);
      push(JsTokenType.number, i, end);
      i = end;
      continue;
    }
    // 标识符 / 关键字（支持 \uXXXX）
    if (_isIdStart(ch) || (ch == '\\' && i + 1 < len && source[i + 1] == 'u')) {
      var end = i;
      while (end < len) {
        if (_isIdPart(source[end])) {
          end += 1;
          continue;
        }
        if (source[end] == '\\' && end + 1 < len && source[end + 1] == 'u') {
          end += 6;
          continue;
        }
        break;
      }
      push(JsTokenType.name, i, end);
      i = end;
      continue;
    }
    // 运算符 / 标点
    var value = ch;
    for (final p in _puncts) {
      if (source.startsWith(p, i)) {
        value = p;
        break;
      }
    }
    final isOpen = value == '(' || value == '[' || value == '{';
    final isClose = value == ')' || value == ']' || value == '}';
    final tok = JsToken(
      type: JsTokenType.punct,
      value: value,
      nl: nl,
      start: i,
      end: i + value.length,
    );
    nl = 0;
    out.add(tok);
    if (isOpen) {
      stack.add(
        _Group(
          value,
          block: value == '{' ? _isBlockBrace(prev) : false,
          ctrl:
              prev != null &&
              prev.type == JsTokenType.name &&
              _controlKeywords.contains(prev.value),
        ),
      );
    } else if (isClose) {
      if (stack.isNotEmpty) {
        final closed = stack.removeLast();
        tok.block = closed.block;
        tok.ctrl = closed.ctrl;
      }
    }
    i += value.length;
  }
  return out;
}

int _scanString(String source, int start) {
  final quote = source[start];
  final len = source.length;
  var i = start + 1;
  while (i < len) {
    final ch = source[i];
    if (ch == '\\') {
      i += 2;
      continue;
    }
    if (ch == quote) return i + 1;
    if (ch == '\n') return i;
    i += 1;
  }
  return len;
}

int _scanNumber(String source, int pos) {
  final len = source.length;
  if (source[pos] == '0' && pos + 1 < len) {
    final radixChar = source[pos + 1].toLowerCase();
    if (radixChar == 'x' || radixChar == 'b' || radixChar == 'o') {
      pos += 2;
      while (pos < len) {
        final ch = source[pos].toLowerCase();
        final valid = radixChar == 'x'
            ? (RegExp(r'[0-9a-f]').hasMatch(ch))
            : radixChar == 'b'
            ? (ch == '0' || ch == '1')
            : (_isDigit(ch) && ch.codeUnitAt(0) <= 0x37);
        if (valid || ch == '_') {
          pos += 1;
        } else {
          break;
        }
      }
      if (pos < len && source[pos] == 'n') pos += 1;
      return pos;
    }
  }
  while (pos < len && (_isDigit(source[pos]) || source[pos] == '_')) {
    pos += 1;
  }
  if (pos < len && source[pos] == '.') {
    pos += 1;
    while (pos < len && (_isDigit(source[pos]) || source[pos] == '_')) {
      pos += 1;
    }
  }
  if (pos < len && (source[pos] == 'e' || source[pos] == 'E')) {
    var p = pos + 1;
    if (p < len && (source[p] == '+' || source[p] == '-')) p += 1;
    final digitsStart = p;
    while (p < len && (_isDigit(source[p]) || source[p] == '_')) {
      p += 1;
    }
    if (p > digitsStart) pos = p;
  }
  if (pos < len && source[pos] == 'n') pos += 1;
  return pos;
}

int _scanRegex(String source, int pos) {
  // 返回 (结束偏移, 正则文本)；失败返回 null（当作除号）。
  final len = source.length;
  var p = pos + 1;
  var inClass = false;
  while (p < len) {
    final ch = source[p];
    if (ch == '\n' || ch == '\r') return -1;
    if (ch == '\\') {
      p += 2;
      continue;
    }
    if (inClass) {
      if (ch == ']') inClass = false;
      p += 1;
      continue;
    }
    if (ch == '[') {
      inClass = true;
      p += 1;
      continue;
    }
    if (ch == '/') {
      p += 1;
      while (p < len && _isIdPart(source[p])) {
        p += 1;
      }
      return p;
    }
    p += 1;
  }
  return -1;
}

int _scanTemplate(String source, int pos) {
  final len = source.length;
  var p = pos + 1;
  while (p < len) {
    final ch = source[p];
    if (ch == '\\') {
      p += 2;
      continue;
    }
    if (ch == '`') return p + 1;
    if (ch == r'$' && p + 1 < len && source[p + 1] == '{') {
      p = _scanTemplateExpr(source, p + 2);
      continue;
    }
    p += 1;
  }
  return len;
}

/// 扫描模板字符串 `${ ... }` 里的表达式，直到匹配的 `}` 之后。
int _scanTemplateExpr(String source, int pos) {
  final len = source.length;
  var p = pos;
  var depth = 1;
  while (p < len) {
    final ch = source[p];
    if (ch == '\\') {
      p += 2;
      continue;
    }
    if (ch == '"' || ch == "'" || ch == '`') {
      p = _skipQuoted(source, p);
      continue;
    }
    if (ch == '/' && p + 1 < len) {
      final next = source[p + 1];
      if (next == '/') {
        p += 2;
        while (p < len && source[p] != '\n' && source[p] != '\r') {
          p += 1;
        }
        continue;
      }
      if (next == '*') {
        final close = source.indexOf('*/', p + 2);
        p = close < 0 ? len : close + 2;
        continue;
      }
    }
    if (ch == '{') depth += 1;
    if (ch == '}') {
      depth -= 1;
      if (depth == 0) return p + 1;
    }
    p += 1;
  }
  return len;
}

int _skipQuoted(String source, int pos) {
  final len = source.length;
  final quote = source[pos];
  var p = pos + 1;
  while (p < len) {
    final ch = source[p];
    if (ch == '\\') {
      p += 2;
      continue;
    }
    if (ch == quote) return p + 1;
    if (quote != '`' && ch == '\n') return p;
    p += 1;
  }
  return len;
}

/// 结束一个表达式的 token（ASI 判断用）。
bool jsExprEnd(JsToken? t) {
  if (t == null) return false;
  if (t.type == JsTokenType.number ||
      t.type == JsTokenType.string ||
      t.type == JsTokenType.template ||
      t.type == JsTokenType.regex) {
    return true;
  }
  if (t.type == JsTokenType.name) {
    return !_operatorLikeKeywords.contains(t.value);
  }
  return t.value == ')' ||
      t.value == ']' ||
      t.value == '}' ||
      t.value == '++' ||
      t.value == '--';
}

const Set<String> _operatorLikeKeywords = {
  'typeof',
  'instanceof',
  'in',
  'of',
  'new',
  'delete',
  'void',
  'await',
  'yield',
  'case',
  'do',
  'else',
  'return',
  'throw',
  'break',
  'continue',
  'function',
  'class',
  'var',
  'let',
  'const',
  'if',
  'for',
  'while',
  'switch',
  'try',
  'catch',
  'finally',
  'with',
  'import',
  'export',
  'default',
  'extends',
  'static',
  'as',
  'from',
  'debugger',
};

/// 该换行是否具有 ASI（自动分号）语义 —— 有则必须保留。
bool asiHazard(JsToken? prev, JsToken cur) {
  if (prev == null || cur.nl == 0) return false;
  if (prev.type == JsTokenType.name &&
      const {
        'return',
        'throw',
        'break',
        'continue',
        'yield',
      }.contains(prev.value)) {
    return true;
  }
  if (cur.value == '++' || cur.value == '--') return jsExprEnd(prev);
  if (prev.value == '}') return !prev.block;
  if ((cur.type == JsTokenType.regex ||
          cur.value == '/' ||
          cur.value == '/=') &&
      jsExprEnd(prev)) {
    return true;
  }
  if (jsExprEnd(prev) &&
      (cur.type == JsTokenType.name ||
          cur.type == JsTokenType.number ||
          cur.type == JsTokenType.string ||
          cur.type == JsTokenType.template ||
          cur.type == JsTokenType.regex ||
          cur.value == '!' ||
          cur.value == '~' ||
          cur.value == '{')) {
    return true;
  }
  return false;
}

/// 从 [from] 开始按 [step] 方向找下一个有效 token（跳过注释）。
JsToken? significantAt(List<JsToken> toks, int from, int step) {
  for (var i = from; i >= 0 && i < toks.length; i += step) {
    if (toks[i].type != JsTokenType.comment) return toks[i];
  }
  return null;
}

/// 过滤掉注释。
List<JsToken> significant(List<JsToken> toks) =>
    toks.where((t) => t.type != JsTokenType.comment).toList();

/// 解析后的字符串字面量：解码后的实际值与结束偏移（不含引号之后的位置）。
class JsStringParse {
  const JsStringParse(this.value, this.end);

  final String value;
  final int end;
}

/// 解析从 [start] 开始的 JS 字符串字面量（`'...'` / `"..."`），支持常见转义
/// `\xNN`、`\uNNNN`、`\u{...}` 与行继续。解析失败返回 null。
JsStringParse? parseJsStringLiteral(String text, [int start = 0]) {
  if (start >= text.length) return null;
  final quote = text[start];
  if (quote != '"' && quote != "'") return null;
  final buffer = StringBuffer();
  var i = start + 1;
  while (i < text.length) {
    final ch = text[i];
    if (ch == quote) return JsStringParse(buffer.toString(), i + 1);
    if (ch != '\\') {
      if (ch == '\n' || ch == '\r') return null;
      buffer.write(ch);
      i += 1;
      continue;
    }
    i += 1;
    if (i >= text.length) return null;
    final esc = text[i];
    i += 1;
    switch (esc) {
      case 'n':
        buffer.write('\n');
      case 'r':
        buffer.write('\r');
      case 't':
        buffer.write('\t');
      case 'b':
        buffer.writeCharCode(0x08);
      case 'f':
        buffer.writeCharCode(0x0c);
      case 'v':
        buffer.writeCharCode(0x0b);
      case '0':
        buffer.writeCharCode(0x00);
      case 'x':
        if (i + 2 > text.length) return null;
        final hex = text.substring(i, i + 2);
        final code = int.tryParse(hex, radix: 16);
        if (code == null) return null;
        buffer.writeCharCode(code);
        i += 2;
      case 'u':
        if (i < text.length && text[i] == '{') {
          final close = text.indexOf('}', i + 1);
          if (close < 0) return null;
          final code = int.tryParse(text.substring(i + 1, close), radix: 16);
          if (code == null || code > 0x10ffff) return null;
          buffer.writeCharCode(code);
          i = close + 1;
        } else {
          if (i + 4 > text.length) return null;
          final code = int.tryParse(text.substring(i, i + 4), radix: 16);
          if (code == null) return null;
          buffer.writeCharCode(code);
          i += 4;
        }
      case '\r':
        if (i < text.length && text[i] == '\n') i += 1;
      case '\n':
        break; // 行继续
      default:
        buffer.write(esc);
    }
  }
  return null;
}
