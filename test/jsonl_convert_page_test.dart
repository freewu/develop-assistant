import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('JSONL 转换页：双向转换、自动方向、忽略空行与清空', (tester) async {
    tester.view.physicalSize = const Size(1280, 1100);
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
    await tester.enterText(find.byKey(const Key('tools-search')), 'JSONL');
    await tester.pumpAndSettle();
    await tester.tap(find.text('JSONL 转换').last);
    await tester.pumpAndSettle();

    String jsonText() => tester
        .widget<TextField>(find.byKey(const Key('jsonl-json-input')))
        .controller!
        .text;
    String jsonlText() => tester
        .widget<TextField>(find.byKey(const Key('jsonl-jsonl-input')))
        .controller!
        .text;

    // 载入示例并转换。
    await tester.tap(find.byKey(const Key('jsonl-sample')));
    await tester.pumpAndSettle();
    expect(jsonText(), contains('"张三"'));
    expect(jsonlText().split('\n'), hasLength(3));
    expect(
      tester.widget<Text>(find.byKey(const Key('jsonl-stat'))).data,
      '已转换 3 条记录 (JSON → JSONL)',
    );
    expect(find.byKey(const Key('jsonl-error')), findsNothing);

    // JSONL 框加空行：默认忽略空行，转回 JSON 成功。
    await tester.enterText(
      find.byKey(const Key('jsonl-jsonl-input')),
      '{"id":1}\n\n{"id":2}\n',
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('jsonl-jsonl-hint'))).data,
      '识别到: JSONL (2 行)',
    );
    await tester.tap(find.byKey(const Key('jsonl-to-json')));
    await tester.pumpAndSettle();
    expect(jsonText(), contains('"id": 2'));
    expect(
      tester.widget<Text>(find.byKey(const Key('jsonl-stat'))).data,
      '已转换 2 条记录 (JSONL → JSON)',
    );

    // 关闭忽略空行后再转换：空行报错并带行号。
    await tester.tap(find.byKey(const Key('jsonl-skip-blank')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jsonl-to-json')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('jsonl-error')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('jsonl-error'))).data,
      contains('第 2 行'),
    );
    expect(find.byKey(const Key('jsonl-stat')), findsNothing);

    // 在 JSON 框粘贴 JSONL 后点「JSON → JSONL」：自动改为 JSONL → JSON。
    await tester.tap(find.byKey(const Key('jsonl-skip-blank')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('jsonl-json-input')),
      '{"id":7}\n{"id":8}',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jsonl-to-jsonl')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('jsonl-notice')), findsOneWidget);
    expect(jsonText(), contains('"id": 8'));
    expect(
      tester.widget<Text>(find.byKey(const Key('jsonl-stat'))).data,
      '已转换 2 条记录 (JSONL → JSON)',
    );

    // 非法 JSON 给出解析错误。
    await tester.enterText(find.byKey(const Key('jsonl-json-input')), '{bad');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jsonl-to-jsonl')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('jsonl-error')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('jsonl-error'))).data,
      contains('JSON 解析失败'),
    );

    // 清空两个框与提示。
    await tester.tap(find.byKey(const Key('jsonl-clear')));
    await tester.pumpAndSettle();
    expect(jsonText(), '');
    expect(jsonlText(), '');
    expect(find.byKey(const Key('jsonl-error')), findsNothing);
    expect(find.byKey(const Key('jsonl-stat')), findsNothing);
  });
}
