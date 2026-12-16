import 'package:develop_assistant/ui/handbook/handbook_syntax.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<HandbookTokenKind> kindsOf(List<HandbookToken> tokens, String text) => [
    for (final token in tokens)
      if (token.text == text) token.kind,
  ];

  String rebuild(List<HandbookToken> tokens) =>
      tokens.map((token) => token.text).join();

  test('语言别名归一化', () {
    expect(normalizeHandbookLanguage('C++'), 'cpp');
    expect(normalizeHandbookLanguage('c#'), 'csharp');
    expect(normalizeHandbookLanguage('PY'), 'python');
    expect(normalizeHandbookLanguage(''), 'plain');
  });

  test('Java：关键字 / 字符串 / 数字 / 注释 / 类型', () {
    const code =
        'public class Main {\n'
        '  // 注释\n'
        '  String name = "Ada";\n'
        '  int age = 42;\n'
        '}\n';
    final tokens = highlightHandbookCode(code, 'java');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'public'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'class'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'Main'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, 'String'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, '"Ada"'), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '42'), contains(HandbookTokenKind.number));
    expect(
      tokens.any(
        (t) => t.kind == HandbookTokenKind.comment && t.text.contains('注释'),
      ),
      isTrue,
    );
  });

  test('Python：井号注释与三引号字符串', () {
    const code =
        '# note\n'
        'def greet(name):\n'
        '    """多行\n'
        '    字符串"""\n'
        '    return f"hi {name}"\n';
    final tokens = highlightHandbookCode(code, 'python');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'def'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'return'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, '# note'), contains(HandbookTokenKind.comment));
    expect(
      tokens.any(
        (t) => t.kind == HandbookTokenKind.string && t.text.contains('多行'),
      ),
      isTrue,
    );
  });

  test('PHP：变量、开始标记与大小写不敏感关键字', () {
    const code = r'''<?php
ECHO $name;
?>''';
    final tokens = highlightHandbookCode(code, 'php');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, '<?php'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, r'$name'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, 'ECHO'), contains(HandbookTokenKind.keyword));
  });

  test('C++：预处理指令与普通代码', () {
    const code =
        '#include <iostream>\n'
        'int main() {\n'
        '  std::cout << "hi";\n'
        '  return 0;\n'
        '}\n';
    final tokens = highlightHandbookCode(code, 'cpp');
    expect(rebuild(tokens), code);
    expect(
      kindsOf(tokens, '#include <iostream>'),
      contains(HandbookTokenKind.keyword),
    );
    expect(kindsOf(tokens, 'int'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, '"hi"'), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '0'), contains(HandbookTokenKind.number));
  });

  test('HTML：注释、标签名、属性与属性值', () {
    const code =
        '<!-- hi -->\n'
        '<div class="box">Hello</div>';
    final tokens = highlightHandbookCode(code, 'html');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, '<!-- hi -->'), contains(HandbookTokenKind.comment));
    expect(kindsOf(tokens, '<div'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'class'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, '"box"'), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '</div>'), contains(HandbookTokenKind.keyword));
  });

  test('空文本与未知语言不报错', () {
    expect(highlightHandbookCode('', 'java'), isEmpty);
    const code = 'x = 1;';
    expect(rebuild(highlightHandbookCode(code, 'unknown')), code);
  });
}
