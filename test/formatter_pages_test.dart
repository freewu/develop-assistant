import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpTools(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    DevelopAssistantApp(
      settings: SettingsController(language: AppLanguage.zhHans),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('工具'));
  await tester.pumpAndSettle();
}

Future<void> _openTool(WidgetTester tester, String name) async {
  await tester.enterText(find.byKey(const Key('tools-search')), name);
  await tester.pumpAndSettle();
  expect(find.text(name), findsWidgets);
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

String _outputText(WidgetTester tester) {
  final finder = find.descendant(
    of: find.byKey(const Key('formatter-output')),
    matching: find.byType(EditableText),
  );
  return tester.widget<EditableText>(finder).controller.text;
}

void main() {
  testWidgets('格式化分类包含 7 个工具并可按名称搜索', (tester) async {
    await _pumpTools(tester);

    for (final name in [
      'JSON 格式化',
      'JSON5 格式化',
      'JS 格式化',
      'SQL 格式化',
      'XML 格式化',
      'HTML 格式化',
      'SVG 格式化',
    ]) {
      await tester.enterText(find.byKey(const Key('tools-search')), name);
      await tester.pumpAndSettle();
      expect(find.text(name), findsWidgets);
    }
  });

  testWidgets('JSON 格式化：美化、错误提示与清空', (tester) async {
    await _pumpTools(tester);
    await _openTool(tester, 'JSON 格式化');

    expect(find.byKey(const Key('formatter-input')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('formatter-input')),
      '{"name":"magic","tags":["a","b"]}',
    );
    await tester.tap(find.byKey(const Key('json-pretty')));
    await tester.pumpAndSettle();
    expect(
      _outputText(tester),
      '{\n'
      '  "name": "magic",\n'
      '  "tags": [\n'
      '    "a",\n'
      '    "b"\n'
      '  ]\n'
      '}',
    );

    await tester.tap(find.byKey(const Key('json-compact')));
    await tester.pumpAndSettle();
    expect(_outputText(tester), '{"name":"magic","tags":["a","b"]}');

    await tester.enterText(find.byKey(const Key('formatter-input')), '{a:1}');
    await tester.tap(find.byKey(const Key('json-pretty')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('formatter-error')), findsOneWidget);

    await tester.tap(find.byKey(const Key('formatter-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('formatter-error')), findsNothing);
    expect(_outputText(tester), isEmpty);
  });

  testWidgets('JS 格式化：压缩、混淆与还原', (tester) async {
    await _pumpTools(tester);
    await _openTool(tester, 'JS 格式化');

    await tester.enterText(
      find.byKey(const Key('formatter-input')),
      'function add(a, b) { return a + b; }',
    );
    await tester.tap(find.byKey(const Key('js-minify')));
    await tester.pumpAndSettle();
    expect(_outputText(tester), 'function add(a,b){return a+b;}');

    await tester.tap(find.byKey(const Key('js-obfuscate')));
    await tester.pumpAndSettle();
    expect(_outputText(tester), startsWith('eval(function(m,d){'));
    expect(find.byKey(const Key('formatter-note')), findsOneWidget);

    await tester.tap(find.byKey(const Key('js-deobfuscate')));
    await tester.pumpAndSettle();
    expect(_outputText(tester), 'function add(a, b) { return a + b; }');
  });

  testWidgets('SQL / HTML / SVG 页面端到端可用', (tester) async {
    await _pumpTools(tester);
    await _openTool(tester, 'SQL 格式化');
    await tester.enterText(
      find.byKey(const Key('formatter-input')),
      'select id from users',
    );
    await tester.tap(find.byKey(const Key('sql-format')));
    await tester.pumpAndSettle();
    expect(_outputText(tester), 'SELECT\n  id\nFROM\n  users');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openTool(tester, 'HTML 格式化');
    await tester.enterText(
      find.byKey(const Key('formatter-input')),
      '<div><p>hi</p></div>',
    );
    await tester.tap(find.byKey(const Key('html-format')));
    await tester.pumpAndSettle();
    expect(_outputText(tester), '<div>\n  <p>hi</p>\n</div>\n');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openTool(tester, 'SVG 格式化');
    await tester.enterText(
      find.byKey(const Key('formatter-input')),
      '<svg xmlns="http://www.w3.org/2000/svg"><!-- c --><rect width="10" height="10"/></svg>',
    );
    await tester.tap(find.byKey(const Key('svg-minify')));
    await tester.pumpAndSettle();
    expect(
      _outputText(tester),
      '<svg xmlns="http://www.w3.org/2000/svg"><rect width="10" height="10"/></svg>',
    );
    expect(find.byKey(const Key('formatter-note')), findsOneWidget);
  });
}
