/// HTML 格式化与压缩（纯 Dart，手写宽容解析器）。
///
/// 与 magic-tools 的 HTML 格式化行为对齐：块级标签各占一行、纯行内子树压成
/// 一行、`script` / `style` / `pre` / `textarea` 原文保留、标签大小写保留，
/// 残缺结构尽量宽容输出。

library;

const Set<String> _blockTags = {
  'html',
  'head',
  'body',
  'main',
  'nav',
  'header',
  'footer',
  'section',
  'article',
  'aside',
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
  'dl',
  'dt',
  'dd',
  'menu',
  'table',
  'thead',
  'tbody',
  'tfoot',
  'tr',
  'td',
  'th',
  'caption',
  'colgroup',
  'blockquote',
  'form',
  'fieldset',
  'figure',
  'figcaption',
  'details',
  'summary',
  'address',
  'hr',
  'pre',
  'template',
  'meta',
  'link',
  'title',
  'base',
};

const Set<String> _voidTags = {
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

const Set<String> _rawTextTags = {'script', 'style', 'pre', 'textarea'};

bool _isBlock(String tag) => _blockTags.contains(tag.toLowerCase());

sealed class _Node {
  const _Node();
}

class _Text extends _Node {
  const _Text(this.raw);
  final String raw;
}

class _Raw extends _Node {
  const _Raw(this.raw);
  final String raw;
}

class _Element extends _Node {
  _Element({
    required this.tag,
    required this.open,
    required this.close,
    required this.rawText,
    required this.rawBody,
    required this.children,
  });

  final String tag;
  final String open;
  final String? close;
  final bool rawText;
  final String rawBody;
  final List<_Node> children;
}

List<_Node> _tokenize(String source) {
  final root = <_Node>[];
  final stack = <_Element>[];
  List<_Node> top() => stack.isEmpty ? root : stack.last.children;

  void pushText(String value) {
    if (value.isEmpty) return;
    final list = top();
    if (list.isNotEmpty && list.last is _Text) {
      final last = list.last as _Text;
      list[list.length - 1] = _Text(last.raw + value);
    } else {
      list.add(_Text(value));
    }
  }

  void pushNode(_Node node) => top().add(node);

  int scanGt(int lt) {
    var j = lt + 1;
    String? quote;
    for (; j < source.length; j++) {
      final ch = source[j];
      if (quote != null) {
        if (ch == quote) quote = null;
        continue;
      }
      if (ch == '"' || ch == "'") {
        quote = ch;
        continue;
      }
      if (ch == '>') break;
    }
    return j;
  }

  var i = 0;
  while (i < source.length) {
    final lt = source.indexOf('<', i);
    if (lt < 0) {
      pushText(source.substring(i));
      break;
    }
    if (lt > i) pushText(source.substring(i, lt));

    if (source.startsWith('<!--', lt)) {
      final end = source.indexOf('-->', lt + 4);
      if (end < 0) {
        pushText(source.substring(lt));
        break;
      }
      pushNode(_Raw(source.substring(lt, end + 3)));
      i = end + 3;
      continue;
    }
    if (source.startsWith('<!', lt) || source.startsWith('<?', lt)) {
      final end = scanGt(lt);
      if (end >= source.length) {
        pushText(source.substring(lt));
        break;
      }
      pushNode(_Raw(source.substring(lt, end + 1)));
      i = end + 1;
      continue;
    }
    if (lt + 1 < source.length && source[lt + 1] == '/') {
      final match = RegExp(r'^<\/\s*([A-Za-z][\w:.-]*)\s*>')
          .firstMatch(source.substring(lt));
      if (match == null) {
        pushText(source[lt]);
        i = lt + 1;
        continue;
      }
      final name = match.group(1)!.toLowerCase();
      for (var k = stack.length - 1; k >= 0; k--) {
        if (stack[k].tag.toLowerCase() == name) {
          stack.removeRange(k, stack.length);
          break;
        }
      }
      i = lt + match.group(0)!.length;
      continue;
    }
    final open = RegExp(r'^<([A-Za-z][\w:.-]*)')
        .firstMatch(source.substring(lt));
    if (open == null) {
      pushText(source[lt]);
      i = lt + 1;
      continue;
    }
    final gt = scanGt(lt);
    if (gt >= source.length) {
      pushText(source.substring(lt));
      break;
    }
    final openRaw = source.substring(lt, gt + 1);
    final name = open.group(1)!;
    final lower = name.toLowerCase();
    final selfClose = RegExp(r'/\s*>$').hasMatch(openRaw);
    if (_rawTextTags.contains(lower) && !selfClose) {
      final closeRe = RegExp(
        '</\\s*${RegExp.escape(name)}\\s*>',
        caseSensitive: false,
      );
      final rest = source.substring(gt + 1);
      final closeMatch = closeRe.firstMatch(rest);
      final body = closeMatch == null
          ? rest
          : rest.substring(0, closeMatch.start);
      pushNode(
        _Element(
          tag: name,
          open: openRaw,
          close: closeMatch?.group(0),
          rawText: true,
          rawBody: body,
          children: const [],
        ),
      );
      i = closeMatch == null
          ? source.length
          : gt + 1 + closeMatch.start + closeMatch.group(0)!.length;
      continue;
    }
    final voidTag = selfClose || _voidTags.contains(lower);
    final el = _Element(
      tag: name,
      open: openRaw,
      close: voidTag ? null : '</$name>',
      rawText: false,
      rawBody: '',
      children: <_Node>[],
    );
    pushNode(el);
    if (!voidTag) stack.add(el);
    i = gt + 1;
  }
  return root;
}

String _collapse(String text) => text.replaceAll(RegExp(r'[ \t\r\n\f]+'), ' ');

bool _isInlineTree(_Element el) {
  for (final child in el.children) {
    if (child is _Raw) return false;
    if (child is _Text) continue;
    if (child is _Element) {
      if (child.rawText || _isBlock(child.tag) || !_isInlineTree(child)) {
        return false;
      }
    }
  }
  return true;
}

String _renderInline(List<_Node> nodes) {
  final parts = <String>[];
  for (final child in nodes) {
    if (child is _Text) {
      parts.add(_collapse(child.raw));
    } else if (child is _Raw) {
      parts.add(child.raw);
    } else if (child is _Element) {
      final inner = child.rawText
          ? child.rawBody
          : _renderInline(child.children);
      parts.add('${child.open}$inner${child.close ?? ''}');
    }
  }
  return parts.join().trim();
}

void _emitRawElement(_Element el, int depth, String indent, List<String> out) {
  out.add('${indent * depth}${el.open}${el.rawBody}${el.close ?? ''}');
}

void _emitElement(_Element el, int depth, String indent, List<String> out) {
  final pad = indent * depth;
  if (el.children.isEmpty) {
    out.add('$pad${el.open}${el.close ?? ''}');
    return;
  }
  if (_isInlineTree(el)) {
    out.add('$pad${el.open}${_renderInline(el.children)}${el.close ?? ''}');
    return;
  }
  out.add('$pad${el.open}');
  _emitChildren(el.children, depth + 1, indent, out);
  out.add('$pad${el.close ?? ''}');
}

void _emitChildren(
  List<_Node> nodes,
  int depth,
  String indent,
  List<String> out,
) {
  var seg = <_Node>[];
  final pad = indent * depth;

  void flush() {
    if (seg.isEmpty) return;
    final text = _renderInline(seg);
    if (text.isNotEmpty) out.add('$pad$text');
    seg = <_Node>[];
  }

  for (final child in nodes) {
    if (child is _Text) {
      seg.add(child);
      continue;
    }
    if (child is _Raw) {
      flush();
      out.add('$pad${child.raw}');
      continue;
    }
    if (child is _Element) {
      if (child.rawText) {
        flush();
        _emitRawElement(child, depth, indent, out);
        continue;
      }
      if (_isBlock(child.tag)) {
        flush();
        _emitElement(child, depth, indent, out);
        continue;
      }
      seg.add(child);
    }
  }
  flush();
}

/// 格式化 HTML；非法 / 残缺结构尽量宽容输出，结果以换行结尾（空输入返回空串）。
String formatHtml(String source, {int indentSize = 2}) {
  final size = indentSize.clamp(1, 8);
  final indent = ' ' * size;
  final nodes = _tokenize(source);
  final out = <String>[];
  _emitChildren(nodes, 0, indent, out);
  final joined = out.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  return joined.isEmpty ? '' : '$joined\n';
}

/// 压缩 HTML：去掉标签之间的空白，保留文本与原文元素内容。
String minifyHtml(String source) {
  final nodes = _tokenize(source);
  final buffer = StringBuffer();
  void walk(List<_Node> list) {
    for (final node in list) {
      if (node is _Text) {
        if (node.raw.trim().isEmpty) continue;
        buffer.write(_collapse(node.raw));
      } else if (node is _Raw) {
        buffer.write(node.raw);
      } else if (node is _Element) {
        buffer.write(node.open);
        if (node.rawText) {
          buffer.write(node.rawBody);
        } else {
          walk(node.children);
        }
        buffer.write(node.close ?? '');
      }
    }
  }

  walk(nodes);
  return buffer.toString();
}
