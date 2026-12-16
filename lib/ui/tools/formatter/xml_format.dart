/// XML / HTML 格式化与压缩（纯 Dart，手写解析器，不依赖 DOM）。
///
/// - 保留注释、CDATA、DOCTYPE、处理指令原文；
/// - 校验标签配对（交叉嵌套、未闭合、多余结束标签等报错带行号）；
/// - HTML 模式识别 void 标签（`<br>`、`<img>`……）与 rawtext 标签
///   （`<script>`、`<style>`、`<pre>`、`<textarea>`），并区分块级 / 行内标签。

/// HTML void 标签：没有结束标签，原样输出 `<br>`。
library;

const Set<String> _htmlVoidTags = {
  'area',
  'base',
  'br',
  'col',
  'embed',
  'hr',
  'img',
  'input',
  'link',
  'meta',
  'param',
  'source',
  'track',
  'wbr',
};

/// HTML rawtext 标签：内容不解析标签，原样保留。
const Set<String> _htmlRawTextTags = {'script', 'style', 'pre', 'textarea'};

/// HTML 块级标签：子元素各占一行；不在表里的按行内标签排在同一行。
const Set<String> _htmlBlockTags = {
  'html',
  'head',
  'body',
  'div',
  'p',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
  'ul',
  'ol',
  'li',
  'table',
  'thead',
  'tbody',
  'tfoot',
  'tr',
  'td',
  'th',
  'caption',
  'colgroup',
  'col',
  'form',
  'fieldset',
  'legend',
  'section',
  'article',
  'aside',
  'header',
  'footer',
  'main',
  'nav',
  'blockquote',
  'pre',
  'address',
  'dl',
  'dt',
  'dd',
  'figure',
  'figcaption',
  'details',
  'summary',
  'dialog',
  'select',
  'optgroup',
  'option',
  'textarea',
  'script',
  'style',
  'title',
  'meta',
  'link',
  'base',
  'hr',
  'noscript',
};

/// 格式化 XML 文本。[indentSize] 为每层缩进空格数（默认 2）。
String formatXml(String source, {int indentSize = 2}) =>
    formatMarkup(source, html: false, indentSize: indentSize);

/// 压缩 XML：去掉标签之间的空白，保留文本内容与注释 / CDATA 原文。
String minifyXml(String source) => minifyMarkup(source, html: false);

/// 格式化 XML / HTML 文本。
String formatMarkup(String source, {required bool html, int indentSize = 2}) {
  final parser = _MarkupParser(source, html: html);
  final nodes = parser.parse();
  final gap = ' ' * indentSize.clamp(1, 8).toInt();
  final parts = <String>[];
  for (final node in nodes) {
    final rendered = _renderPrettyNode(node, 0, gap, html);
    if (rendered != null && rendered.isNotEmpty) parts.add(rendered);
  }
  final joined = parts.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  if (html) return joined.isEmpty ? '' : '$joined\n';
  return joined;
}

/// 压缩 XML / HTML 文本。
String minifyMarkup(String source, {required bool html}) {
  final parser = _MarkupParser(source, html: html);
  final nodes = parser.parse();
  final buffer = StringBuffer();
  _renderMinify(nodes, buffer, html: html);
  return buffer.toString();
}

// ---------------------------------------------------------------------------
// 解析
// ---------------------------------------------------------------------------

sealed class _Node {
  const _Node(this.offset);
  final int offset;
}

class _Element extends _Node {
  _Element(
    super.offset, {
    required this.tag,
    required this.open,
    required this.selfClose,
    required this.voidTag,
    required this.rawText,
    required this.children,
    this.closeRaw,
  });

  String tag;
  String open;
  final bool selfClose;
  final bool voidTag;
  final bool rawText;
  List<_Node> children;
  String? closeRaw;
}

class _Text extends _Node {
  const _Text(super.offset, this.value);
  final String value;
}

class _Raw extends _Node {
  const _Raw(super.offset, this.value);
  final String value;
}

class _ParseResult {
  const _ParseResult(this.nodes, this.closeRaw);
  final List<_Node> nodes;
  final String? closeRaw;
}

class _MarkupParser {
  _MarkupParser(this.source, {required this.html});

  final String source;
  final bool html;
  int get length => source.length;
  int pos = 0;

  List<_Node> parse() {
    final nodes = _parseNodes(parentTag: null, parentOffset: 0).nodes;
    if (!html) {
      var roots = 0;
      for (final node in nodes) {
        if (node is _Element) {
          roots += 1;
          if (roots > 1) {
            throw FormatException('第 ${_lineOf(node.offset)} 行: 根节点之后存在多余内容');
          }
        } else if (node is _Text) {
          if (node.value.trim().isNotEmpty) {
            throw FormatException('第 ${_lineOf(node.offset)} 行: 根节点之外存在多余的文本');
          }
        }
      }
    }
    return nodes;
  }

  _ParseResult _parseNodes({
    required String? parentTag,
    required int parentOffset,
  }) {
    final children = <_Node>[];
    while (pos < length) {
      if (source.startsWith('</', pos)) {
        final closeOffset = pos;
        final close = _parseCloseTag();
        if (parentTag == null) {
          throw FormatException(
            '第 ${_lineOf(closeOffset)} 行: 多余的结束标签 </${close.name}>',
          );
        }
        final matches = html
            ? close.name.toLowerCase() == parentTag.toLowerCase()
            : close.name == parentTag;
        if (!matches) {
          throw FormatException(
            '第 ${_lineOf(closeOffset)} 行: 标签交叉嵌套，期望 </$parentTag>，却遇到 </${close.name}>',
          );
        }
        return _ParseResult(children, close.raw);
      }
      if (source.startsWith('<!--', pos)) {
        final end = source.indexOf('-->', pos + 4);
        if (end < 0) {
          throw FormatException('第 ${_lineOf(pos)} 行: 注释未闭合');
        }
        final rawEnd = end + 3;
        children.add(_Raw(pos, source.substring(pos, rawEnd)));
        pos = rawEnd;
        continue;
      }
      if (source.startsWith('<![CDATA[', pos)) {
        final end = source.indexOf(']]>', pos + 9);
        if (end < 0) {
          throw FormatException('第 ${_lineOf(pos)} 行: CDATA 未闭合');
        }
        final rawEnd = end + 3;
        children.add(_Raw(pos, source.substring(pos, rawEnd)));
        pos = rawEnd;
        continue;
      }
      if (_startsWithIgnoreCase('<!DOCTYPE', pos) ||
          (source.startsWith('<!', pos) && !source.startsWith('<!--', pos))) {
        final rawEnd = _scanDeclaration(pos);
        children.add(_Raw(pos, source.substring(pos, rawEnd)));
        pos = rawEnd;
        continue;
      }
      if (source.startsWith('<?', pos)) {
        var end = source.indexOf('?>', pos + 2);
        if (end >= 0) {
          end += 2;
        } else {
          end = source.indexOf('>', pos + 2);
          if (end >= 0) end += 1;
        }
        if (end < 0) {
          throw FormatException('第 ${_lineOf(pos)} 行: 处理指令未闭合');
        }
        children.add(_Raw(pos, source.substring(pos, end)));
        pos = end;
        continue;
      }
      if (source[pos] == '<') {
        final canStartTag =
            pos + 1 < length &&
            (html
                ? _isHtmlTagStart(source[pos + 1])
                : _isXmlNameStart(source[pos + 1]));
        if (canStartTag) {
          children.add(_parseElement());
          continue;
        }
        if (html) {
          final start = pos;
          pos += 1;
          while (pos < length && source[pos] != '<') {
            pos += 1;
          }
          children.add(_Text(start, source.substring(start, pos)));
          continue;
        }
        throw FormatException('第 ${_lineOf(pos)} 行: 多余的 < 或标签格式错误');
      }
      final start = pos;
      while (pos < length && source[pos] != '<') {
        pos += 1;
      }
      children.add(_Text(start, source.substring(start, pos)));
    }
    if (parentTag != null) {
      throw FormatException(
        '第 ${_lineOf(parentOffset)} 行: 标签 <$parentTag> 未闭合',
      );
    }
    return _ParseResult(children, null);
  }

  _Element _parseElement() {
    final start = pos;
    pos += 1; // <
    final nameStart = pos;
    while (pos < length && _isNameChar(source[pos])) {
      pos += 1;
    }
    final tag = source.substring(nameStart, pos);
    if (tag.isEmpty) {
      throw FormatException('第 ${_lineOf(start)} 行: 标签格式错误');
    }
    final gt = _scanTagEnd(pos, start);
    final rawOpen = source.substring(start, gt + 1);
    final beforeGt = source.substring(start, gt).trimRight();
    final selfClose = beforeGt.endsWith('/');
    final lower = tag.toLowerCase();
    final isVoid = html && _htmlVoidTags.contains(lower);

    if (selfClose || isVoid) {
      pos = gt + 1;
      return _Element(
        start,
        tag: tag,
        open: rawOpen,
        selfClose: true,
        voidTag: isVoid,
        rawText: false,
        children: const [],
      );
    }

    if (html && _htmlRawTextTags.contains(lower)) {
      pos = gt + 1;
      final closePattern = RegExp(
        '</${RegExp.escape(lower)}\\s*>',
        caseSensitive: false,
      );
      final match = closePattern.firstMatch(source.substring(pos));
      if (match == null) {
        throw FormatException('第 ${_lineOf(start)} 行: 标签 <$tag> 未闭合');
      }
      final contentEnd = pos + match.start;
      final rawContent = source.substring(pos, contentEnd);
      final closeStart = contentEnd;
      pos = contentEnd + match.end;
      final children = <_Node>[];
      if (rawContent.isNotEmpty) {
        children.add(_Raw(closeStart, rawContent));
      }
      return _Element(
        start,
        tag: tag,
        open: rawOpen,
        selfClose: false,
        voidTag: false,
        rawText: true,
        children: children,
        closeRaw: source.substring(closeStart, pos),
      );
    }

    pos = gt + 1;
    final result = _parseNodes(parentTag: tag, parentOffset: start);
    return _Element(
      start,
      tag: tag,
      open: rawOpen,
      selfClose: false,
      voidTag: false,
      rawText: false,
      children: result.nodes,
      closeRaw: result.closeRaw,
    );
  }

  ({String name, String raw}) _parseCloseTag() {
    final start = pos;
    pos += 2; // </
    final nameStart = pos;
    while (pos < length && !_isWs(source[pos]) && source[pos] != '>') {
      pos += 1;
    }
    final name = source.substring(nameStart, pos);
    if (name.isEmpty) {
      throw FormatException('第 ${_lineOf(start)} 行: 结束标签格式错误');
    }
    while (pos < length && _isWs(source[pos])) {
      pos += 1;
    }
    if (pos >= length) {
      throw FormatException('第 ${_lineOf(start)} 行: 结束标签 </$name> 未闭合');
    }
    if (source[pos] != '>') {
      throw FormatException('第 ${_lineOf(start)} 行: 结束标签 </$name> 有多余内容');
    }
    pos += 1;
    return (name: name, raw: source.substring(start, pos));
  }

  int _scanDeclaration(int start) {
    var i = pos + 2;
    String? quote;
    var bracketDepth = 0;
    while (i < length) {
      final ch = source[i];
      if (quote != null) {
        if (ch == quote) quote = null;
        i += 1;
        continue;
      }
      if (ch == '"' || ch == "'") {
        quote = ch;
        i += 1;
        continue;
      }
      if (ch == '[') bracketDepth += 1;
      if (ch == ']' && bracketDepth > 0) bracketDepth -= 1;
      if (ch == '>' && bracketDepth == 0) return i + 1;
      i += 1;
    }
    throw FormatException('第 ${_lineOf(start)} 行: 声明未闭合');
  }

  /// 从属性区扫描到闭合的 `>`（跳过引号内的内容）；找不到则报未闭合。
  int _scanTagEnd(int from, int tagStart) {
    var i = from;
    String? quote;
    while (i < length) {
      final ch = source[i];
      if (quote != null) {
        if (ch == quote) quote = null;
        i += 1;
        continue;
      }
      if (ch == '"' || ch == "'") {
        quote = ch;
        i += 1;
        continue;
      }
      if (ch == '>') return i;
      i += 1;
    }
    throw FormatException('第 ${_lineOf(tagStart)} 行: 标签未闭合');
  }

  bool _startsWithIgnoreCase(String prefix, int index) {
    if (index + prefix.length > length) return false;
    return source.substring(index, index + prefix.length).toLowerCase() ==
        prefix.toLowerCase();
  }

  int _lineOf(int offset) {
    var line = 1;
    final end = offset.clamp(0, length);
    for (var i = 0; i < end; i++) {
      if (source.codeUnitAt(i) == 0x0a) line += 1;
    }
    return line;
  }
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

bool _isHtmlTagStart(String ch) {
  final code = ch.codeUnitAt(0);
  return (code >= 0x41 && code <= 0x5a) || (code >= 0x61 && code <= 0x7a);
}

bool _isXmlNameStart(String ch) {
  final code = ch.codeUnitAt(0);
  if ((code >= 0x41 && code <= 0x5a) || (code >= 0x61 && code <= 0x7a)) {
    return true;
  }
  return ch == '_' || ch == ':' || code >= 0x80;
}

bool _isNameChar(String ch) {
  if (_isWs(ch)) return false;
  if (ch == '/' ||
      ch == '>' ||
      ch == '<' ||
      ch == '=' ||
      ch == '"' ||
      ch == "'") {
    return false;
  }
  return true;
}

// ---------------------------------------------------------------------------
// 输出
// ---------------------------------------------------------------------------

String _compactOpen(_Element e, {required bool html}) {
  final s = e.open.trim();
  final out = <String>[];
  String? quote;
  var i = 0;
  while (i < s.length) {
    final ch = s[i];
    if (quote != null) {
      out.add(ch);
      if (ch == quote) quote = null;
      i += 1;
      continue;
    }
    if (ch == '"' || ch == "'") {
      quote = ch;
      out.add(ch);
      i += 1;
      continue;
    }
    if (_isWs(ch)) {
      var j = i + 1;
      while (j < s.length && _isWs(s[j])) {
        j += 1;
      }
      final next = j < s.length ? s[j] : '';
      final last = out.isEmpty ? '' : out.last;
      final isBeforeClose =
          next == '>' || (next == '/' && j + 1 < s.length && s[j + 1] == '>');
      if (!isBeforeClose &&
          next != '=' &&
          last != ' ' &&
          last != '<' &&
          last != '=' &&
          last != '/') {
        out.add(' ');
      }
      i = j;
      continue;
    }
    if (ch == '=') {
      if (out.isNotEmpty && out.last == ' ') out.removeLast();
      out.add('=');
      i += 1;
      continue;
    }
    if (ch == '/' && i + 1 < s.length && s[i + 1] == '>') {
      if (out.isNotEmpty && out.last == ' ') out.removeLast();
      out.add('/');
      i += 1;
      continue;
    }
    if (ch == '>') {
      if (out.isNotEmpty && out.last == ' ') out.removeLast();
      out.add('>');
      i += 1;
      continue;
    }
    out.add(ch);
    i += 1;
  }
  var result = out.join();
  if (html && e.voidTag) {
    if (result.endsWith('/>')) {
      result = '${result.substring(0, result.length - 2)}>';
    }
  } else if (e.selfClose) {
    if (!result.endsWith('/>')) {
      if (result.endsWith('>')) {
        result = '${result.substring(0, result.length - 1)}/>';
      } else {
        result = '$result/>';
      }
    }
  }
  return result;
}

String _collapseWs(String text) => text.replaceAll(RegExp(r'\s+'), ' ');

String? _renderPrettyNode(_Node node, int depth, String gap, bool html) {
  final indent = gap * depth;
  switch (node) {
    case _Text(:final value):
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return '$indent$trimmed';
    case _Raw(:final value):
      return '$indent$value';
    case _Element():
      return _renderPrettyElement(node, depth, gap, html);
  }
}

String _renderPrettyElement(_Element e, int depth, String gap, bool html) {
  final indent = gap * depth;
  final open = _compactOpen(e, html: html);
  if (e.selfClose) return '$indent$open';
  final close = '</${e.tag}>';
  if (e.rawText) {
    final content = e.children.map((c) => c is _Raw ? c.value : '').join();
    return '$indent$open$content$close';
  }

  final elements = e.children.whereType<_Element>().toList();
  final raws = e.children.whereType<_Raw>().toList();
  final texts = e.children.whereType<_Text>().toList();
  final hasText = texts.any((t) => t.value.trim().isNotEmpty);
  final hasNodeChild = elements.isNotEmpty || raws.isNotEmpty;

  if (!hasText && !hasNodeChild) {
    return '$indent$open$close';
  }
  if (!hasNodeChild && hasText) {
    final text = texts.map((t) => t.value).join().trim();
    return '$indent$open$text$close';
  }
  if (hasText) {
    final inner = _renderInlineChildren(e.children, html);
    return '$indent$open$inner$close';
  }

  // 纯子元素 / 注释：块级布局。
  final buffer = StringBuffer()..write('$indent$open');
  var inlineRun = StringBuffer();
  void flushInline() {
    if (inlineRun.isEmpty) return;
    final text = inlineRun.toString().trimRight();
    inlineRun = StringBuffer();
    if (text.isEmpty) return;
    buffer.write('\n${gap * (depth + 1)}$text');
  }

  for (final child in e.children) {
    if (child is _Text) {
      final trimmed = child.value.trim();
      if (trimmed.isEmpty) {
        if (html &&
            inlineRun.isNotEmpty &&
            child.value.contains(RegExp(r'\s'))) {
          if (!inlineRun.toString().endsWith(' ')) inlineRun.write(' ');
        }
        continue;
      }
      flushInline();
      buffer.write('\n${gap * (depth + 1)}$trimmed');
      continue;
    }
    if (child is _Raw) {
      flushInline();
      buffer.write('\n${gap * (depth + 1)}${child.value}');
      continue;
    }
    if (child is _Element) {
      if (html && !_isBlockElement(child)) {
        inlineRun.write(_renderInlineElement(child, html));
        continue;
      }
      flushInline();
      buffer.write('\n${_renderPrettyElement(child, depth + 1, gap, html)}');
    }
  }
  flushInline();
  buffer.write('\n$indent$close');
  return buffer.toString();
}

bool _isBlockElement(_Element e) {
  final lower = e.tag.toLowerCase();
  if (_htmlBlockTags.contains(lower)) return true;
  if (_htmlRawTextTags.contains(lower)) return true;
  if (_htmlVoidTags.contains(lower)) return false;
  return false;
}

String _renderInlineElement(_Element e, bool html) {
  final open = _compactOpen(e, html: html);
  if (e.selfClose) return open;
  final close = '</${e.tag}>';
  if (e.rawText) {
    final content = e.children.map((c) => c is _Raw ? c.value : '').join();
    return '$open$content$close';
  }
  return '$open${_renderInlineChildren(e.children, html)}$close';
}

String _renderInlineChildren(List<_Node> children, bool html) {
  final buffer = StringBuffer();
  for (final child in children) {
    switch (child) {
      case _Text(:final value):
        final collapsed = _collapseWs(value);
        if (collapsed.trim().isEmpty) {
          if (buffer.isNotEmpty && !buffer.toString().endsWith(' ')) {
            buffer.write(' ');
          }
          continue;
        }
        buffer.write(collapsed);
      case _Raw(:final value):
        buffer.write(value);
      case _Element():
        buffer.write(_renderInlineElement(child, html));
    }
  }
  return buffer.toString();
}

void _renderMinify(
  List<_Node> nodes,
  StringBuffer buffer, {
  required bool html,
}) {
  for (final node in nodes) {
    switch (node) {
      case _Text(:final value):
        final trimmed = value.trim();
        if (trimmed.isEmpty) continue;
        buffer.write(trimmed);
      case _Raw(:final value):
        buffer.write(value);
      case _Element():
        buffer.write(_compactOpen(node, html: html));
        if (node.selfClose) continue;
        _renderMinify(node.children, buffer, html: html);
        buffer.write('</${node.tag}>');
    }
  }
}

// ---------------------------------------------------------------------------
// SVG：轻量优化 + 美化 / 压缩
// ---------------------------------------------------------------------------

/// SVG 美化（多行缩进）：去掉注释、折叠只含单个子元素的 `<g>`、精简数值与路径。
String formatSvg(String source, {int indentSize = 2}) {
  final nodes = _parseSvg(source);
  final gap = ' ' * indentSize.clamp(1, 8).toInt();
  final parts = <String>[];
  for (final node in nodes) {
    final rendered = _renderPrettyNode(node, 0, gap, false);
    if (rendered != null && rendered.isNotEmpty) parts.add(rendered);
  }
  return parts.join('\n');
}

/// SVG 压缩（单行）：在美化基础上继续压缩标签间空白与属性空格。
String minifySvg(String source) {
  final nodes = _parseSvg(source);
  final buffer = StringBuffer();
  _renderMinify(nodes, buffer, html: false);
  return buffer.toString();
}

List<_Node> _parseSvg(String source) {
  final parser = _MarkupParser(source, html: false);
  final nodes = parser.parse();
  _Element? root;
  for (final node in nodes) {
    if (node is _Element) {
      root = node;
      break;
    }
  }
  if (root == null || root.tag.toLowerCase() != 'svg') {
    throw const FormatException('不是有效的 SVG：缺少 <svg> 根元素');
  }
  final pruned = _pruneSvgList(nodes);
  _optimizeSvgElement(root);
  return pruned;
}

List<_Node> _pruneSvgList(List<_Node> nodes) {
  final result = <_Node>[];
  for (final node in nodes) {
    if (node is _Raw) {
      if (node.value.startsWith('<!--')) continue; // 去掉注释
      result.add(node);
      continue;
    }
    if (node is _Element) {
      node.children = _pruneSvgList(node.children);
      final isGroup = node.tag.toLowerCase() == 'g';
      if (isGroup) {
        final childElements = node.children.whereType<_Element>().toList();
        final hasOther = node.children.any(
          (c) => c is _Raw || (c is _Text && c.value.trim().isNotEmpty),
        );
        if (!hasOther && childElements.isEmpty) {
          continue; // 空 <g> 直接删掉
        }
        if (!hasOther && childElements.length == 1 && !node.selfClose) {
          final child = childElements.single;
          _mergeGroupAttributes(node, child);
          result.add(child);
          continue;
        }
        if (!hasOther && _hasNoAttributes(node) && !node.selfClose) {
          result.addAll(node.children);
          continue;
        }
      }
      _optimizeSvgElement(node);
      result.add(node);
    } else {
      result.add(node);
    }
  }
  return result;
}

bool _hasNoAttributes(_Element e) {
  final inner = e.open.trim();
  if (!inner.startsWith('<')) return false;
  var afterName = inner.substring(1).trimLeft();
  final nameMatch = RegExp(r'^[^\s/>]+').firstMatch(afterName);
  if (nameMatch == null) return false;
  afterName = afterName.substring(nameMatch.end).trim();
  return afterName == '>' || afterName == '/>';
}

void _mergeGroupAttributes(_Element group, _Element child) {
  final attrs = _parseOpenAttributes(group.open);
  if (attrs.isEmpty) return;
  final childAttrs = _parseOpenAttributes(child.open)
      .map((a) => a.name)
      .toSet();
  final additions = <String>[];
  for (final attr in attrs) {
    if (childAttrs.contains(attr.name)) continue;
    additions.add('${attr.name}="${_escapeAttrValue(attr.value)}"');
  }
  if (additions.isEmpty) return;
  final open = child.open.trimRight();
  final slash = open.endsWith('/>') ? '/>' : '>';
  final body = slash == '/>'
      ? open.substring(0, open.length - 2).trimRight()
      : open.substring(0, open.length - 1).trimRight();
  child.open = '$body ${additions.join(' ')}$slash';
}

class _SvgAttr {
  const _SvgAttr(this.name, this.value);
  final String name;
  final String value;
}

final RegExp _attrPattern = RegExp(
  r'([A-Za-z_:][-\w:.]*)\s*=\s*(?:"([^"]*)"|\x27([^\x27]*)\x27)',
);

List<_SvgAttr> _parseOpenAttributes(String open) {
  final result = <_SvgAttr>[];
  for (final m in _attrPattern.allMatches(open)) {
    result.add(_SvgAttr(m.group(1)!, m.group(2) ?? m.group(3) ?? ''));
  }
  return result;
}

const Set<String> _numericAttrs = {
  'width',
  'height',
  'x',
  'y',
  'x1',
  'y1',
  'x2',
  'y2',
  'cx',
  'cy',
  'r',
  'rx',
  'ry',
  'fx',
  'fy',
  'offset',
  'opacity',
  'fill-opacity',
  'stroke-opacity',
  'stroke-width',
  'stroke-dashoffset',
  'stroke-miterlimit',
  'font-size',
};

void _optimizeSvgElement(_Element e) {
  final isPath = e.tag.toLowerCase() == 'path';
  final open = e.open;
  var changed = false;
  var rebuilt = open;
  // 逐个属性重写：d 路径压缩、数值属性去掉多余 0。
  final matches = _attrPattern.allMatches(open).toList();
  if (matches.isEmpty) return;
  final buffer = StringBuffer();
  var cursor = 0;
  for (final m in matches) {
    final name = m.group(1)!;
    final value = m.group(2) ?? m.group(3) ?? '';
    var nextValue = value;
    if (isPath && name == 'd') {
      nextValue = _normalizePathData(value);
    } else if (_numericAttrs.contains(name.toLowerCase())) {
      nextValue = _shortenNumber(value);
    }
    if (nextValue != value) changed = true;
    buffer.write(open.substring(cursor, m.start));
    buffer.write('$name="${_escapeAttrValue(nextValue)}"');
    cursor = m.end;
  }
  buffer.write(open.substring(cursor));
  rebuilt = buffer.toString();
  if (changed || rebuilt != open) e.open = rebuilt;
}

String _escapeAttrValue(String value) => value.replaceAll('"', '&quot;');

String _shortenNumber(String text) {
  final trimmed = text.trim();
  if (!RegExp(r'^-?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?$').hasMatch(trimmed)) {
    return text;
  }
  final value = double.tryParse(trimmed);
  if (value == null || value.isNaN || value.isInfinite) return text;
  if (value == 0) return '0';
  if (value == value.truncateToDouble() && value.abs() < 1e15) {
    return value.toInt().toString();
  }
  var formatted = value.toString();
  if (formatted.contains('e')) return formatted;
  if (formatted.startsWith('0.')) {
    formatted = formatted.substring(1);
  } else if (formatted.startsWith('-0.')) {
    formatted = '-${formatted.substring(2)}';
  }
  if (formatted.contains('.')) {
    formatted = formatted.replaceFirst(RegExp(r'0+$'), '');
    if (formatted.endsWith('.')) {
      formatted = formatted.substring(0, formatted.length - 1);
    }
  }
  return formatted;
}

String _normalizePathData(String d) {
  var result = d.trim();
  if (result.isEmpty) return result;
  result = result.replaceAll(RegExp(r'\s+'), ' ');
  result = result.replaceAll(RegExp(r'\s*,\s*'), ',');
  result = result.replaceAllMapped(
    RegExp(r'\s+([A-Za-z])'),
    (m) => m.group(1)!,
  );
  result = result.replaceAllMapped(
    RegExp(r'([A-Za-z])\s+'),
    (m) => m.group(1)!,
  );
  result = result.replaceAllMapped(RegExp(r'\s+(-)'), (m) => m.group(1)!);
  result = result.replaceAllMapped(RegExp(r',([A-Za-z])'), (m) => m.group(1)!);
  return result;
}
