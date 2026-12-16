import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:develop_assistant/ui/handbook/handbook_language_icon.dart';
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

  Finder codeBlockFinder() => find.byWidgetPredicate(
    (w) =>
        w is SelectableText &&
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('handbook-code-'),
  );

  testWidgets('手册页：列表卡片进入 PHP 阅读页，目录与搜索可切换文章', (tester) async {
    await pumpHandbook(tester);

    // 一级页是 Java / PHP / Python / C++ 四张卡片，而不是直接展开目录树。
    expect(find.byKey(const Key('handbook-title')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-java')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-php')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-python')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-cpp')), findsOneWidget);
    // 每张语言卡片都使用对应语言的品牌图标（Java / PHP / Python / C++）。
    for (final entry in const {
      'java': 'assets/handbook/java.png',
      'php': 'assets/handbook/php.png',
      'python': 'assets/handbook/python.png',
      'cpp': 'assets/handbook/cpp.png',
    }.entries) {
      final card = find.byKey(Key('handbook-card-${entry.key}'));
      final iconFinder = find.descendant(
        of: card,
        matching: find.byType(HandbookLanguageIcon),
      );
      expect(iconFinder, findsOneWidget);
      expect(
        tester.widget<HandbookLanguageIcon>(iconFinder).assetPath,
        entry.value,
      );
      final imageFinder = find.descendant(
        of: card,
        matching: find.byType(Image),
      );
      expect(imageFinder, findsOneWidget);
      expect(
        (tester.widget<Image>(imageFinder).image as AssetImage).assetName,
        entry.value,
      );
    }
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

    // 代码块做了语法高亮：同一个块里出现多种颜色的 span。
    final code = tester.widget<SelectableText>(codeBlockFinder().first);
    final spans = code.textSpan!.children!.cast<TextSpan>();
    expect(spans.length, greaterThan(1));
    final colors = {for (final span in spans) span.style?.color}..remove(null);
    expect(colors.length, greaterThan(1));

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

  testWidgets('手册页：C++ 手册可打开，目录与代码高亮正常', (tester) async {
    await pumpHandbook(tester);

    await tester.tap(find.byKey(const Key('handbook-card-cpp')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-32')), findsOneWidget);
    expect(find.byKey(const Key('handbook-page-cpp-default')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'C++ Tutorial',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'C++ · C++ Tutorial',
    );
    final code = tester.widget<SelectableText>(codeBlockFinder().first);
    final spans = code.textSpan!.children!.cast<TextSpan>();
    expect(spans.length, greaterThan(1));
  });
}
