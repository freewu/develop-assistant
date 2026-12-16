import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 「手册」独立一级入口：卡片列表 → 单部手册的左右两栏阅读页。
void main() {
  Future<void> pumpHandbook(WidgetTester tester, {Size? size}) async {
    tester.view.physicalSize = size ?? const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      DevelopAssistantApp(
        settings: SettingsController(language: AppLanguage.zhHans),
      ),
    );
    await tester.pumpAndSettle();

    // 侧栏切到「手册」一级 tab。
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
  }

  testWidgets('手册页：列表卡片进入 PHP 阅读页，目录与搜索可切换文章', (tester) async {
    await pumpHandbook(tester);

    // 一级页是 Java / PHP / Python 三张卡片，而不是直接展开目录树。
    expect(find.byKey(const Key('handbook-title')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-java')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-php')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-python')), findsOneWidget);
    expect(find.byKey(const Key('handbook-tree-pane')), findsNothing);
    expect(find.byKey(const Key('handbook-content-pane')), findsNothing);

    await tester.tap(find.byKey(const Key('handbook-card-php')));
    await tester.pumpAndSettle();

    // 进入 PHP 后才是左树右文，且目录只包含当前手册的分区。
    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-content-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-back')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-10')), findsOneWidget);
    expect(find.byKey(const Key('handbook-page-php-default')), findsOneWidget);

    String articleTitle() => tester
        .widget<Text>(find.byKey(const Key('handbook-article-title')))
        .data!;
    expect(articleTitle(), 'PHP Tutorial');
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'PHP · PHP Tutorial',
    );

    // 点目录里的页面切换右侧正文。
    await tester.tap(find.byKey(const Key('handbook-page-php-syntax')));
    await tester.pumpAndSettle();
    expect(articleTitle(), 'PHP Syntax');

    // 手册内搜索：不会命中 PHP 之外的内容。
    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'Python Syntax',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-search-empty')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'PHP Variables',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-search-count')), findsOneWidget);
    expect(find.byKey(const Key('handbook-hit-php-variables')), findsOneWidget);

    await tester.tap(find.byKey(const Key('handbook-hit-php-variables')));
    await tester.pumpAndSettle();
    expect(articleTitle(), 'PHP Variables');
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'PHP · PHP Tutorial',
    );

    // 清空搜索恢复目录，再返回手册列表。
    await tester.tap(find.byKey(const Key('handbook-search-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-search-count')), findsNothing);
    expect(
      find.byKey(const Key('handbook-page-php-variables')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('handbook-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-card-java')), findsOneWidget);
    expect(find.byKey(const Key('handbook-tree-pane')), findsNothing);
  });

  testWidgets('窄屏阅读页用手册目录抽屉承载左侧树', (tester) async {
    await pumpHandbook(tester, size: const Size(420, 860));

    await tester.tap(find.byKey(const Key('handbook-card-python')));
    await tester.pumpAndSettle();

    // 窄屏下目录收进 Drawer，正文区仍占满宽度。
    expect(find.byKey(const Key('handbook-tree-pane')), findsNothing);
    expect(find.byKey(const Key('handbook-content-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-back')), findsOneWidget);

    await tester.tap(find.byKey(const Key('handbook-toc-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-18')), findsOneWidget);
    expect(find.byKey(const Key('handbook-search')), findsOneWidget);
  });
}
