export 'js_tokenize.dart';

import 'js_tokenize.dart';

/// JavaScript 美化 / 压缩（基于自研词法扫描器，见 `js_tokenize.dart`）。

/// 后面需要跟空格的保留字（值关键字 this / true / false / null / super 除外）。
final Set<String> _spaceAfterKeyword = jsKeywords
    .where((k) => !const {'this', 'true', 'false', 'null', 'super'}.contains(k))
    .toSet();

const Set<String> _binaryOps = {
  '=',
  '==',
  '===',
  '!=',
  '!==',
  '+',
  '-',
  '*',
  '/',
  '%',
  '**',
  '<',
  '>',
  '<=',
  '>=',
  '&&',
  '||',
  '??',
  '&',
  '|',
  '^',
  '<<',
  '>>',
  '>>>',
  '+=',
  '-=',
  '*=',
  '/=',
  '%=',
  '**=',
  '&=',
  '|=',
  '^=',
  '<<=',
  '>>=',
  '>>>=',
  '&&=',
  '||=',
  '??=',
  '=>',
  'in',
  'instanceof',
};

/// 逗号 / 关键字后不需要再加空格的情形。
const Set<String> _noPadBefore = {';', ',', ')', ']', '}', '.', ':'};
const Set<String> _tightAfterOpen = {'(', '[', '{'};
const Set<String> _caseLabelTail = {'else', 'catch', 'finally', 'while'};

String _trimTrailingSpaces(String text) =>
    text.replaceAll(RegExp(r'[ \t]+$'), '');

/// 美化 JS。[indent] 默认两个空格，`\t` 表示制表符；[blankLines] 保留原文空行。
String beautifyJs(String code, {String indent = '  ', bool blankLines = true}) {
  final unit = indent;
  final keepBlank = blankLines;
  final toks = tokenizeJs(code);

  var out = '';
  var level = 0;
  final stack = <String>[];

  bool atLineStart() => out.isEmpty || out.endsWith('\n');
  void pad() {
    if (!atLineStart() && !out.endsWith(' ')) out += ' ';
  }

  void write(String text) {
    if (atLineStart()) out += unit * level;
    out += text;
  }

  void newline() {
    out = _trimTrailingSpaces(out);
    if (!out.endsWith('\n')) out += '\n';
  }

  void blankLine() {
    if (out.isEmpty) return;
    newline();
    if (!out.endsWith('\n\n')) out += '\n';
  }

  JsToken? prevSig;
  var afterCloseBrace = false;
  var caseIndent = 0; // 当前 case 体额外缩进
  var caseDepth = -1; // 该 case 体所属块的栈深度

  for (var i = 0; i < toks.length; i += 1) {
    final t = toks[i];

    // ---- 注释 ----
    if (t.type == JsTokenType.comment) {
      final lineComment = t.value.startsWith('//');
      final multi = t.value.contains('\n');
      if (t.nl > 0 || multi) {
        newline();
      } else {
        pad();
      }
      write(t.value.trim());
      if (lineComment || multi) {
        newline();
      } else {
        pad();
      }
      afterCloseBrace = false;
      continue;
    }

    final nextSig = significantAt(toks, i + 1, 1);
    final nextRaw = i + 1 < toks.length ? toks[i + 1] : null;
    final prevPrev = significantAt(toks, i - 2, -1);
    final top = stack.isEmpty ? null : stack.last;

    if (keepBlank && t.nl >= 2 && atLineStart()) blankLine();

    // ---- 上一个 token 是 '}' 时的收尾 ----
    if (afterCloseBrace) {
      afterCloseBrace = false;
      if (t.type == JsTokenType.name && _caseLabelTail.contains(t.value)) {
        pad();
      } else if (!(t.type == JsTokenType.punct &&
          _noPadBefore.contains(t.value))) {
        newline();
      }
    }

    // ---- ASI 保护：该换行有语义，必须保留 ----
    if (asiHazard(prevSig, t)) newline();

    // ---- 回到同一个 switch 的下一个 case：收回 case 体缩进 ----
    if (caseIndent > 0 &&
        stack.length == caseDepth &&
        t.type == JsTokenType.name &&
        (t.value == 'case' || t.value == 'default')) {
      level -= 1;
      caseIndent = 0;
    }

    // ---- 标点 ----
    if (t.type == JsTokenType.punct) {
      final v = t.value;
      switch (v) {
        case '{':
          if (!(prevSig != null &&
              prevSig.type == JsTokenType.punct &&
              _tightAfterOpen.contains(prevSig.value))) {
            pad();
          }
          write('{');
          stack.add('{');
          level += 1;
          if (!(nextSig != null && nextSig.value == '}')) newline();
          break;
        case '}':
          if (caseIndent > 0 && stack.length == caseDepth) {
            level -= 1;
            caseIndent = 0;
          }
          level = level > 0 ? level - 1 : 0;
          if (!(prevSig != null &&
              prevSig.type == JsTokenType.punct &&
              prevSig.value == '{')) {
            newline();
          }
          write('}');
          if (stack.isNotEmpty) stack.removeLast();
          afterCloseBrace = true;
          break;
        case ';':
          write(';');
          if (top == '(' || top == '[') {
            pad();
          } else if (nextRaw != null &&
              nextRaw.type == JsTokenType.comment &&
              nextRaw.nl == 0) {
            pad();
          } else if (!(nextSig != null &&
              (nextSig.value == '}' || nextSig.value == ';'))) {
            newline();
          }
          break;
        case ',':
          write(',');
          if (top == '{') {
            newline();
          } else if (!(nextSig != null &&
              nextSig.type == JsTokenType.punct &&
              (nextSig.value == ')' ||
                  nextSig.value == ']' ||
                  nextSig.value == '}'))) {
            pad();
          }
          break;
        case '(':
        case '[':
          if (prevSig != null &&
              prevSig.type == JsTokenType.name &&
              _spaceAfterKeyword.contains(prevSig.value)) {
            pad();
          }
          write(v);
          stack.add(v);
          break;
        case ')':
        case ']':
          write(v);
          if (stack.isNotEmpty) stack.removeLast();
          if (v == ')' &&
              t.ctrl &&
              nextSig != null &&
              !(nextSig.type == JsTokenType.punct &&
                  _noPadBefore.contains(nextSig.value))) {
            pad();
          }
          break;
        case '.':
        case '?.':
          if (prevSig != null &&
              prevSig.type == JsTokenType.number &&
              !RegExp(r'[.eExXbBoOn]').hasMatch(prevSig.value)) {
            pad();
          }
          write(v);
          break;
        case '++':
        case '--':
          write(v);
          break;
        case ':':
          {
            final isKey =
                (prevSig != null && prevSig.value == ']') ||
                ((prevSig != null &&
                        (prevSig.type == JsTokenType.name ||
                            prevSig.type == JsTokenType.number ||
                            prevSig.type == JsTokenType.string)) &&
                    (prevPrev == null ||
                        prevPrev.value == '{' ||
                        prevPrev.value == ',' ||
                        prevPrev.value == ';' ||
                        prevPrev.value == 'case'));
            if (!isKey) pad();
            write(':');
            if (prevPrev != null && prevPrev.value == 'case') {
              newline();
              if (caseIndent == 0) {
                caseIndent = 1;
                caseDepth = stack.length;
                level += 1;
              }
            } else if (prevSig != null && prevSig.value == 'default') {
              newline();
              if (caseIndent == 0) {
                caseIndent = 1;
                caseDepth = stack.length;
                level += 1;
              }
            } else {
              pad();
            }
          }
          break;
        case '?':
          if (nextSig != null &&
              nextSig.value == ':' &&
              prevSig != null &&
              prevSig.type == JsTokenType.name) {
            write('?');
          } else {
            pad();
            write('?');
            pad();
          }
          break;
        case '*':
          if (prevSig != null &&
              prevSig.type == JsTokenType.name &&
              (prevSig.value == 'function' || prevSig.value == 'yield')) {
            write('*');
            pad();
          } else if (prevSig != null &&
              prevSig.type == JsTokenType.punct &&
              (prevSig.value == '{' ||
                  prevSig.value == ',' ||
                  prevSig.value == ';')) {
            write('*');
          } else {
            pad();
            write('*');
            pad();
          }
          break;
        default:
          if (v == '!' || v == '~') {
            pad();
            write(v);
            break;
          }
          if (_binaryOps.contains(v)) {
            if ((v == '+' || v == '-') && !jsExprEnd(prevSig)) {
              pad();
              write(v);
              break;
            }
            pad();
            write(v);
            pad();
            break;
          }
          write(v);
          break;
      }
      prevSig = t;
      continue;
    }

    // ---- 标识符 / 字面量 ----
    if (t.type == JsTokenType.name && _binaryOps.contains(t.value)) {
      pad();
      write(t.value);
      pad();
    } else {
      // 相邻的「词」之间必须有空格：async function / x of y / A extends B
      if (prevSig != null &&
          prevSig.type == JsTokenType.name &&
          (t.type == JsTokenType.name ||
              t.type == JsTokenType.number ||
              t.type == JsTokenType.regex)) {
        pad();
      }
      write(t.value);
      if (t.type == JsTokenType.name &&
          _spaceAfterKeyword.contains(t.value) &&
          !(nextSig != null &&
              nextSig.type == JsTokenType.punct &&
              _noPadBefore.contains(nextSig.value))) {
        pad();
      }
    }
    prevSig = t;
  }

  final trimmed = _trimTrailingSpaces(out).replaceAll(RegExp(r'\n+$'), '');
  return trimmed.isEmpty ? '' : '$trimmed\n';
}

/* ------------------------------------------------------------------ *
 * 压缩
 * ------------------------------------------------------------------ */

/// 拼在末尾会变成另一个 token 的字符对。
const Set<String> _forbiddenPairs = {
  '//',
  '/*',
  '*/',
  '++',
  '--',
  '&&',
  '||',
  '??',
  '?.',
  '==',
  '!=',
  '<=',
  '>=',
  '=>',
  '**',
  '<<',
  '>>',
  '+=',
  '-=',
  '*=',
  '/=',
  '%=',
  '&=',
  '|=',
  '^=',
};

bool _isWordPart(String ch) {
  final code = ch.codeUnitAt(0);
  return (code >= 0x30 && code <= 0x39) ||
      (code >= 0x41 && code <= 0x5a) ||
      (code >= 0x61 && code <= 0x7a) ||
      ch == '_' ||
      ch == r'$' ||
      (code >= 0x80 && code <= 0xffff);
}

/// 两个 token 相邻拼接时是否需要插入空格。
bool needsSpace(String out, JsToken token) {
  if (out.isEmpty) return false;
  final last = out[out.length - 1];
  final first = token.value[0];
  if (last == '\n' || last == ' ' || last == '\t') return false;
  if (_isWordPart(last) && _isWordPart(first)) return true;
  if (last.codeUnitAt(0) >= 0x30 &&
      last.codeUnitAt(0) <= 0x39 &&
      first == '.') {
    return true;
  }
  if (_forbiddenPairs.contains('$last$first')) return true;
  return false;
}

/// 压缩 JS。[removeComments] 默认删除注释；[oneLine] 默认压成一行，
/// 为 false 时只去掉行内多余空白。
String minifyJs(
  String code, {
  bool removeComments = true,
  bool oneLine = true,
}) {
  final toks = tokenizeJs(code);

  var out = '';
  JsToken? prevSig;
  var afterLineComment = false;
  void newline() {
    out = _trimTrailingSpaces(out);
    if (!out.endsWith('\n')) out += '\n';
  }

  for (final t in toks) {
    if (t.type == JsTokenType.comment && removeComments) continue;
    if (asiHazard(prevSig, t) || afterLineComment) {
      newline();
    } else if (!oneLine && t.nl > 0) {
      newline();
    } else if (needsSpace(out, t)) {
      out += ' ';
    }
    out += t.value;
    if (t.type == JsTokenType.comment) {
      afterLineComment = t.value.startsWith('//') && !removeComments;
    } else {
      afterLineComment = false;
      prevSig = t;
    }
  }

  return _trimTrailingSpaces(out).replaceFirst(RegExp(r'^\n+'), '');
}

/// 比较源码语义是否一致用的 token 指纹（忽略空白与注释，
/// 字符串按解码后的值比较，避免转义写法差异造成误报）。
String jsSignature(String code, {bool keepComments = false}) {
  final toks = tokenizeJs(code);
  final buffer = StringBuffer();
  for (final t in toks) {
    if (t.type == JsTokenType.comment && !keepComments) continue;
    var value = t.value;
    if (t.type == JsTokenType.string) {
      final parsed = parseJsStringLiteral(value, 0);
      if (parsed != null) value = parsed.value;
    }
    buffer
      ..write(t.type.name)
      ..write(':')
      ..write(value)
      ..write('\u0001');
  }
  return buffer.toString();
}
