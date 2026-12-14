import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 工具页的端到端冒烟测试：卡片列表 → 搜索 → 打开工具 → 编解码。
void main() {
  Future<void> pumpTools(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      DevelopAssistantApp(
        settings: SettingsController(language: AppLanguage.zhHans),
      ),
    );
    await tester.pumpAndSettle();

    // 侧栏切到「工具」tab。
    await tester.tap(find.text('工具'));
    await tester.pumpAndSettle();
  }

  testWidgets('工具页列出编解码工具并能搜索', (tester) async {
    await pumpTools(tester);

    expect(find.byKey(const Key('tools-search')), findsOneWidget);
    expect(find.text('Base64 编解码'), findsOneWidget);
    expect(find.text('摩斯电码'), findsOneWidget);
    expect(find.byKey(const Key('tools-empty')), findsNothing);

    // 搜索框按名称过滤。
    await tester.enterText(find.byKey(const Key('tools-search')), 'morse');
    await tester.pumpAndSettle();
    expect(find.text('Morse code'), findsNothing); // 中文界面下名称是「摩斯电码」
    await tester.enterText(find.byKey(const Key('tools-search')), '摩斯');
    await tester.pumpAndSettle();
    expect(find.text('摩斯电码'), findsOneWidget);
    expect(find.text('Base64 编解码'), findsNothing);

    // 搜不到时给空态提示。
    await tester.enterText(find.byKey(const Key('tools-search')), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tools-search-empty')), findsOneWidget);
  });

  testWidgets('打开 Base64 工具：编码 / 解码 / 复制', (tester) async {
    await pumpTools(tester);

    await tester.tap(find.text('Base64 编解码'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('codec-input')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('codec-input')), 'hello');
    await tester.tap(find.byKey(const Key('codec-forward')));
    await tester.pumpAndSettle();
    expect(find.text('aGVsbG8='), findsOneWidget);

    // 反方向：把结果框的内容解码回输入框。
    await tester.enterText(find.byKey(const Key('codec-output')), 'aGVsbG8=');
    await tester.tap(find.byKey(const Key('codec-backward')));
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsOneWidget);

    // 清空两侧。
    await tester.tap(find.byKey(const Key('codec-clear')));
    await tester.pumpAndSettle();
    expect(find.text('aGVsbG8='), findsNothing);
  });

  testWidgets('空输入与非法输入都会给错误提示', (tester) async {
    await pumpTools(tester);

    await tester.tap(find.text('Base58 编解码'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('codec-forward')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('codec-error')), findsOneWidget);

    // Base58 字母表里没有 0 / O / I / l。
    await tester.enterText(find.byKey(const Key('codec-output')), '0OIl');
    await tester.tap(find.byKey(const Key('codec-backward')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('codec-error')), findsOneWidget);
  });

  testWidgets('JWT 工具解析 token 显示三段内容', (tester) async {
    await pumpTools(tester);

    await tester.tap(find.text('JWT 解析'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('jwt-input')),
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'
      '.eyJzdWIiOiIxIiwibmFtZSI6IuW8oOS4iSIsImV4cCI6MTcwMDAwMDAwMH0'
      '.c2ln',
    );
    await tester.tap(find.byKey(const Key('jwt-decode')));
    await tester.pumpAndSettle();

    expect(find.text('Header'), findsOneWidget);
    expect(find.text('Payload'), findsOneWidget);
    expect(find.text('Signature'), findsOneWidget);
    expect(find.textContaining('HS256'), findsWidgets);
    expect(find.textContaining('张三'), findsWidgets);
    expect(find.byKey(const Key('jwt-error')), findsNothing);
  });

  testWidgets('工具页按分类分组，下拉筛选与右侧计数同步', (tester) async {
    await pumpTools(tester);

    // 分类分组标题带数量，工具栏右侧是过滤后的总数。
    expect(find.text('编解码'), findsWidgets);
    expect(find.text('( 13 )'), findsOneWidget);
    expect(find.byKey(const Key('tools-count')), findsOneWidget);
    expect(
      (tester.widget<Text>(find.byKey(const Key('tools-count')))).data,
      '13 个应用',
    );

    // 分类名也参与搜索：输入「编解码」仍应列出全部工具。
    await tester.enterText(find.byKey(const Key('tools-search')), '编解码');
    await tester.pumpAndSettle();
    expect(find.text('Base64 编解码'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tools-search-clear')));
    await tester.pumpAndSettle();

    // 下拉里只列出有工具的分类（加解密还没迁入，不出现），选中后仍列出全部。
    await tester.tap(find.byKey(const Key('tools-category')));
    await tester.pumpAndSettle();
    expect(find.text('全部分类'), findsWidgets);
    expect(find.text('加解密'), findsNothing);
    await tester.tap(find.text('编解码').last);
    await tester.pumpAndSettle();
    expect(find.text('Base64 编解码'), findsOneWidget);
    expect(
      (tester.widget<Text>(find.byKey(const Key('tools-count')))).data,
      '13 个应用',
    );
  });
}
