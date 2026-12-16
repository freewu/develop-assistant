import 'package:develop_assistant/ui/tools/other/jsonl_convert/jsonl_convert.dart';
import 'package:flutter_test/flutter_test.dart';

String _errorCode(JsonlConvertException error) => error.code.name;

void main() {
  group('JSON → JSONL', () {
    test('数组逐条转成紧凑单行', () {
      const input = '[{"id":1,"tags":["a","b"]},{"id":2,"tags":[]}]';
      final result = jsonToJsonl(input);
      expect(result.count, 2);
      expect(result.single, isFalse);
      expect(result.text.split('\n'), [
        '{"id":1,"tags":["a","b"]}',
        '{"id":2,"tags":[]}',
      ]);
    });

    test('忽略 BOM 与首尾空白', () {
      const input = '\ufeff  [ {"a": 1} ] \n';
      final result = jsonToJsonl(input);
      expect(result.text, '{"a":1}');
      expect(result.count, 1);
    });

    test('非数组顶层值输出单行', () {
      final object = jsonToJsonl('{"a": 1, "b": 2}');
      expect(object.single, isTrue);
      expect(object.count, 1);
      expect(object.text, '{"a":1,"b":2}');

      final scalar = jsonToJsonl(' "hello" ');
      expect(scalar.single, isTrue);
      expect(scalar.text, '"hello"');

      final nul = jsonToJsonl('null');
      expect(nul.text, 'null');
      expect(nul.single, isTrue);
    });

    test('空数组报 emptyArray', () {
      expect(
        () => jsonToJsonl(' [ ] '),
        throwsA(
          isA<JsonlConvertException>().having(_errorCode, 'code', 'emptyArray'),
        ),
      );
    });

    test('空内容报 empty', () {
      expect(
        () => jsonToJsonl(' \n\t '),
        throwsA(
          isA<JsonlConvertException>().having(_errorCode, 'code', 'empty'),
        ),
      );
    });

    test('非法 JSON 报 jsonParse 并带详情', () {
      expect(
        () => jsonToJsonl('{bad'),
        throwsA(
          isA<JsonlConvertException>()
              .having(_errorCode, 'code', 'jsonParse')
              .having((e) => e.detail, 'detail', isNotEmpty),
        ),
      );
    });
  });

  group('JSONL → JSON', () {
    test('默认 2 空格缩进并保留记录顺序', () {
      final result = jsonlToJson('{"id":1}\r\n{"id":2}\n');
      expect(result.count, 2);
      expect(
        result.text,
        '[\n  {\n    "id": 1\n  },\n  {\n    "id": 2\n  }\n]\n',
      );
    });

    test('4 空格与 Tab 缩进', () {
      expect(
        jsonlToJson('{"a":1}', indent: JsonlIndent.four).text,
        '[\n    {\n        "a": 1\n    }\n]\n',
      );
      expect(
        jsonlToJson('{"a":1}', indent: JsonlIndent.tab).text,
        '[\n\t{\n\t\t"a": 1\n\t}\n]\n',
      );
    });

    test('兼容仅 CR 换行', () {
      final result = jsonlToJson('1\r2\r3');
      expect(result.count, 3);
      expect(result.text, '[\n  1,\n  2,\n  3\n]\n');
    });

    test('默认忽略空行，关闭后空行报 blankLine', () {
      final result = jsonlToJson('\n{"a":1}\n\n{"a":2}\n');
      expect(result.count, 2);
      expect(
        () => jsonlToJson('\n{"a":1}\n', skipBlank: false),
        throwsA(
          isA<JsonlConvertException>()
              .having(_errorCode, 'code', 'blankLine')
              .having((e) => e.line, 'line', 1),
        ),
      );
    });

    test('非法行报 lineParse 且带行号与详情', () {
      expect(
        () => jsonlToJson('{"a":1}\n{bad}\n'),
        throwsA(
          isA<JsonlConvertException>()
              .having(_errorCode, 'code', 'lineParse')
              .having((e) => e.line, 'line', 2)
              .having((e) => e.detail, 'detail', isNotEmpty),
        ),
      );
    });

    test('整段 JSON 数组报 jsonArrayInput', () {
      expect(
        () => jsonlToJson('[\n  {"a": 1},\n  {"a": 2}\n]'),
        throwsA(
          isA<JsonlConvertException>().having(
            _errorCode,
            'code',
            'jsonArrayInput',
          ),
        ),
      );
    });

    test('空内容报 empty，只有空行也报 empty', () {
      expect(
        () => jsonlToJson('  \n '),
        throwsA(
          isA<JsonlConvertException>().having(_errorCode, 'code', 'empty'),
        ),
      );
    });

    test('每行允许任意 JSON 值', () {
      final result = jsonlToJson('"x"\n123\ntrue\nnull\n[1,2]');
      expect(result.count, 5);
      expect(result.text, contains('"x"'));
      expect(result.text, contains('null'));
    });
  });

  group('detectJsonlInput 识别', () {
    test('空内容', () {
      expect(detectJsonlInput('  ').kind, JsonlInputKind.empty);
    });

    test('JSON 数组与对象', () {
      final array = detectJsonlInput('[1,2,3]');
      expect(array.kind, JsonlInputKind.json);
      expect(array.isArray, isTrue);
      expect(array.count, 3);

      final object = detectJsonlInput('{"a":1}');
      expect(object.kind, JsonlInputKind.json);
      expect(object.isArray, isFalse);
      expect(object.count, 1);
    });

    test('多行 JSONL', () {
      final info = detectJsonlInput('{"a":1}\n\n{"a":2}');
      expect(info.kind, JsonlInputKind.jsonl);
      expect(info.count, 2);
    });

    test('无法识别', () {
      expect(
        detectJsonlInput('{"a":1}\nnot json').kind,
        JsonlInputKind.invalid,
      );
    });
  });

  test('往返转换保持数据一致', () {
    const json = '[{"id":1,"name":"a"},{"id":2,"tags":["x","y"]}]';
    final jsonl = jsonToJsonl(json);
    final back = jsonlToJson(jsonl.text);
    expect(back.count, 2);
    expect(back.text, contains('"name": "a"'));
    expect(back.text, contains('"tags": ['));
  });
}
