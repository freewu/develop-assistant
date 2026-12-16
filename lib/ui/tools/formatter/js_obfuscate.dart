import 'js_format.dart';

export 'js_tokenize.dart' show JsStringParse, parseJsStringLiteral;

/// JS 混淆加密 / 还原（纯字符串处理，还原过程不执行任何代码）。

enum JsObfuscateMode { pack, escape, unicode }

enum JsObfKind { packer, classicPacker, evalWrap, escape }

class JsObfuscateResult {
  const JsObfuscateResult({required this.data, required this.signatureOk});

  final String data;
  final bool signatureOk;
}

class JsDeobfuscateResult {
  const JsDeobfuscateResult({
    required this.data,
    required this.layers,
    required this.kinds,
    required this.changed,
  });

  final String data;
  final int layers;
  final List<JsObfKind> kinds;
  final bool changed;
}

/// 混淆 JS 源码。[mode] 决定混淆方式。
JsObfuscateResult obfuscateJs(
  String source, {
  JsObfuscateMode mode = JsObfuscateMode.pack,
}) {
  final data = switch (mode) {
    JsObfuscateMode.pack => packJs(source),
    JsObfuscateMode.escape => escapeJsStrings(source, 'escape'),
    JsObfuscateMode.unicode => escapeJsStrings(source, 'unicode'),
  };
  final restored = deobfuscateJs(data).data;
  final signatureOk = jsSignature(source) == jsSignature(restored);
  return JsObfuscateResult(data: data, signatureOk: signatureOk);
}

/// 还原混淆代码；未发现可还原特征时原样返回且 [JsDeobfuscateResult.changed] 为 false。
JsDeobfuscateResult deobfuscateJs(String source) {
  final unpacked = unpackJs(source);
  final kinds = unpacked.kinds.map((k) {
    return switch (k) {
      'classic-packer' => JsObfKind.classicPacker,
      'packer' => JsObfKind.packer,
      'eval' => JsObfKind.evalWrap,
      _ => JsObfKind.escape,
    };
  }).toList();
  return JsDeobfuscateResult(
    data: unpacked.code,
    layers: kinds.length,
    kinds: kinds,
    changed: kinds.isNotEmpty,
  );
}

// ---------------------------------------------------------------------------
// 字符串字面量工具
// ---------------------------------------------------------------------------

/// 把字符串内容转成 JS 字符串字面量（最小转义）。
String quoteJsString(String value, [String quote = "'"]) {
  final buffer = StringBuffer(quote);
  for (var i = 0; i < value.length; i++) {
    final ch = value[i];
    final code = ch.codeUnitAt(0);
    if (ch == r'\') {
      buffer.write(r'\\');
    } else if (ch == '\n') {
      buffer.write(r'\n');
    } else if (ch == '\r') {
      buffer.write(r'\r');
    } else if (ch == '\t') {
      buffer.write(r'\t');
    } else if (code < 0x20 || code == 0x2028 || code == 0x2029) {
      buffer.write('\\u${code.toRadixString(16).padLeft(4, '0')}');
    } else if (ch == quote) {
      buffer.write('\\$quote');
    } else {
      buffer.write(ch);
    }
  }
  buffer.write(quote);
  return buffer.toString();
}

/// 逐字符转义（`\xNN` / `\uNNNN`），用于混淆。
String _escapeLiteralBody(String value, bool unicodeOnly) {
  final buffer = StringBuffer();
  for (final cp in value.runes) {
    final ch = String.fromCharCode(cp);
    if (cp == 0x5c) {
      buffer.write(r'\\');
    } else if (cp == 0x27) {
      buffer.write(r"\'");
    } else if (cp == 0x22) {
      buffer.write(r'\"');
    } else if (unicodeOnly && cp == 0x0a) {
      buffer.write(r'\n');
    } else if (unicodeOnly && cp == 0x0d) {
      buffer.write(r'\r');
    } else if (unicodeOnly && cp == 0x09) {
      buffer.write(r'\t');
    } else if (unicodeOnly && cp >= 0x20 && cp <= 0x7e) {
      buffer.write(ch);
    } else if (cp <= 0xff) {
      buffer.write('\\x${cp.toRadixString(16).padLeft(2, '0')}');
    } else if (cp <= 0xffff) {
      buffer.write('\\u${cp.toRadixString(16).padLeft(4, '0')}');
    } else {
      buffer.write('\\u{${cp.toRadixString(16)}}');
    }
  }
  return buffer.toString();
}

bool _isDirective(List<JsToken> toks, int i) {
  final lit = parseJsStringLiteral(toks[i].value, 0);
  if (lit == null || lit.value != 'use strict') return false;
  final prev = significantAt(toks, i - 1, -1);
  return prev == null || prev.value == '{' || prev.value == ';';
}

/// 字符串转义加密。`mode = 'escape'` 每个字符都转成 `\xNN` / `\uNNNN`；
/// `mode = 'unicode'` 仅转义非 ASCII 字符。模板字符串与注释保持原样。
String escapeJsStrings(String code, [String mode = 'escape']) {
  final toks = tokenizeJs(code);
  final buffer = StringBuffer();
  var cursor = 0;
  for (var i = 0; i < toks.length; i++) {
    final t = toks[i];
    if (t.type != JsTokenType.string || _isDirective(toks, i)) continue;
    final quote = t.value[0];
    final lit = parseJsStringLiteral(t.value, 0);
    if (lit == null || lit.end != t.value.length) continue;
    buffer.write(code.substring(cursor, t.start));
    buffer.write(quote);
    buffer.write(_escapeLiteralBody(lit.value, mode == 'unicode'));
    buffer.write(quote);
    cursor = t.end;
  }
  buffer.write(code.substring(cursor));
  return buffer.toString();
}

/// 还原字符串中的 `\xNN` / `\uNNNN` / `\u{...}` 转义。
String decodeEscapes(String code) {
  final toks = tokenizeJs(code);
  final buffer = StringBuffer();
  var cursor = 0;
  for (final t in toks) {
    if (t.type != JsTokenType.string) continue;
    final quote = t.value[0];
    final lit = parseJsStringLiteral(t.value, 0);
    if (lit == null || lit.end != t.value.length) continue;
    final rebuilt = quoteJsString(lit.value, quote);
    if (rebuilt == t.value) continue;
    buffer.write(code.substring(cursor, t.start));
    buffer.write(rebuilt);
    cursor = t.end;
  }
  buffer.write(code.substring(cursor));
  return buffer.toString();
}

// ---------------------------------------------------------------------------
// 词表打包混淆（加密）
// ---------------------------------------------------------------------------

final RegExp _wordRun = RegExp(r'[A-Za-z0-9_$]+');

/// 非 ASCII / 控制字符 / 引号转义，让打包结果更「乱」。
String _escapeNonAscii(String value) {
  final buffer = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    final ch = value[i];
    final code = value.codeUnitAt(i);
    if (ch == r'\') {
      buffer.write(r'\\');
    } else if (ch == "'") {
      buffer.write(r"\'");
    } else if (code < 0x20 || code > 0x7e) {
      if (code <= 0xff) {
        buffer.write('\\x${code.toRadixString(16).padLeft(2, '0')}');
      } else {
        buffer.write('\\u${code.toRadixString(16).padLeft(4, '0')}');
      }
    } else {
      buffer.write(ch);
    }
  }
  return buffer.toString();
}

/// 词表打包混淆：把源码里所有单词（标识符 / 数字 / 字符串内的词）换成数字编号，
/// 词表以 `|` 分隔放在末尾。输出可直接运行：
/// `eval(function(m,d){...}('payload','dict'))`。
String packJs(String code) {
  final dict = <String>[];
  final index = <String, int>{};
  final payload = code.replaceAllMapped(_wordRun, (m) {
    final w = m.group(0)!;
    var at = index[w];
    if (at == null) {
      at = dict.length;
      index[w] = at;
      dict.add(w);
    }
    return '$at';
  });
  final body =
      "function(m,d){d='${_escapeNonAscii(dict.join('|'))}'.split('|');"
      "return m.replace(/\\d+/g,function(x){return d[+x]})}";
  final safePayload = _escapeNonAscii(payload);
  return "eval($body('$safePayload'))";
}

// ---------------------------------------------------------------------------
// 解密还原（纯字符串解析，不执行任何代码）
// ---------------------------------------------------------------------------

/// `unpackJs` 的还原结果。
class UnpackResult {
  const UnpackResult(this.code, this.kinds);
  final String code;
  final List<String> kinds;
}

/// 从 [openIdx] 处的 `{` / `(` / `[` 起，找到配对的闭合位置，失败返回 -1。
int matchBracket(String text, int openIdx) {
  if (openIdx < 0 || openIdx >= text.length) return -1;
  final open = text[openIdx];
  final close = open == '{'
      ? '}'
      : open == '('
      ? ')'
      : ']';
  var depth = 0;
  var i = openIdx;
  while (i < text.length) {
    final ch = text[i];
    if (ch == "'" || ch == '"') {
      final lit = parseJsStringLiteral(text, i);
      if (lit == null) return -1;
      i = lit.end;
      continue;
    }
    if (ch == '`') {
      i = _skipTemplate(text, i);
      if (i < 0) return -1;
      continue;
    }
    if (ch == '/' && i + 1 < text.length && text[i + 1] == '/') {
      final nl = text.indexOf('\n', i);
      if (nl < 0) return -1;
      i = nl;
      continue;
    }
    if (ch == '/' && i + 1 < text.length && text[i + 1] == '*') {
      final end = text.indexOf('*/', i);
      if (end < 0) return -1;
      i = end + 2;
      continue;
    }
    if (ch == open) {
      depth += 1;
    } else if (ch == close) {
      depth -= 1;
      if (depth == 0) return i;
    }
    i += 1;
  }
  return -1;
}

int _skipTemplate(String text, int start) {
  var i = start + 1;
  while (i < text.length) {
    final ch = text[i];
    if (ch == '\\') {
      i += 2;
      continue;
    }
    if (ch == '`') return i + 1;
    if (ch == r'$' && i + 1 < text.length && text[i + 1] == '{') {
      final close = matchBracket(text, i + 1);
      if (close < 0) return -1;
      i = close + 1;
      continue;
    }
    i += 1;
  }
  return -1;
}

/// 取得 [openIdx] 处 `(` 起、括号配平的实参原文列表。
List<String>? extractCallArgs(String text, int openIdx) {
  if (openIdx >= text.length || text[openIdx] != '(') return null;
  final args = <String>[];
  var start = openIdx + 1;
  var i = openIdx + 1;
  while (i < text.length) {
    final ch = text[i];
    if (ch == "'" || ch == '"') {
      final lit = parseJsStringLiteral(text, i);
      if (lit == null) return null;
      i = lit.end;
      continue;
    }
    if (ch == '`') {
      i = _skipTemplate(text, i);
      if (i < 0) return null;
      continue;
    }
    if (ch == '(' || ch == '[' || ch == '{') {
      final close = matchBracket(text, i);
      if (close < 0) return null;
      i = close + 1;
      continue;
    }
    if (ch == ')') {
      args.add(text.substring(start, i).trim());
      return args;
    }
    if (ch == ',') {
      args.add(text.substring(start, i).trim());
      start = i + 1;
    }
    i += 1;
  }
  return null;
}

List<String>? _callArgsOf(String text, int bodyStart) {
  final open = text.indexOf('{', bodyStart);
  if (open < 0) return null;
  final close = matchBracket(text, open);
  if (close < 0) return null;
  var i = close + 1;
  while (i < text.length && _isWs(text[i])) {
    i += 1;
  }
  if (i >= text.length || text[i] != '(') return null;
  return extractCallArgs(text, i);
}

String? _argString(String arg) {
  final lit = parseJsStringLiteral(arg, 0);
  if (lit == null || lit.end != arg.length) return null;
  return lit.value;
}

final RegExp _splitArg = RegExp(
  r"""^(['"])((?:\\.|[\s\S])*?)\1\s*\.\s*split\s*\(\s*(['"])([\s\S]*?)\3\s*\)$""",
);

List<String>? _argWords(String arg) {
  final t = arg.trim();
  final m = _splitArg.firstMatch(t);
  if (m != null) {
    final lit = parseJsStringLiteral(t, 0);
    if (lit == null) return null;
    final sep = m.group(4)!;
    return sep.isEmpty ? [lit.value] : lit.value.split(sep);
  }
  final lit = parseJsStringLiteral(t, 0);
  if (lit == null || lit.end != t.length) return null;
  return [lit.value];
}

String _percentDecode(String value) {
  try {
    return Uri.decodeComponent(value);
  } catch (_) {
    return value.replaceAllMapped(
      RegExp(r'%([0-9a-fA-F]{2})'),
      (m) => String.fromCharCode(int.parse(m.group(1)!, radix: 16)),
    );
  }
}

final RegExp _oursFn = RegExp(r'function\s*\(\s*m\s*,\s*d\s*\)');
final RegExp _oursMark = RegExp(r'm\s*\.\s*replace\s*\(\s*\/\\d\+\/g');
final RegExp _oursDict = RegExp(
  r"""d\s*=\s*(['"])((?:\\.|[\s\S])*?)\1\s*\.\s*split\s*\(\s*(['"])([\s\S]*?)\3\s*\)""",
);

String? _unpackOurs(String text) {
  if (!_oursMark.hasMatch(text)) return null;
  final fn = _oursFn.firstMatch(text);
  if (fn == null) return null;
  final dm = _oursDict.firstMatch(text);
  if (dm == null) return null;
  final dictStart = dm.start + dm.group(0)!.indexOf(dm.group(1)!);
  final dictLit = parseJsStringLiteral(text, dictStart);
  if (dictLit == null) return null;
  final sep = dm.group(4)!;
  final words = sep.isEmpty ? [dictLit.value] : dictLit.value.split(sep);
  final args = _callArgsOf(text, fn.end);
  if (args == null || args.isEmpty) return null;
  final payload = _argString(args[0]);
  if (payload == null) return null;
  return payload.replaceAllMapped(RegExp(r'\d+'), (m) {
    final index = int.tryParse(m.group(0)!);
    if (index == null || index < 0 || index >= words.length) return '';
    return words[index];
  });
}

final RegExp _classicSig = RegExp(
  r'function\s*\(\s*p\s*,\s*a\s*,\s*c\s*,\s*k\s*,\s*e\s*,\s*d\s*\)',
);

String? _unpackClassic(String text) {
  final sig = _classicSig.firstMatch(text);
  if (sig == null) return null;
  final args = _callArgsOf(text, sig.end);
  if (args == null || args.length < 4) return null;
  final payload = _argString(args[0]);
  final base = num.tryParse(args[1].trim())?.toInt();
  final count = num.tryParse(args[2].trim())?.toInt();
  final words = _argWords(args[3]);
  if (payload == null ||
      base == null ||
      base < 2 ||
      count == null ||
      words == null) {
    return null;
  }
  final withUnescape = text.substring(0, sig.start).contains('unescape');
  final mapping = <String, String>{};
  for (var i = 0; i < count; i++) {
    final key = _packerEncode(i, base);
    final raw = i < words.length ? words[i] : key;
    mapping[key] = withUnescape ? _percentDecode(raw) : raw;
  }
  return payload.replaceAllMapped(
    RegExp(r'\w+'),
    (m) => mapping[m.group(0)!] ?? m.group(0)!,
  );
}

String _packerEncode(int n, int base) {
  if (n < base) return _packerDigit(n);
  return '${_packerEncode(n ~/ base, base)}${_packerDigit(n % base)}';
}

String _packerDigit(int digit) {
  if (digit > 35) return String.fromCharCode(digit + 29);
  return digit.toRadixString(36);
}

final RegExp _evalWrap = RegExp(
  r'^(?:eval|window\.eval|globalThis\.eval|Function|new\s+Function)\s*\(\s*',
);

/// 去掉 `eval("...")` / `Function("...")` 外层包裹。
String? _unwrapEval(String text) {
  final m = _evalWrap.firstMatch(text);
  if (m == null) return null;
  final start = m.end;
  if (start >= text.length) return null;
  if (text[start] == '`') {
    final close = _skipTemplate(text, start);
    if (close < 0) return null;
    final literal = text.substring(start, close);
    if (literal.contains(r'${')) return null;
    final tail = text.substring(close).trim();
    if (!RegExp(r'^\)\s*;?$').hasMatch(tail)) return null;
    final decoded = decodeEscapes(literal);
    return decoded.substring(1, decoded.length - 1);
  }
  final lit = parseJsStringLiteral(text, start);
  if (lit == null) return null;
  final tail = text.substring(lit.end).trim();
  if (!RegExp(r'^\)\s*;?$').hasMatch(tail)) return null;
  return lit.value;
}

/// 自动识别并还原混淆代码，支持：词表打包 / 经典 packer / eval 包裹 / 字符串转义。
/// 逐层还原，kinds 记录实际命中的每一层；无法识别时原样返回。
UnpackResult unpackJs(String input) {
  var text = input.trim();
  final kinds = <String>[];
  for (var round = 0; round < 8 && text.isNotEmpty; round++) {
    final before = text;
    final classic = _unpackClassic(text);
    if (classic != null) {
      text = classic;
      kinds.add('classic-packer');
      continue;
    }
    final ours = _unpackOurs(text);
    if (ours != null) {
      text = ours;
      kinds.add('packer');
      continue;
    }
    final unwrapped = _unwrapEval(text);
    if (unwrapped != null) {
      text = unwrapped;
      kinds.add('eval');
      continue;
    }
    final decoded = decodeEscapes(text);
    if (decoded != text) {
      text = decoded;
      kinds.add('escape');
      continue;
    }
    if (text == before) break;
  }
  if (kinds.isEmpty) return UnpackResult(input, kinds);
  return UnpackResult(text, kinds);
}

bool _isWs(String ch) {
  final code = ch.codeUnitAt(0);
  return code == 0x20 ||
      code == 0x09 ||
      code == 0x0a ||
      code == 0x0d ||
      code == 0x0b ||
      code == 0x0c;
}
