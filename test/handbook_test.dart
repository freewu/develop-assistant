import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 「手册」独立一级入口：左侧树形目录 / 搜索，右侧文章内容的联动。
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

  testWidgets('手册页左右两栏：树形目录与搜索都能切换右侧文章', (tester) async {
    await pumpHandbook(tester);

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-content-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-book-java')), findsOneWidget);

    String articleTitle() => tester
        .widget<Text>(find.byKey(const Key('handbook-article-title')))
        .data!;
    expect(articleTitle(), 'Java Tutorial');

    // 收起 Java，展开 PHP 并打开「PHP Tutorial」章节下的第一篇文章。
    await tester.tap(find.byKey(const Key('handbook-book-java')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('handbook-book-php')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-section-10')), findsOneWidget);

    await tester.tap(find.byKey(const Key('handbook-section-10')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-page-php-syntax')), findsOneWidget);

    await tester.tap(find.byKey(const Key('handbook-page-php-syntax')));
    await tester.pumpAndSettle();
    expect(articleTitle(), 'PHP Syntax');
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'PHP · PHP Tutorial',
    );

    // 收起 PHP 的第一个章节，避免大量页面把后面的树顶到视口外。
    await tester.tap(find.byKey(const Key('handbook-section-10')));
    await tester.pumpAndSettle();

    // 左侧全局搜索：命中列表替换树，点击结果切换右侧正文。
    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'Python Syntax',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-search-count')), findsOneWidget);
    expect(find.byKey(const Key('handbook-hit-python-syntax')), findsOneWidget);

    await tester.tap(find.byKey(const Key('handbook-hit-python-syntax')));
    await tester.pumpAndSettle();
    expect(articleTitle(), 'Python Syntax');
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Python · Python Tutorial',
    );

    // 清空搜索后恢复树，并自动展开当前文章所在的手册与章节。
    await tester.tap(find.byKey(const Key('handbook-search-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-search-count')), findsNothing);
    expect(
      find.byKey(const Key('handbook-page-python-syntax')),
      findsOneWidget,
    );
  });

  testWidgets('窄屏用手册目录抽屉承载左侧树', (tester) async {
    await pumpHandbook(tester, size: const Size(420, 860));

    // 窄屏下树收进 Drawer，正文区仍占满宽度。
    expect(find.byKey(const Key('handbook-tree-pane')), findsNothing);
    expect(find.byKey(const Key('handbook-content-pane')), findsOneWidget);

    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-book-java')), findsOneWidget);
  });
}
