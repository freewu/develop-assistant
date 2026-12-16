import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('配置转换页：实时转换、错误提示与清空', (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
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

    await tester.enterText(find.byKey(const Key('tools-search')), '配置转换');
    await tester.pumpAndSettle();
    expect(find.text('配置转换'), findsWidgets);
    await tester.tap(find.text('配置转换').last);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('config-input')), findsOneWidget);
    expect(find.byKey(const Key('config-output')), findsOneWidget);

    String outputText() => tester
        .widget<TextField>(find.byKey(const Key('config-output')))
        .controller!
        .text;

    // 默认 JSON -> YAML。
    await tester.enterText(
      find.byKey(const Key('config-input')),
      '{"server":{"host":"127.0.0.1","port":8080}}',
    );
    await tester.pumpAndSettle();
    expect(outputText(), contains('server:'));
    expect(outputText(), contains('host: 127.0.0.1'));
    expect(find.byKey(const Key('config-error')), findsNothing);

    // 切换到 JSON 输出。
    await tester.tap(find.byKey(const Key('config-output-format-1')));
    await tester.pumpAndSettle();
    expect(outputText(), contains('"host": "127.0.0.1"'));

    // 切换到 TOML 输出。
    await tester.tap(find.byKey(const Key('config-output-format-4')));
    await tester.pumpAndSettle();
    expect(outputText(), contains('[server]'));
    expect(outputText(), contains('port = 8080'));

    // 非法 JSON 给出错误提示，输出清空。
    await tester.enterText(find.byKey(const Key('config-input')), '{bad');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('config-error')), findsOneWidget);
    expect(outputText(), '');

    // 清空输入后错误消失。
    await tester.tap(find.byKey(const Key('config-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('config-error')), findsNothing);
    expect(outputText(), '');
  });
}
