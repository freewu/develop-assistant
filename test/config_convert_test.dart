import 'package:develop_assistant/ui/tools/other/config_convert/config_convert.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('xmlToJson 解析', () {
    test('简单嵌套', () {
      expect(xmlToJson('<a><b>1</b></a>'), {
        'a': {'b': '1'},
      });
    });

    test('属性 -> @_ 前缀, 文本 -> #text', () {
      expect(xmlToJson('<r><a id="1">x</a></r>'), {
        'r': {
          'a': {'#text': 'x', '@_id': '1'},
        },
      });
    });

    test('重复子元素自动成数组', () {
      expect(xmlToJson('<r><i>1</i><i>2</i></r>'), {
        'r': {
          'i': ['1', '2'],
        },
      });
    });

    test('注释被忽略, 换行空白不影响结构', () {
      const xml = '<a>\n  <!-- 注释 -->\n  <b>1</b>\n  <!-- 跨\n行 -->\n</a>';
      expect(xmlToJson(xml), {
        'a': {'b': '1'},
      });
    });

    test('自闭合空元素 -> 空字符串', () {
      expect(xmlToJson('<r><e/></r>'), {
        'r': {'e': ''},
      });
    });

    test('数字保持字符串 (配置值语义)', () {
      expect(xmlToJson('<c><port>8080</port><ratio>0.5</ratio></c>'), {
        'c': {'port': '8080', 'ratio': '0.5'},
      });
    });

    test('空/纯注释输入 -> {}', () {
      expect(xmlToJson(''), <String, Object?>{});
      expect(xmlToJson('  <!-- only -->  '), <String, Object?>{});
    });
  });

  group('jsonToXml 序列化', () {
    test('单键对象生成单根 XML', () {
      final out = jsonToXml({
        'a': {'b': '1'},
      });
      expect(out, contains('<a>'));
      expect(out, contains('<b>1</b>'));
      expect(out, contains('</a>'));
    });

    test('属性对象 -> 属性 + 文本', () {
      final out = jsonToXml({
        'r': {
          'a': {'@_id': '1', '#text': 'x'},
        },
      });
      expect(out, contains('<a id="1">x</a>'));
    });

    test('数组 -> 重复元素', () {
      final out = jsonToXml({
        'r': {
          'i': ['1', '2'],
        },
      });
      expect(out, contains('<i>1</i>'));
      expect(out, contains('<i>2</i>'));
    });

    test('多键对象自动包一层 <root> (XML 单根约束)', () {
      final out = jsonToXml({'a': '1', 'b': '2'});
      expect(out, contains('<root>'));
      expect(out, contains('<a>1</a>'));
      expect(out, contains('<b>2</b>'));
      expect(out, contains('</root>'));
    });

    test('数组根也包 <root>', () {
      final out = jsonToXml([
        {'a': '1'},
        {'a': '2'},
      ]);
      expect(out, contains('<root>'));
      expect(out, contains('<a>1</a>'));
      expect(out, contains('<a>2</a>'));
    });

    test('空字符串值 -> 自闭合', () {
      expect(
        jsonToXml({
          'r': {'e': ''},
        }),
        contains('<e/>'),
      );
    });

    test('特殊字符自动转义', () {
      expect(
        jsonToXml({
          'r': {'a': '&<>'},
        }),
        contains('&amp;&lt;&gt;'),
      );
    });
  });

  group('xml 与其它格式互通', () {
    test('yaml -> json -> xml 链路', () {
      final obj = yamlToJson('server:\n  host: 127.0.0.1\n  port: 8080\n');
      final xml = jsonToXml(obj);
      expect(xml, contains('<server>'));
      expect(xml, contains('<port>8080</port>'));
      expect(xmlToJson(xml), {
        'server': {'host': '127.0.0.1', 'port': '8080'},
      });
    });

    test('ini -> json -> xml 链路', () {
      final obj = iniToJson('[db]\nhost=localhost\nport=3306\n');
      final xml = jsonToXml(obj);
      expect(xml, contains('<db>'));
      expect(xmlToJson(xml), {
        'db': {'host': 'localhost', 'port': '3306'},
      });
    });
  });

  group('guessConfigFormat 扩展名识别', () {
    test('常见配置扩展名', () {
      expect(guessConfigFormat('a.xml'), ConfigFormat.xml);
      expect(guessConfigFormat('a.ini'), ConfigFormat.ini);
      expect(guessConfigFormat('a.conf'), ConfigFormat.ini);
      expect(guessConfigFormat('a.json'), ConfigFormat.json);
      expect(guessConfigFormat('a.json5'), ConfigFormat.json);
      expect(guessConfigFormat('a.yaml'), ConfigFormat.yaml);
      expect(guessConfigFormat('a.yml'), ConfigFormat.yaml);
      expect(guessConfigFormat('a.toml'), ConfigFormat.toml);
      expect(guessConfigFormat('a.properties'), ConfigFormat.properties);
      expect(guessConfigFormat('a.props'), ConfigFormat.properties);
    });

    test('未知/无扩展名 -> null', () {
      expect(guessConfigFormat('a.txt'), isNull);
      expect(guessConfigFormat('noext'), isNull);
      expect(guessConfigFormat(''), isNull);
    });
  });

  group('YAML / TOML / INI / Properties 互转', () {
    test('YAML 序列化保留类型与嵌套', () {
      final yaml = jsonToYaml({
        'server': {'host': '127.0.0.1', 'port': 8080},
        'enabled': true,
        'tags': ['a', '1'],
        'empty': '',
      });
      expect(yaml, contains('server:'));
      expect(yaml, contains('  host: 127.0.0.1'));
      expect(yaml, contains('  port: 8080'));
      expect(yaml, contains('enabled: true'));
      expect(yaml, contains('- a'));
      expect(yaml, contains('"1"'));
      final parsed = yamlToJson(yaml) as Map<String, Object?>;
      expect((parsed['server'] as Map)['port'], 8080);
      expect(parsed['enabled'], true);
      expect(parsed['tags'], ['a', '1']);
    });

    test('TOML 解析表格 / 数组 / 内联表 / 点键', () {
      const input = '''
# comment
title = "demo"
enabled = true
port = 8080
ratio = 1.5
tags = ["a", "b",]
owner = { name = "Tom", age = 3 }

[server]
host = '127.0.0.1'
port = 8080

[[users]]
name = "A"

[[users]]
name = "B"
''';
      final obj = tomlToJson(input);
      expect(obj['title'], 'demo');
      expect(obj['enabled'], true);
      expect(obj['port'], 8080);
      expect(obj['ratio'], 1.5);
      expect(obj['tags'], ['a', 'b']);
      expect(obj['owner'], {'name': 'Tom', 'age': 3});
      expect(obj['server'], {'host': '127.0.0.1', 'port': 8080});
      expect(obj['users'], [
        {'name': 'A'},
        {'name': 'B'},
      ]);
    });

    test('TOML 序列化后能解析回来', () {
      final data = {
        'title': 'demo',
        'enabled': true,
        'port': 8080,
        'list': [1, 2],
        'server': {'host': '127.0.0.1', 'port': 8080},
        'users': [
          {'name': 'A'},
          {'name': 'B'},
        ],
      };
      final toml = jsonToToml(data);
      expect(toml, contains('title = "demo"'));
      expect(toml, contains('[server]'));
      expect(toml, contains('[[users]]'));
      final parsed = tomlToJson(toml);
      expect(parsed['title'], 'demo');
      expect(parsed['enabled'], true);
      expect(parsed['port'], 8080);
      expect(parsed['list'], [1, 2]);
      expect(parsed['server'], {'host': '127.0.0.1', 'port': 8080});
      expect(parsed['users'], [
        {'name': 'A'},
        {'name': 'B'},
      ]);
    });

    test('INI 解析类型 / 列表与嵌套分区', () {
      const input = '''
top = hello
num = 3306
flag = true
quoted = "hello world"

[db]
host = localhost
port = 3306
values[] = 1
values[] = 2

[db.pool]
size = 5
''';
      final obj = iniToJson(input);
      expect(obj['top'], 'hello');
      expect(obj['num'], 3306);
      expect(obj['flag'], true);
      expect(obj['quoted'], 'hello world');
      expect((obj['db'] as Map)['host'], 'localhost');
      expect((obj['db'] as Map)['values'], [1, 2]);
      expect(((obj['db'] as Map)['pool'] as Map)['size'], 5);
    });

    test('INI 序列化会引用含空格字符串并保留嵌套分区', () {
      final text = jsonToIni({
        'name': 'demo app',
        'db': {'host': 'localhost', 'port': 3306},
      });
      expect(text, contains('name="demo app"'));
      expect(text, contains('[db]'));
      expect(text, contains('host=localhost'));
      expect(text, contains('port=3306'));
      final parsed = iniToJson(text);
      expect(parsed['name'], 'demo app');
      expect((parsed['db'] as Map)['port'], 3306);
    });

    test('Properties 解析点键嵌套与转义', () {
      final obj = propertiesToJson(r'''
# comment
app.name = demo
app.port=8080
app.desc=hello\nworld
''');
      expect(obj['app'], {
        'name': 'demo',
        'port': '8080',
        'desc': 'hello\nworld',
      });
    });

    test('Properties 序列化嵌套并往返', () {
      final text = jsonToProperties({
        'app': {'name': 'demo', 'port': 8080, 'flag': true},
        'list': ['a', 'b'],
      });
      expect(text, contains('app.name = demo'));
      expect(text, contains('app.port = 8080'));
      expect(text, contains('list.0 = a'));
      final parsed = propertiesToJson(text);
      expect((parsed['app'] as Map)['port'], '8080');
      expect((parsed['app'] as Map)['flag'], 'true');
      expect(parsed['list'], {'0': 'a', '1': 'b'});
    });
  });

  group('convertConfigText 统一转换', () {
    test('空输入 / 空对象 -> 空结果无错误', () {
      expect(
        convertConfigText('  ', ConfigFormat.json, ConfigFormat.yaml).output,
        '',
      );
      expect(
        convertConfigText('{}', ConfigFormat.json, ConfigFormat.yaml).output,
        '',
      );
      expect(
        convertConfigText('{}', ConfigFormat.json, ConfigFormat.yaml).hasError,
        isFalse,
      );
    });

    test('解析错误带 parseError 标记', () {
      final result = convertConfigText(
        '{bad',
        ConfigFormat.json,
        ConfigFormat.yaml,
      );
      expect(result.hasError, isTrue);
      expect(result.parseError, isTrue);
      expect(result.output, '');
    });

    test('JSON -> YAML / TOML / INI / XML / Properties 全部可用', () {
      const json = '{"server":{"host":"127.0.0.1","port":8080}}';
      expect(
        convertConfigText(json, ConfigFormat.json, ConfigFormat.yaml).output,
        contains('server:'),
      );
      expect(
        convertConfigText(json, ConfigFormat.json, ConfigFormat.toml).output,
        contains('[server]'),
      );
      expect(
        convertConfigText(json, ConfigFormat.json, ConfigFormat.ini).output,
        contains('[server]'),
      );
      expect(
        convertConfigText(json, ConfigFormat.json, ConfigFormat.xml).output,
        contains('<host>127.0.0.1</host>'),
      );
      expect(
        convertConfigText(
          json,
          ConfigFormat.json,
          ConfigFormat.properties,
        ).output,
        contains('server.host = 127.0.0.1'),
      );
    });
  });
}
