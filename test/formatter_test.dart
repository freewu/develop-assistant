import 'package:develop_assistant/ui/tools/formatter/html_format.dart';
import 'package:develop_assistant/ui/tools/formatter/js_format.dart';
import 'package:develop_assistant/ui/tools/formatter/js_obfuscate.dart';
import 'package:develop_assistant/ui/tools/formatter/json5_codec.dart';
import 'package:develop_assistant/ui/tools/formatter/json_format.dart';
import 'package:develop_assistant/ui/tools/formatter/sql_format.dart';
import 'package:develop_assistant/ui/tools/formatter/svg_format.dart';
import 'package:develop_assistant/ui/tools/formatter/xml_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JSON 格式化', () {
    test('2 空格缩进输出', () {
      const src =
          '{"name":"magic","tags":["a","b"],"count":3,"ok":true,"none":null}';
      expect(
        jsonPretty(src),
        [
          '{',
          '  "name": "magic",',
          '  "tags": [',
          '    "a",',
          '    "b"',
          '  ],',
          '  "count": 3,',
          '  "ok": true,',
          '  "none": null',
          '}',
        ].join('\n'),
      );
    });

    test('压缩为一行', () {
      const pretty = '{\n  "a": 1,\n  "b": [1, 2]\n}';
      expect(jsonCompact(pretty), '{"a":1,"b":[1,2]}');
    });

    test('中文与转义字符保留', () {
      const src = '{"名字":"工具","esc":"a\\"b"}';
      expect(jsonPretty(src), '{\n  "名字": "工具",\n  "esc": "a\\"b"\n}');
      expect(jsonCompact('{ "n" : "中文" }'), '{"n":"中文"}');
    });

    test('顶层数组与基本值', () {
      expect(
        jsonPretty('[1,2,{"k":null}]'),
        '[\n  1,\n  2,\n  {\n    "k": null\n  }\n]',
      );
      expect(jsonPretty('"hello"'), '"hello"');
    });

    test('非法 JSON 抛错', () {
      expect(() => jsonPretty('{a:1}'), throwsFormatException);
      expect(() => jsonPretty(''), throwsFormatException);
      expect(() => jsonCompact('{"a":1,}'), throwsFormatException);
    });
  });

  group('JSON5 解析与格式化', () {
    test('超集语法', () {
      expect(j5Parse('{a: 1, b: 2,}'), {'a': 1, 'b': 2});
      expect(j5Parse("{name: 'hello'}"), {'name': 'hello'});
      expect(j5Parse('{\n  // 注释\n  a: 1, /* 块 */ b: 2\n}'), {'a': 1, 'b': 2});
      expect(j5Parse('{hex: 0xFF, p: +1.5}'), {'hex': 255, 'p': 1.5});
      expect(j5Parse('[1, "a",]'), [1, 'a']);
      expect(j5Parse('{list:[{x:1},{x:2}], s: "v"}'), {
        'list': [
          {'x': 1},
          {'x': 2},
        ],
        's': 'v',
      });
      expect(j5Parse('{"a": 1}'), {'a': 1});
    });

    test('语法错误抛出', () {
      expect(() => j5Parse('{a: }'), throwsFormatException);
      expect(() => j5Parse('not json5'), throwsFormatException);
    });

    test('pretty / compact', () {
      final out = j5Pretty('{a:1,b:[1,2]}');
      expect(out.contains('\n'), isTrue);
      expect(out.contains('  a: 1,'), isTrue);
      expect(j5Parse(out), {
        'a': 1,
        'b': [1, 2],
      });

      final compact = j5Compact('{a: 1, b: [1, 2,],}');
      expect(compact.contains('\n'), isFalse);
      expect(compact, '{a:1,b:[1,2]}');
      expect(j5Parse(compact), {
        'a': 1,
        'b': [1, 2],
      });

      final stripped = j5Pretty('// header\n{a: /*x*/ 1}');
      expect(stripped.contains('header'), isFalse);
      expect(j5Parse(stripped), {'a': 1});

      final quoted = j5Pretty("{s: 'it\\'s'}");
      expect((j5Parse(quoted) as Map)['s'], "it's");
    });
  });

  group('JavaScript 词法与格式化', () {
    test('tokenize 基本类型与正则', () {
      expect(
        tokenizeJs('const re = /a\\d+/gi; let n = 1.5e3;')
            .map((t) => t.type)
            .toList(),
        [
          JsTokenType.name,
          JsTokenType.name,
          JsTokenType.punct,
          JsTokenType.regex,
          JsTokenType.punct,
          JsTokenType.name,
          JsTokenType.name,
          JsTokenType.punct,
          JsTokenType.number,
          JsTokenType.punct,
        ],
      );
      expect(tokenizeJs('0xFF 0b1010 0o17 1_000').map((t) => t.type).toSet(), {
        JsTokenType.number,
      });
      final slashValues = tokenizeJs('a / b / c')
          .where((t) => t.value == '/')
          .length;
      expect(slashValues, 2);
      expect(
        tokenizeJs('const r = /ab+/g;').any((t) => t.type == JsTokenType.regex),
        isTrue,
      );
      expect(
        tokenizeJs('if (x) /re/.test(y);')
            .any((t) => t.type == JsTokenType.regex),
        isTrue,
      );
      expect(
        tokenizeJs('return /re/;').any((t) => t.type == JsTokenType.regex),
        isTrue,
      );
      expect(tokenizeJs('a /= 2;').any((t) => t.value == '/='), isTrue);
    });

    test('模板字符串与字符串 token', () {
      final tpl = tokenizeJs(r'const t = `a${b + `${c}`}d`;')
          .where((t) => t.type == JsTokenType.template)
          .toList();
      expect(tpl.length, 1);
      expect(tpl.first.value, r'`a${b + `${c}`}d`');
      expect(
        tokenizeJs("const s = 'a\\'b\\u4e2d';").map((t) => t.value),
        contains("'a\\'b\\u4e2d'"),
      );
    });

    test('注释与 nl 记录', () {
      final comments = tokenizeJs('a; // one\n\n// two\nb;')
          .where((t) => t.type == JsTokenType.comment)
          .toList();
      expect(comments.map((t) => t.value), ['// one', '// two']);
      expect(comments.map((t) => t.nl), [0, 2]);
      expect(significant(tokenizeJs('a /* c */ b')).map((t) => t.value), [
        'a',
        'b',
      ]);
      final toks = tokenizeJs('a /* c */ b');
      expect(significantAt(toks, 1, 1)?.value, 'b');
      expect(significantAt(toks, 1, -1)?.value, 'a');
    });

    test('ctrl / block 标记', () {
      final toks = tokenizeJs('if (a) {} a = {b: 1}');
      expect(toks.firstWhere((t) => t.value == ')').ctrl, isTrue);
      final braces = toks.where((t) => t.value == '}').toList();
      expect(braces[0].block, isTrue);
      expect(braces[1].block, isFalse);
    });

    test('ASI 保护', () {
      bool hazardAt(String code, String tokenValue) {
        final toks = tokenizeJs(code);
        final idx = toks.indexWhere(
          (t) => t.type != JsTokenType.comment && t.value == tokenValue,
        );
        expect(idx, greaterThanOrEqualTo(0));
        return asiHazard(significantAt(toks, idx - 1, -1), toks[idx]);
      }

      expect(hazardAt('function f(){\nreturn\n1\n}', '1'), isTrue);
      expect(hazardAt('while(a){\ncontinue\nc()\n}', 'c'), isTrue);
      expect(hazardAt('function f(){ return 1 }', '1'), isFalse);
      expect(hazardAt('a = b\n(c) = d', '('), isFalse);
      expect(hazardAt('a = b\n[1]', '['), isFalse);
      expect(hazardAt('a = b\n!c', '!'), isTrue);
      expect(hazardAt('a = b\n`t`', '`t`'), isTrue);
      expect(hazardAt('return\n/re/.test(c)', '/re/'), isTrue);
      expect(hazardAt('a\n++b', '++'), isTrue);
      expect(hazardAt('a = {b:1}\nfoo()', 'foo'), isTrue);
      expect(hazardAt('if(a){}\nfoo()', 'foo'), isFalse);
      expect(minifyJs('a = {b:1}\nfoo()'), 'a={b:1}\nfoo()');
      expect(minifyJs('if(a){x=1}\ny=2'), 'if(a){x=1}y=2');
    });

    test('needsSpace', () {
      JsToken tok(JsTokenType type, String value) =>
          JsToken(type: type, value: value, nl: 0, start: 0, end: 0);
      expect(needsSpace('a', tok(JsTokenType.name, 'b')), isTrue);
      expect(needsSpace('1', tok(JsTokenType.punct, '.')), isTrue);
      expect(needsSpace('+', tok(JsTokenType.punct, '+')), isTrue);
      expect(needsSpace('=', tok(JsTokenType.punct, '=')), isTrue);
      expect(needsSpace('(', tok(JsTokenType.name, 'a')), isFalse);
      expect(needsSpace('a', tok(JsTokenType.punct, ')')), isFalse);
    });

    test('压缩', () {
      expect(
        minifyJs('x = a + +b; y = a - -b; z = 1 .toString();'),
        'x=a+ +b;y=a- -b;z=1 .toString();',
      );
      expect(minifyJs('for (const k in obj) {}'), 'for(const k in obj){}');
      expect(minifyJs('typeof a === "number"'), 'typeof a==="number"');
      expect(minifyJs('a = 1; /* c */ b = 2;\n// tail\nc = 3'), 'a=1;b=2;c=3');
      expect(
        minifyJs(
          'a = 1; /* c */ b = 2;\n// tail\nc = 3',
          removeComments: false,
        ),
        'a=1;/* c */b=2;// tail\nc=3',
      );
      expect(minifyJs('a = 1;\nb = 2;', oneLine: false), 'a=1;\nb=2;');
    });

    test('美化', () {
      expect(
        beautifyJs('function f(a){if(a>0){return a}else{return -a}}'),
        'function f(a) {\n'
        '  if (a > 0) {\n'
        '    return a\n'
        '  } else {\n'
        '    return -a\n'
        '  }\n'
        '}\n',
      );
      expect(
        beautifyJs('const o={a:1,b:[1,2]};'),
        'const o = {\n  a: 1,\n  b: [1, 2]\n};\n',
      );
      expect(
        beautifyJs('switch(x){case 1:f();break;default:g()}'),
        'switch (x) {\n'
        '  case 1:\n'
        '    f();\n'
        '    break;\n'
        '  default:\n'
        '    g()\n'
        '}\n',
      );
      expect(beautifyJs('a; // one\n\n\nb;'), 'a; // one\n\nb;\n');
      expect(
        beautifyJs('a; // one\n\n\nb;', blankLines: false),
        'a; // one\nb;\n',
      );
      expect(beautifyJs(''), '');
      expect(beautifyJs('   \n  '), '');
      expect(beautifyJs('const a=1;   \n\n'), 'const a = 1;\n');
      expect(
        beautifyJs('function f(){\nreturn\n1\n}'),
        'function f() {\n  return\n  1\n}\n',
      );
    });

    test('指纹比较忽略空白与注释', () {
      expect(
        jsSignature('const x = 1; // c\nfunction f(){return x}'),
        jsSignature('const x = 1;function f(){ return x }'),
      );
      expect(jsSignature('const x = 1;'), isNot(jsSignature('const x = 2;')));
      expect(
        jsSignature('a; // 1', keepComments: true),
        isNot(jsSignature('a;', keepComments: true)),
      );
      expect(jsSignature('a; // 1'), jsSignature('a;'));
    });
  });

  group('JavaScript 混淆与还原', () {
    test('词表打包形态与空输入', () {
      final packed = packJs('var a = 1;');
      expect(packed.startsWith('eval(function(m,d){'), isTrue);
      expect(packed.contains(".split('|')"), isTrue);
      expect(packed.endsWith("'))"), isTrue);
      expect(
        packJs(''),
        "eval(function(m,d){d=''.split('|');return m.replace(/\\d+/g,function(x){return d[+x]})}(''))",
      );
      final packedWords = packJs('a = a + a;');
      final dict = RegExp(r"d='([^']*)'\.split").firstMatch(packedWords);
      expect(dict?.group(1), 'a');
      expect(packedWords.contains("('0 = 0 + 0;'))"), isTrue);
      final packedUnicode = packJs("var s = '中文\\n' + \"引号\";");
      expect(RegExp(r'^[\x00-\x7f]*$').hasMatch(packedUnicode), isTrue);
      expect(packedUnicode.contains('\\u4e2d'), isTrue);
    });

    test('打包与逐层还原', () {
      const src = "function f(a){return a + 1}\nf('中文');";
      final res = unpackJs(packJs(src));
      expect(res.code, src);
      expect(res.kinds, ['packer']);
      final twice = unpackJs(packJs(packJs(src)));
      expect(twice.code, src);
      expect(twice.kinds.where((k) => k == 'packer').length, 2);
    });

    test('还原经典 packer 与其 unescape 变体', () {
      const packed =
          'eval(function(p,a,c,k,e,d){e=function(c){return(c<a?\'\':e(parseInt(c/a)))+((c=c%a)>35?String.fromCharCode(c+29):c.toString(36))};if(!\'\'.replace(/^/,String)){while(c--){d[e(c)]=k[c]||e(c)}k=[function(e){return d[e]}];e=function(){return\'\\\\w+\'};c=1};while(c--){if(k[c]){p=p.replace(new RegExp(\'\\\\b\'+e(c)+\'\\\\b\',\'g\'),k[c])}}return p}(\'0 1(2){3.4("5 " + 2);}1("6");\',36,7,\'function|hello|name|console|log|hi|world\'.split(\'|\'),0,{}))';
      final res = unpackJs(packed);
      expect(res.kinds, ['classic-packer']);
      expect(
        res.code,
        'function hello(name){console.log("hi " + name);}hello("world");',
      );

      const unescapePacker =
          'eval(function(p,a,c,k,e,d){e=function(c){return(c<a?\'\':e(parseInt(c/a)))+((c=c%a)>35?String.fromCharCode(c+29):c.toString(36))};if(!\'\'.replace(/^/,String)){while(c--){d[e(c)]=k[c]||e(c)}k=[function(e){return d[e]}];e=function(){return\'\\\\w+\'};c=1};while(c--){if(k[c]){p=p.replace(new RegExp(\'\\\\b\'+e(c)+\'\\\\b\',\'g\'),k[c])}}return p}(\'0(1);\',2,2,\'unescape|alert\'.split(\'|\'),0,{}))';
      final res2 = unpackJs(unescapePacker);
      expect(res2.kinds, ['classic-packer']);
      expect(res2.code, 'unescape(alert);');
    });

    test('还原 eval 包裹与字符串转义', () {
      expect(unpackJs("eval('var a = 1;')").code, 'var a = 1;');
      expect(unpackJs("eval('var a = 1;')").kinds, ['eval']);
      expect(unpackJs('new Function("var a = 1;")').code, 'var a = 1;');
      expect(unpackJs('window.eval(`var a = 1;`);').code, 'var a = 1;');
      expect(unpackJs("eval('var a = 1;' + more)").kinds, isEmpty);
      expect(unpackJs("var s = '\\u4e2d\\u6587';").code, "var s = '中文';");
      expect(unpackJs("var s = '\\u4e2d\\u6587';").kinds, ['escape']);
    });

    test('字符串转义加密', () {
      expect(
        escapeJsStrings("var s='ab中';", 'escape'),
        "var s='\\x61\\x62\\u4e2d';",
      );
      expect(
        escapeJsStrings("var s='中文\\n';", 'unicode'),
        "var s='\\u4e2d\\u6587\\n';",
      );
      expect(escapeJsStrings("var s='ab';", 'unicode'), "var s='ab';");
      final out = escapeJsStrings("'use strict';\nvar s = `中文`;", 'unicode');
      expect(out.contains("'use strict'"), isTrue);
      expect(out.contains('`中文`'), isTrue);
      final enc = escapeJsStrings("var s='中文';var t='abc';", 'escape');
      expect(decodeEscapes(enc), "var s='中文';var t='abc';");
      expect(decodeEscapes("var s='a\\u4e2d';"), "var s='a中';");
      expect(decodeEscapes('var s="中文";'), 'var s="中文";');
      const commentSrc = '// \\u4e2d\\u6587\nvar s = 1;';
      expect(decodeEscapes(commentSrc), commentSrc);
    });

    test('parseStringLiteral / quoteJsString / 括号工具', () {
      final lit = parseJsStringLiteral("'a\\u4e2d\\x41\\'b'");
      expect(lit?.value, "a中A'b");
      expect(lit?.end, 16);
      expect(parseJsStringLiteral('"a\\n\\t"')?.value, 'a\n\t');
      expect(parseJsStringLiteral("'\\u{1f600}'")?.value, '\u{1f600}');
      expect(parseJsStringLiteral('123'), isNull);
      expect(parseJsStringLiteral("'unterminated"), isNull);
      expect(quoteJsString("a'b"), "'a\\'b'");
      expect(quoteJsString('a"b', '"'), '"a\\"b"');
      expect(quoteJsString('a\\b\nc'), "'a\\\\b\\nc'");
      expect(quoteJsString('中文'), "'中文'");
      expect(matchBracket('f(a{', 1), -1);
      expect(matchBracket('f({a:1}, b)', 1), 10);
      expect(matchBracket(r'f(`x${ y }z`)', 1), 12);
      expect(matchBracket('f("(", 2)', 1), 8);
      expect(extractCallArgs("f('a',b,(c),'d')", 1), [
        "'a'",
        'b',
        '(c)',
        "'d'",
      ]);
      expect(extractCallArgs("f('a(b', 1)", 1), ["'a(b'", '1']);
      expect(extractCallArgs('x y', 0), isNull);
    });

    test('union 包装结果与未识别原样返回', () {
      final result = obfuscateJs("var s='中文';", mode: JsObfuscateMode.escape);
      expect(result.data, "var s='\\u4e2d\\u6587';");
      expect(result.signatureOk, isTrue);
      final de = deobfuscateJs(result.data);
      expect(de.changed, isTrue);
      expect(de.layers, 1);
      expect(de.kinds, [JsObfKind.escape]);
      expect(de.data, "var s='中文';");

      final unchanged = deobfuscateJs('var a = 1;\n');
      expect(unchanged.changed, isFalse);
      expect(unchanged.data, 'var a = 1;\n');
      expect(unpackJs('   ').code, '   ');
    });
  });

  group('XML 格式化', () {
    const mini =
        '<?xml version="1.0" encoding="UTF-8"?><config><app name="demo"><version>2.6.0</version><debug>false</debug><servers><server host="a.example.com" port="8080"/><server host="b.example.com" port="9090"/></servers></app></config>';

    test('嵌套缩进输出（含声明）', () {
      final out = formatXml(mini);
      expect(out, contains('<?xml version="1.0" encoding="UTF-8"?>'));
      expect(out, contains('\n<config>'));
      expect(out, contains('\n  <app name="demo">'));
      expect(out, contains('\n    <version>2.6.0</version>'));
      expect(
        out,
        contains('\n      <server host="a.example.com" port="8080"/>'),
      );
      expect(out, contains('\n  </app>'));
      expect(out, isNot(contains('\n\n\n')));
    });

    test('4 空格缩进', () {
      expect(
        formatXml('<r><a>1</a></r>', indentSize: 4),
        contains('\n    <a>1</a>'),
      );
    });

    test('保留注释 / CDATA / PI 且幂等', () {
      const input =
          '<?xml version="1.0"?>\n<r>\n  <!-- hi -->\n  <a>\n    <![CDATA[\nconst x = 1;\nif (a > b) {}\n]]>\n  </a>\n</r>';
      final out = formatXml(input);
      expect(out, contains('<!-- hi -->'));
      expect(out, contains('<![CDATA['));
      expect(out, contains('if (a > b) {}'));
      final once = formatXml(mini);
      expect(formatXml(once), once);
      expect(formatXml(''), '');
      expect(formatXml('   \n  '), '');
    });

    test('非法 XML 抛带行号错误', () {
      expect(
        () => formatXml('<a><b></a>'),
        throwsA(predicate((e) => '$e'.contains('交叉嵌套'))),
      );
      expect(
        () => formatXml('<a><b></b>'),
        throwsA(predicate((e) => '$e'.contains('未闭合'))),
      );
      expect(
        () => formatXml('</a>'),
        throwsA(predicate((e) => '$e'.contains('多余'))),
      );
      expect(
        () => formatXml('<a>'),
        throwsA(predicate((e) => '$e'.contains('未闭合'))),
      );
    });

    test('压缩', () {
      expect(
        minifyXml('<root>\n  <a> 1 </a>\n  <b> x &gt; y </b>\n</root>'),
        '<root><a>1</a><b>x &gt; y</b></root>',
      );
    });
  });

  group('HTML 格式化', () {
    test('嵌套 div 缩进', () {
      expect(
        formatHtml('<div><div><div>text</div></div></div>'),
        '<div>\n  <div>\n    <div>text</div>\n  </div>\n</div>\n',
      );
    });
    test('纯 inline 内容保持一行', () {
      expect(
        formatHtml('<p>hello <b>world</b></p>'),
        '<p>hello <b>world</b></p>\n',
      );
    });
    test('多行输入空白折叠', () {
      expect(formatHtml('<div>  a\n   b  </div>'), '<div>a b</div>\n');
    });
    test('ul/li 列表', () {
      expect(
        formatHtml('<ul><li>一</li><li>二<b>三</b></li></ul>'),
        '<ul>\n  <li>一</li>\n  <li>二<b>三</b></li>\n</ul>\n',
      );
    });
    test('块级之间的行内文本单独成行', () {
      expect(
        formatHtml('<body>前言<div>x</div>后记</body>'),
        '<body>\n  前言\n  <div>x</div>\n  后记\n</body>\n',
      );
    });
    test('script / pre / 注释 / DOCTYPE 保留', () {
      expect(
        formatHtml('<script>if (a < b && c > d) { x = a<b; }</script>'),
        '<script>if (a < b && c > d) { x = a<b; }</script>\n',
      );
      const pre = '<pre>line1\n  line2</pre>';
      expect(formatHtml('<div>$pre</div>'), '<div>\n  $pre\n</div>\n');
      expect(
        formatHtml('<!DOCTYPE html><html><!-- hi --></html>'),
        '<!DOCTYPE html>\n<html>\n  <!-- hi -->\n</html>\n',
      );
    });
    test('属性原文与自闭合 / head', () {
      expect(
        formatHtml('<input type="text" data-x=\'a > b\' disabled>'),
        '<input type="text" data-x=\'a > b\' disabled>\n',
      );
      expect(formatHtml('<img src="a.png"/>'), '<img src="a.png"/>\n');
      expect(
        formatHtml('<head><meta charset="utf-8"><title>标题</title></head>'),
        '<head>\n  <meta charset="utf-8">\n  <title>标题</title>\n</head>\n',
      );
      expect(formatHtml('<Div><P>x</P></Div>'), '<Div>\n  <P>x</P>\n</Div>\n');
    });
    test('4 空格缩进与幂等', () {
      expect(
        formatHtml('<div><div>a</div></div>', indentSize: 4),
        '<div>\n    <div>a</div>\n</div>\n',
      );
      const src =
          '<html><body><div class="a"><p>Hello <span>world</span>!</p></div><ul><li>1</li></ul></body></html>';
      final once = formatHtml(src);
      expect(formatHtml(once), once);
      expect(formatHtml(''), '');
    });
  });

  group('SQL 格式化', () {
    const src =
        'select id, name from users where age > 18 order by name desc limit 10 offset 5;';

    test('standard 风格', () {
      expect(
        formatSql(src),
        'SELECT\n'
        '  id,\n'
        '  name\n'
        'FROM\n'
        '  users\n'
        'WHERE\n'
        '  age > 18\n'
        'ORDER BY\n'
        '  name DESC\n'
        'LIMIT\n'
        '  10\n'
        'OFFSET\n'
        '  5;',
      );
    });

    test('tabularLeft / tabularRight 对齐', () {
      expect(
        formatSql(
          src,
          options: const SqlFormatOptions(
            indentStyle: SqlIndentStyle.tabularLeft,
          ),
        ),
        'SELECT    id,\n'
        '          name\n'
        'FROM      users\n'
        'WHERE     age > 18\n'
        'ORDER BY  name DESC\n'
        'LIMIT     10\n'
        'OFFSET    5;',
      );
      expect(
        formatSql(
          src,
          options: const SqlFormatOptions(
            indentStyle: SqlIndentStyle.tabularRight,
          ),
        ),
        '   SELECT id,\n'
        '          name\n'
        '     FROM users\n'
        '    WHERE age > 18\n'
        ' ORDER BY name DESC\n'
        '    LIMIT 10\n'
        '   OFFSET 5;',
      );
    });

    test('关键字大小写', () {
      expect(
        formatSql(
          'SELECT ID FROM T',
          options: const SqlFormatOptions(keywordCase: SqlKeywordCase.lower),
        ),
        'select\n  ID\nfrom\n  T',
      );
      expect(
        formatSql(
          'select id from T',
          options: const SqlFormatOptions(keywordCase: SqlKeywordCase.preserve),
        ),
        'select\n  id\nfrom\n  T',
      );
    });

    test('INSERT / JOIN / GROUP / UPDATE / DELETE / UNION', () {
      expect(
        formatSql("INSERT INTO users (id, name) VALUES (1, 'a'), (2, 'b');"),
        'INSERT INTO\n  users (id, name)\nVALUES\n  (1, \'a\'),\n  (2, \'b\');',
      );
      expect(
        formatSql(
          'SELECT u.id FROM users u LEFT OUTER JOIN orders o ON o.user_id = u.id INNER JOIN x ON x.id = y.id;',
        ),
        'SELECT\n'
        '  u.id\n'
        'FROM\n'
        '  users u\n'
        '  LEFT OUTER JOIN orders o ON o.user_id = u.id\n'
        '  INNER JOIN x ON x.id = y.id;',
      );
      expect(
        formatSql(
          'SELECT count(*) AS n FROM t GROUP BY a, b HAVING count(*) > 1 ORDER BY n LIMIT 5;',
        ),
        'SELECT\n'
        '  COUNT(*) AS n\n'
        'FROM\n'
        '  t\n'
        'GROUP BY\n'
        '  a,\n'
        '  b\n'
        'HAVING\n'
        '  COUNT(*) > 1\n'
        'ORDER BY\n'
        '  n\n'
        'LIMIT\n'
        '  5;',
      );
      expect(
        formatSql("UPDATE users SET name = 'x', age = 3 WHERE id = 1;"),
        "UPDATE users\nSET\n  name = 'x',\n  age = 3\nWHERE\n  id = 1;",
      );
      expect(
        formatSql('DELETE FROM users WHERE id = 1;'),
        'DELETE FROM users\nWHERE\n  id = 1;',
      );
      expect(
        formatSql('SELECT a FROM t1 UNION ALL SELECT b FROM t2;'),
        'SELECT\n  a\nFROM\n  t1\nUNION ALL\nSELECT\n  b\nFROM\n  t2;',
      );
    });

    test('空输入与字符串字面量保留', () {
      expect(formatSql('   '), '');
      expect(
        formatSql("SELECT 'a  b', \"c\" FROM t"),
        'SELECT\n  \'a  b\',\n  "c"\nFROM\n  t',
      );
    });
  });

  group('SVG 优化', () {
    const src =
        '<svg xmlns="http://www.w3.org/2000/svg"><!-- 注释 --><g id="x"><rect width="10" height="10" fill="red"/></g></svg>';

    test('压缩去注释去分组并变小', () {
      final r = optimizeSvg(src);
      expect(r.data.contains('注释'), isFalse);
      expect(r.data.contains('<g'), isFalse);
      expect(r.afterBytes, lessThan(r.beforeBytes));
      expect(
        () => optimizeSvg('<svg><rect', mode: SvgMode.min),
        throwsFormatException,
      );
    });
  });
}
