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
    expect(normalizeHandbookLanguage('cs'), 'csharp');
    expect(normalizeHandbookLanguage('golang'), 'go');
    expect(normalizeHandbookLanguage('rs'), 'rust');
    expect(normalizeHandbookLanguage('jsx'), 'javascript');
    expect(normalizeHandbookLanguage('react'), 'javascript');
    expect(normalizeHandbookLanguage('nodejs'), 'javascript');
    expect(normalizeHandbookLanguage('ts'), 'javascript');
    expect(normalizeHandbookLanguage('typescript'), 'javascript');
    expect(normalizeHandbookLanguage('vue'), 'html');
    expect(normalizeHandbookLanguage('shell'), 'bash');
    expect(normalizeHandbookLanguage('sh'), 'bash');
    expect(normalizeHandbookLanguage('kt'), 'kotlin');
    expect(normalizeHandbookLanguage('mongodb'), 'javascript');
    expect(normalizeHandbookLanguage('mongosh'), 'javascript');
    expect(normalizeHandbookLanguage('json'), 'javascript');
    expect(normalizeHandbookLanguage('postgresql'), 'sql');
    expect(normalizeHandbookLanguage('pgsql'), 'sql');
    expect(normalizeHandbookLanguage('mysql'), 'sql');
    expect(normalizeHandbookLanguage('sqlite'), 'sql');
    expect(
      kindsOf(highlightHandbookCode('SELECT 1 FROM t;', 'mysql'), 'SELECT'),
      contains(HandbookTokenKind.keyword),
    );
    expect(normalizeHandbookLanguage('c'), 'c');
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

  test('C：预处理指令、关键字与字符串', () {
    const code =
        '#include <stdio.h>\n'
        'int main() {\n'
        '  printf("Hello");\n'
        '  return 0;\n'
        '}\n';
    final tokens = highlightHandbookCode(code, 'c');
    expect(rebuild(tokens), code);
    expect(
      kindsOf(tokens, '#include <stdio.h>'),
      contains(HandbookTokenKind.keyword),
    );
    expect(kindsOf(tokens, 'int'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'return'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, '"Hello"'), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '0'), contains(HandbookTokenKind.number));
  });

  test('C#：关键字、类型与字符串', () {
    const code =
        'using System;\n'
        'class Program {\n'
        '  static void Main() {\n'
        '    int x = 1;\n'
        '    Console.WriteLine("hi");\n'
        '  }\n'
        '}\n';
    final tokens = highlightHandbookCode(code, 'cs');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'using'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'class'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'static'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'int'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'Program'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, '1'), contains(HandbookTokenKind.number));
    expect(kindsOf(tokens, '"hi"'), contains(HandbookTokenKind.string));
  });

  test('Go：关键字、内建类型与字符串', () {
    const code =
        'package main\n'
        'import "fmt"\n'
        'func main() {\n'
        '  var name string = "Go"\n'
        '  fmt.Println(name)\n'
        '}\n';
    final tokens = highlightHandbookCode(code, 'go');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'package'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'import'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'func'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'var'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'string'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, '"fmt"'), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '"Go"'), contains(HandbookTokenKind.string));
  });

  test('Rust：关键字、生命周期与字符串', () {
    const code =
        "fn main() {\n"
        "  let s: &'a str = \"hi\";\n"
        "  println!(\"{}\", s);\n"
        "}\n";
    final tokens = highlightHandbookCode(code, 'rust');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'fn'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'let'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'str'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, "'a"), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, '"hi"'), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '"{}"'), contains(HandbookTokenKind.string));
  });

  test('React / JSX：关键字、字符串、数字与注释', () {
    const code =
        'import { useState } from "react";\n'
        '// hook\n'
        'const [count, setCount] = useState(0);\n'
        'return <h1>{count}</h1>;\n';
    final tokens = highlightHandbookCode(code, 'jsx');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'import'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'const'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'return'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, '"react"'), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '0'), contains(HandbookTokenKind.number));
    expect(kindsOf(tokens, '// hook'), contains(HandbookTokenKind.comment));
  });

  test('Node.js：关键字、字符串、数字与注释', () {
    const code =
        'const http = require("http");\n'
        '// server\n'
        'http.createServer((req, res) => res.end("ok")).listen(3000);\n';
    final tokens = highlightHandbookCode(code, 'nodejs');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'const'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, '"http"'), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '3000'), contains(HandbookTokenKind.number));
    expect(kindsOf(tokens, '// server'), contains(HandbookTokenKind.comment));
  });

  test('Angular TypeScript：导入、装饰器与类关键字', () {
    const code =
        "import { Component } from '@angular/core';\n"
        '@Component({ selector: "app-root" })\n'
        'export class AppComponent {}\n';
    final tokens = highlightHandbookCode(code, 'ts');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'import'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'export'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'class'), contains(HandbookTokenKind.keyword));
    expect(
      kindsOf(tokens, "'@angular/core'"),
      contains(HandbookTokenKind.string),
    );
  });

  test('Vue：模板标签与属性高亮', () {
    const code = '<div v-bind:class="active">{{ message }}</div>';
    final tokens = highlightHandbookCode(code, 'vue');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, '<div'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, '"active"'), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '</div>'), contains(HandbookTokenKind.keyword));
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

  test('CSS：属性与值高亮', () {
    const code = 'p {\n  color: red;\n  font-size: 20px;\n}';
    final tokens = highlightHandbookCode(code, 'css');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'color'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'red'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, '20'), contains(HandbookTokenKind.number));
  });

  test('Kotlin：关键字、内建类型与字符串', () {
    const code =
        'fun main() {\n'
        '  val name: String = "Kotlin"\n'
        '  if (name.isNotEmpty()) println(name)\n'
        '}';
    final tokens = highlightHandbookCode(code, 'kotlin');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'fun'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'val'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'if'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'String'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, '"Kotlin"'), contains(HandbookTokenKind.string));
  });

  test('Bash：井号注释、命令关键字与变量', () {
    const code =
        '# greet\n'
        'echo "hi"\n'
        'name=\$USER\n'
        'if [ -f file ]; then\n'
        '  cat file\n'
        'fi';
    final tokens = highlightHandbookCode(code, 'shell');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, '# greet'), contains(HandbookTokenKind.comment));
    expect(kindsOf(tokens, 'echo'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'if'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, r'$USER'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, '"hi"'), contains(HandbookTokenKind.string));
  });

  test('Dart：关键字、内建类型与字符串', () {
    const code =
        'final greeting = "Hello";\n'
        'Future<void> main() async {\n'
        '  // note\n'
        '  print(greeting);\n'
        '}';
    final tokens = highlightHandbookCode(code, 'dart');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'final'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'async'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'void'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'Future'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, '"Hello"'), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '// note'), contains(HandbookTokenKind.comment));
  });

  test('SQL：关键字、类型、字符串与 -- 注释', () {
    const code =
        'SELECT name, age\n'
        "FROM users -- note\n"
        "WHERE city = 'London';";
    final tokens = highlightHandbookCode(code, 'postgresql');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'SELECT'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'FROM'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'WHERE'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, "'London'"), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '-- note'), contains(HandbookTokenKind.comment));
  });

  test('Swift：关键字、内建类型与字符串', () {
    const code =
        'let name: String = "Swift"\n'
        'func greet() -> String {\n'
        '  // note\n'
        '  return name\n'
        '}';
    final tokens = highlightHandbookCode(code, 'swift');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'let'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'func'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'return'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'String'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, '"Swift"'), contains(HandbookTokenKind.string));
    expect(kindsOf(tokens, '// note'), contains(HandbookTokenKind.comment));
  });

  test('Ruby：关键字、内建类型、井号注释与插值字符串', () {
    const code =
        'def greet(name = String.new("Ruby"))\n'
        '  # note\n'
        '  puts "Hello, #{name}"\n'
        'end';
    final tokens = highlightHandbookCode(code, 'ruby');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'def'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'end'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'puts'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'String'), contains(HandbookTokenKind.type));
    expect(
      kindsOf(tokens, '"Hello, #{name}"'),
      contains(HandbookTokenKind.string),
    );
    expect(kindsOf(tokens, '# note'), contains(HandbookTokenKind.comment));
  });

  test('Erlang：关键字、内建类型、百分号注释与原子字符串', () {
    const code =
        '-module(greet).\n'
        '-export([hello/1]).\n'
        '-spec hello(atom()) -> {ok, list()} | error.\n'
        'hello(Name) when is_list(Name) ->\n'
        '  % note\n'
        '  io:format("Hello, ~s!~n", [Name]),\n'
        '  {ok, Name};\n'
        'hello(_) -> error.';
    final tokens = highlightHandbookCode(code, 'erlang');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'module'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'when'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'atom'), contains(HandbookTokenKind.type));
    expect(kindsOf(tokens, 'list'), contains(HandbookTokenKind.type));
    expect(
      kindsOf(tokens, '"Hello, ~s!~n"'),
      contains(HandbookTokenKind.string),
    );
    expect(kindsOf(tokens, '% note'), contains(HandbookTokenKind.comment));
    expect(kindsOf(tokens, 'ok'), isNot(contains(HandbookTokenKind.type)));
  });

  test('Just：配方关键字、井号注释与字符串', () {
    const code =
        'set shell := ["bash", "-cu"]\n'
        '# note\n'
        'test target="all":\n'
        '  echo "run {{target}}"\n';
    final tokens = highlightHandbookCode(code, 'just');
    expect(rebuild(tokens), code);
    expect(kindsOf(tokens, 'set'), contains(HandbookTokenKind.keyword));
    expect(kindsOf(tokens, 'set'), isNot(contains(HandbookTokenKind.type)));
    expect(kindsOf(tokens, '# note'), contains(HandbookTokenKind.comment));
    expect(kindsOf(tokens, '"bash"'), contains(HandbookTokenKind.string));
  });

  test('空文本与未知语言不报错', () {
    expect(highlightHandbookCode('', 'java'), isEmpty);
    const code = 'x = 1;';
    expect(rebuild(highlightHandbookCode(code, 'unknown')), code);
  });
}
