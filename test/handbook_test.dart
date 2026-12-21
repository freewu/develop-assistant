import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/services/settings_store.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:develop_assistant/theme/app_theme.dart';
import 'package:develop_assistant/ui/handbook/handbook_language_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 「手册」独立一级入口：卡片列表 → 单部手册的左右两栏阅读页。
void main() {
  Future<void> pumpHandbook(
    WidgetTester tester, {
    Size? size,
    AppThemeMode themeMode = AppThemeMode.system,
    SettingsController? settings,
  }) async {
    tester.view.physicalSize = size ?? const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      DevelopAssistantApp(
        settings:
            settings ??
            SettingsController(
              language: AppLanguage.zhHans,
              themeMode: themeMode,
            ),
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

  testWidgets('深色模式下手册卡片图标保持白色前景', (tester) async {
    await pumpHandbook(tester, themeMode: AppThemeMode.dark);

    expect(AppColors.active.isDark, isTrue);
    final icon = tester.widget<Image>(
      find.descendant(
        of: find.byKey(const Key('handbook-card-java')),
        matching: find.byType(Image),
      ),
    );
    expect(icon.color, AppColors.onSwatchLight);
    expect(icon.color, isNot(AppColors.onPrimary));
  });

  testWidgets('手册页置顶：置顶项排在列表最前并保持目录顺序', (tester) async {
    final store = _MemoryStore();
    final controller = SettingsController(
      store: store,
      language: AppLanguage.zhHans,
    );
    await pumpHandbook(tester, settings: controller);

    expect(find.byKey(const Key('handbook-pinned')), findsNothing);

    // 先置顶靠后的 rust，再置顶靠前的 java；置顶区按目录顺序排列。
    await tester.tap(find.byKey(const Key('handbook-pin-rust')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-pinned')), findsOneWidget);
    expect(find.text('置顶手册'), findsOneWidget);
    expect(find.text('已置顶 1 / 3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('handbook-pin-java')));
    await tester.pumpAndSettle();
    expect(find.text('已置顶 2 / 3'), findsOneWidget);
    expect(controller.pinnedHandbooks, ['rust', 'java']);
    expect(store.values['pinned_handbooks'], '["rust","java"]');
    expect(
      tester.getTopLeft(find.byKey(const Key('handbook-card-java'))).dx,
      lessThan(
        tester.getTopLeft(find.byKey(const Key('handbook-card-rust'))).dx,
      ),
    );
    expect(
      tester.getSize(find.byKey(const Key('handbook-card-rust'))),
      const Size(168, 118),
    );
    expect(find.text('32 部手册 · 7356 篇文章'), findsOneWidget);
  });

  testWidgets('手册页：列表卡片进入 PHP 阅读页，目录与搜索可切换文章', (tester) async {
    await pumpHandbook(tester);

    // 一级页以卡片列表展示全部语言手册，而不是直接展开目录树。
    expect(find.byKey(const Key('handbook-title')), findsOneWidget);
    expect(find.text('32 部手册 · 7356 篇文章'), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-java')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-php')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-python')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-cpp')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-c')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-cs')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-go')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-rust')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-react')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-nodejs')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-vue')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-angular')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-html')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-css')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-js')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-typescript')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-kotlin')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-bash')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-swift')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-mongodb')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-postgresql')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-mysql')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-sqlite')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-dart')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-java8')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-java27')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-ruby')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-erlang')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-chrome')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-vscode')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-ebpf')), findsOneWidget);
    expect(find.byKey(const Key('handbook-card-just')), findsOneWidget);
    // 卡片尺寸对齐「工具」页的小卡片（168 × 118）。
    expect(
      tester.getSize(find.byKey(const Key('handbook-card-java'))),
      const Size(168, 118),
    );
    // 每张语言卡片都使用对应语言的品牌图标。
    for (final entry in const {
      'java': 'assets/handbook/java.png',
      'java8': 'assets/handbook/java.png',
      'java27': 'assets/handbook/java.png',
      'php': 'assets/handbook/php.png',
      'python': 'assets/handbook/python.png',
      'cpp': 'assets/handbook/cpp.png',
      'c': 'assets/handbook/c.png',
      'cs': 'assets/handbook/cs.png',
      'go': 'assets/handbook/go.png',
      'rust': 'assets/handbook/rust.png',
      'react': 'assets/handbook/react.png',
      'nodejs': 'assets/handbook/nodejs.png',
      'vue': 'assets/handbook/vue.png',
      'angular': 'assets/handbook/angular.png',
      'html': 'assets/handbook/html.png',
      'css': 'assets/handbook/css.png',
      'js': 'assets/handbook/js.png',
      'typescript': 'assets/handbook/typescript.png',
      'kotlin': 'assets/handbook/kotlin.png',
      'bash': 'assets/handbook/bash.png',
      'swift': 'assets/handbook/swift.png',
      'mongodb': 'assets/handbook/mongodb.png',
      'postgresql': 'assets/handbook/postgresql.png',
      'mysql': 'assets/handbook/mysql.png',
      'sqlite': 'assets/handbook/sqlite.png',
      'dart': 'assets/handbook/dart.png',
      'ruby': 'assets/handbook/ruby.png',
      'erlang': 'assets/handbook/erlang.png',
      'chrome': 'assets/handbook/chrome.png',
      'vscode': 'assets/handbook/vscode.png',
      'ebpf': 'assets/handbook/ebpf.png',
      'just': 'assets/handbook/just.png',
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

  testWidgets('手册页：C / C# / Go / Rust 手册可打开并高亮代码', (tester) async {
    await pumpHandbook(tester);

    const additions = [
      (slug: 'c', sectionId: 45, first: 'c-index', firstTitle: 'C Tutorial'),
      (slug: 'cs', sectionId: 58, first: 'cs-index', firstTitle: 'C# Tutorial'),
      (slug: 'go', sectionId: 67, first: 'go-index', firstTitle: 'Go Tutorial'),
      (
        slug: 'rust',
        sectionId: 68,
        first: 'rust-index',
        firstTitle: 'Rust Tutorial',
      ),
    ];

    for (final item in additions) {
      await tester.tap(find.byKey(Key('handbook-card-${item.slug}')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
      expect(
        find.byKey(Key('handbook-section-${item.sectionId}')),
        findsOneWidget,
      );
      expect(find.byKey(Key('handbook-page-${item.first}')), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('handbook-article-title')))
            .data,
        item.firstTitle,
      );

      await tester.tap(find.byKey(Key('handbook-page-${item.slug}-syntax')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const Key('handbook-article-title')))
            .data,
        endsWith('Syntax'),
      );

      final code = tester.widget<SelectableText>(codeBlockFinder().first);
      final spans = code.textSpan!.children!.cast<TextSpan>();
      expect(spans.length, greaterThan(1));
      final colors = {for (final span in spans) span.style?.color}
        ..remove(null);
      expect(colors.length, greaterThan(1));

      await tester.tap(find.byKey(const Key('handbook-back')));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('handbook-card-${item.slug}')), findsOneWidget);
    }
  });

  testWidgets('手册页：React 手册可打开并高亮 JSX 代码', (tester) async {
    await pumpHandbook(tester);

    await tester.tap(find.byKey(const Key('handbook-card-react')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-73')), findsOneWidget);
    expect(
      find.byKey(const Key('handbook-page-react-default')),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'React Tutorial',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'React · React Tutorial',
    );

    final jsxPage = find.byKey(const Key('handbook-page-react-jsx'));
    await tester.ensureVisible(jsxPage);
    await tester.tap(jsxPage);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'React JSX',
    );
    final code = tester.widget<SelectableText>(codeBlockFinder().first);
    final spans = code.textSpan!.children!.cast<TextSpan>();
    expect(spans.length, greaterThan(1));
    final colors = {for (final span in spans) span.style?.color}..remove(null);
    expect(colors.length, greaterThan(1));
  });

  testWidgets('手册页：Node.js / Vue / Angular 手册可打开并高亮代码', (tester) async {
    await pumpHandbook(tester);

    const additions = [
      (
        slug: 'nodejs',
        sectionId: 75,
        first: 'nodejs-default',
        firstTitle: 'Node.js Tutorial',
        breadcrumb: 'Node.js · Node.js Tutorial',
      ),
      (
        slug: 'vue',
        sectionId: 89,
        first: 'vue-index',
        firstTitle: 'Vue Tutorial',
        breadcrumb: 'Vue · Vue Tutorial',
      ),
      (
        slug: 'angular',
        sectionId: 93,
        first: 'angular-default',
        firstTitle: 'Angular Tutorial',
        breadcrumb: 'Angular · Angular Tutorial',
      ),
    ];

    for (final item in additions) {
      final card = find.byKey(Key('handbook-card-${item.slug}'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
      expect(
        find.byKey(Key('handbook-section-${item.sectionId}')),
        findsOneWidget,
      );
      expect(find.byKey(Key('handbook-page-${item.first}')), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('handbook-article-title')))
            .data,
        item.firstTitle,
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
        item.breadcrumb,
      );

      final codeBlocks = tester.widgetList<SelectableText>(codeBlockFinder());
      expect(codeBlocks, isNotEmpty);
      var highlighted = false;
      for (final code in codeBlocks) {
        final spans = code.textSpan!.children!.cast<TextSpan>();
        final colors = {for (final span in spans) span.style?.color}
          ..remove(null);
        if (spans.length > 1 && colors.length > 1) {
          highlighted = true;
          break;
        }
      }
      expect(highlighted, isTrue);

      await tester.tap(find.byKey(const Key('handbook-back')));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('handbook-card-${item.slug}')), findsOneWidget);
    }
  });

  testWidgets(
    '手册页：HTML / CSS / JavaScript / TypeScript / Kotlin / Bash 可打开并高亮代码',
    (tester) async {
      await pumpHandbook(tester);

      const additions = [
        (
          slug: 'html',
          sectionId: 95,
          first: 'html-default',
          firstTitle: 'HTML Tutorial',
          breadcrumb: 'HTML · HTML Tutorial',
          codePage: 'html-attributes',
          codeTitle: 'HTML Attributes',
        ),
        (
          slug: 'css',
          sectionId: 103,
          first: 'css-default',
          firstTitle: 'CSS Tutorial',
          breadcrumb: 'CSS · CSS Tutorial',
          codePage: 'css-default',
          codeTitle: 'CSS Tutorial',
        ),
        (
          slug: 'js',
          sectionId: 109,
          first: 'js-default',
          firstTitle: 'JavaScript Tutorial',
          breadcrumb: 'JavaScript · JS Tutorial',
          codePage: 'js-syntax',
          codeTitle: 'JavaScript Syntax',
        ),
        (
          slug: 'typescript',
          sectionId: 114,
          first: 'typescript-index',
          firstTitle: 'TypeScript Tutorial',
          breadcrumb: 'TypeScript · TypeScript tutorial',
          codePage: 'typescript-intro',
          codeTitle: 'TypeScript Introduction',
        ),
        (
          slug: 'kotlin',
          sectionId: 116,
          first: 'kotlin-index',
          firstTitle: 'Kotlin Tutorial',
          breadcrumb: 'Kotlin · Kotlin Tutorial',
          codePage: 'kotlin-index',
          codeTitle: 'Kotlin Tutorial',
        ),
        (
          slug: 'bash',
          sectionId: 122,
          first: 'bash-index',
          firstTitle: 'Bash Tutorial',
          breadcrumb: 'Bash · Bash Tutorial',
          codePage: 'bash-syntax',
          codeTitle: 'Basic Bash Syntax',
        ),
      ];

      for (final item in additions) {
        final card = find.byKey(Key('handbook-card-${item.slug}'));
        await tester.ensureVisible(card);
        await tester.tap(card);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
        expect(
          find.byKey(Key('handbook-section-${item.sectionId}')),
          findsOneWidget,
        );
        expect(find.byKey(Key('handbook-page-${item.first}')), findsOneWidget);
        expect(
          tester
              .widget<Text>(find.byKey(const Key('handbook-article-title')))
              .data,
          item.firstTitle,
        );
        expect(
          tester
              .widget<Text>(find.byKey(const Key('handbook-breadcrumb')))
              .data,
          item.breadcrumb,
        );

        if (item.codePage != item.first) {
          await tester.enterText(
            find.byKey(const Key('handbook-search')),
            item.codeTitle,
          );
          await tester.pumpAndSettle();
          final hit = find.byKey(Key('handbook-hit-${item.codePage}'));
          await tester.ensureVisible(hit);
          await tester.tap(hit);
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<Text>(find.byKey(const Key('handbook-article-title')))
                .data,
            item.codeTitle,
          );
        }

        final codeBlocks = tester.widgetList<SelectableText>(codeBlockFinder());
        expect(codeBlocks, isNotEmpty);
        var highlighted = false;
        for (final code in codeBlocks) {
          final spans = code.textSpan!.children!.cast<TextSpan>();
          final colors = {for (final span in spans) span.style?.color}
            ..remove(null);
          if (spans.length > 1 && colors.length > 1) {
            highlighted = true;
            break;
          }
        }
        expect(highlighted, isTrue, reason: item.slug);

        await tester.tap(find.byKey(const Key('handbook-back')));
        await tester.pumpAndSettle();
        expect(find.byKey(Key('handbook-card-${item.slug}')), findsOneWidget);
      }
    },
  );

  testWidgets('手册页：Swift 手册可打开并高亮代码', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-swift'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-132')), findsOneWidget);
    expect(
      find.byKey(const Key('handbook-page-swift-default')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('handbook-page-swift-syntax')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'Swift Syntax',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Swift · Swift Basics',
    );
    final code = tester.widget<SelectableText>(codeBlockFinder().first);
    final spans = code.textSpan!.children!.cast<TextSpan>();
    expect(spans.length, greaterThan(1));
    final colors = {for (final span in spans) span.style?.color}..remove(null);
    expect(colors.length, greaterThan(1));
  });

  testWidgets('手册页：MongoDB 手册可打开并高亮代码', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-mongodb'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-142')), findsOneWidget);
    expect(
      find.byKey(const Key('handbook-page-mongodb-index')),
      findsOneWidget,
    );
    final page = find.byKey(const Key('handbook-page-mongodb-mongosh-insert'));
    await tester.ensureVisible(page);
    await tester.tap(page);
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'MongoDB mongosh Insert',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'MongoDB · MongoDB Tutorial',
    );
    final code = tester.widget<SelectableText>(codeBlockFinder().first);
    final spans = code.textSpan!.children!.cast<TextSpan>();
    expect(spans.length, greaterThan(1));
    final colors = {for (final span in spans) span.style?.color}..remove(null);
    expect(colors.length, greaterThan(1));
  });

  testWidgets('手册页：PostgreSQL 手册可打开并高亮 SQL 代码', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-postgresql'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-143')), findsOneWidget);
    expect(
      find.byKey(const Key('handbook-page-postgresql-index')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('handbook-page-postgresql-index')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'PostgreSQL Tutorial',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'PostgreSQL · PostgreSQL Tutorial',
    );
    final code = tester.widget<SelectableText>(codeBlockFinder().first);
    final spans = code.textSpan!.children!.cast<TextSpan>();
    expect(spans.length, greaterThan(1));
    final colors = {for (final span in spans) span.style?.color}..remove(null);
    expect(colors, isNotEmpty);
  });

  testWidgets('手册页：MySQL 手册可打开并高亮 SQL 代码', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-mysql'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-146')), findsOneWidget);
    expect(
      find.byKey(const Key('handbook-page-mysql-default')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('handbook-page-mysql-default')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'MySQL Tutorial',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'MySQL · MySQL Tutorial',
    );
    final code = tester.widget<SelectableText>(codeBlockFinder().first);
    final spans = code.textSpan!.children!.cast<TextSpan>();
    expect(spans.length, greaterThan(1));
    final colors = {for (final span in spans) span.style?.color}..remove(null);
    expect(colors, isNotEmpty);
  });

  testWidgets('手册页：SQLite 手册可打开并高亮 SQL 代码', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-sqlite'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-150')), findsOneWidget);
    expect(
      find.byKey(const Key('handbook-page-sqlite-default')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('handbook-page-sqlite-default')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'SQLite Tutorial',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'SQLite · SQLite Tutorial',
    );
    final code = tester.widget<SelectableText>(codeBlockFinder().first);
    final spans = code.textSpan!.children!.cast<TextSpan>();
    expect(spans.length, greaterThan(1));
    final colors = {for (final span in spans) span.style?.color}..remove(null);
    expect(colors, isNotEmpty);
  });

  testWidgets('手册页：Dart 手册可打开并高亮代码', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-dart'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-156')), findsOneWidget);
    expect(find.byKey(const Key('handbook-page-dart-index')), findsOneWidget);
    await tester.tap(find.byKey(const Key('handbook-page-dart-index')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'Dart Tutorial',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Dart · Dart Tutorial',
    );
    final code = tester.widget<SelectableText>(codeBlockFinder().first);
    final spans = code.textSpan!.children!.cast<TextSpan>();
    expect(spans.length, greaterThan(1));
    final colors = {for (final span in spans) span.style?.color}..remove(null);
    expect(colors.length, greaterThan(1));
  });
  testWidgets('手册页：Java 27 手册可打开并展示 API 包文档', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-java27'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-165')), findsOneWidget);
    expect(
      find.byKey(const Key('handbook-page-java27-java-io')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('handbook-page-java27-java-io')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'java.io',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Java 27 · java.base',
    );
    expect(find.byType(Table), findsWidgets);
  });

  testWidgets('手册页：参考表格条目附带使用示例代码块', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-java'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    // 搜索跳到「Java Scanner Methods」参考页。
    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'Java Scanner Methods',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('handbook-hit-java-ref-scanner')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'Java Scanner Methods',
    );
    // 表格之后的「Usage Examples」小节，每个方法一个带标题的代码块。
    expect(find.byType(Table), findsWidgets);
    expect(find.text('Usage Examples'), findsOneWidget);
    expect(find.text('hasNextBoolean()'), findsWidgets);
    expect(codeBlockFinder(), findsWidgets);
  });

  testWidgets('手册页：Java 8 手册可打开并展示 API 包文档与使用示例', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-java8'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'java.lang',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('handbook-hit-java8-java-lang')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'java.lang',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Java 8 · java.lang',
    );
    expect(find.byType(Table), findsWidgets);
    expect(find.text('Usage Examples'), findsWidgets);
    expect(codeBlockFinder(), findsWidgets);
  });

  testWidgets('手册页：Erlang 手册可打开并展示模块文档与使用示例', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-erlang'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-285')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'Maps processing functions',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('handbook-hit-erlang-maps')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'maps',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Erlang · Core',
    );
    expect(codeBlockFinder(), findsWidgets);
    expect(find.text('Usage Examples'), findsWidgets);
  });

  testWidgets('手册页：Chrome Extensions 手册可打开并展示 API 参考与使用示例', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-chrome'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-292')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'chrome.sessions API',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('handbook-hit-chrome-sessions')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'browser.sessions',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Chrome Extensions · API',
    );
    expect(codeBlockFinder(), findsWidgets);
    expect(find.text('Usage Examples'), findsWidgets);

    // 权限列表：按条目内容搜索并打开权限参考页。
    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'accessibilityFeatures.modify',
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('handbook-hit-chrome-permissions-list')),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      '权限',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Chrome Extensions · API',
    );
    expect(
      find.text(
        '"accessibilityFeatures.modify"：允许扩展程序在使用 chrome.accessibilityFeatures API '
        '时修改无障碍功能状态。 显示的警告： 更改无障碍设置。',
      ),
      findsOneWidget,
    );

    // 清单格式：清单键列表与示例代码块。
    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'manifest_version',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('handbook-hit-chrome-manifest')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      '清单文件格式',
    );
    expect(find.text('清单键'), findsOneWidget);
    expect(
      find.text('"manifest_version"：一个整数，用于指定扩展程序使用的清单文件格式的版本。唯一支持的值是 3 。'),
      findsOneWidget,
    );
    expect(codeBlockFinder(), findsWidgets);
  });

  testWidgets('手册页：VS Code Extensions 手册可打开并展示指南与 Extension API', (
    tester,
  ) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-vscode'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-293')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-303')), findsOneWidget);
    expect(
      find.byKey(
        const Key('handbook-page-api-get-started-your-first-extension'),
      ),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'Get all accounts that the user is logged in',
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('handbook-hit-vscode-api-authentication')),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'authentication',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'VS Code Extensions · API 命名空间',
    );
    expect(find.text('getAccounts'), findsWidgets);
    expect(codeBlockFinder(), findsWidgets);
  });

  testWidgets('手册页：eBPF 手册可打开并展示辅助函数与代码高亮', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-ebpf'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-304')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-305')), findsOneWidget);
    expect(
      find.byKey(const Key('handbook-page-linux-concepts-maps')),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'Maps',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'eBPF · Linux 参考 · 核心概念',
    );

    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'bpf_map_lookup_elem',
    );
    await tester.pumpAndSettle();
    final hit = find.byKey(
      const Key('handbook-hit-linux-helper-function-bpf-map-lookup-elem'),
    );
    await tester.ensureVisible(hit);
    await tester.tap(hit);
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'bpf_map_lookup_elem',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'eBPF · Linux 参考 · 辅助函数',
    );
    final code = tester.widget<SelectableText>(codeBlockFinder().first);
    final spans = code.textSpan!.children!.cast<TextSpan>();
    expect(spans.length, greaterThan(1));
    final colors = {for (final span in spans) span.style?.color}..remove(null);
    expect(colors.length, greaterThan(1));
  });

  testWidgets('手册页：Just 手册可打开并展示配方文档与语法高亮', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-just'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-319')), findsOneWidget);
    expect(
      find.byKey(const Key('handbook-page-just-introduction')),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'Introduction',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Just · Introduction',
    );
    expect(codeBlockFinder(), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'Recipes may have parameters',
    );
    await tester.pumpAndSettle();
    final hit = find.byKey(const Key('handbook-hit-just-recipe-parameters'));
    await tester.ensureVisible(hit);
    await tester.tap(hit);
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'Recipe Parameters',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Just · Recipes',
    );
    final code = tester.widget<SelectableText>(codeBlockFinder().first);
    final spans = code.textSpan!.children!.cast<TextSpan>();
    expect(spans.length, greaterThan(1));
    final colors = {for (final span in spans) span.style?.color}..remove(null);
    expect(colors.length, greaterThan(1));
  });

  testWidgets('手册页：Go 手册包含 Effective Go 与标准库示例', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-go'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-67')), findsOneWidget);
    await tester.tap(find.byKey(const Key('handbook-section-67')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('handbook-section-339')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-340')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'release in 2009',
    );
    await tester.pumpAndSettle();
    final introHit = find.byKey(
      const Key('handbook-hit-go-effective-introduction'),
    );
    await tester.ensureVisible(introHit);
    await tester.tap(introHit);
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'Effective Go: Introduction',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Go · Effective Go',
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('handbook-content-pane')),
        matching: find.textContaining('Note: This document was written'),
      ),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'Library routines must often return',
    );
    await tester.pumpAndSettle();
    final errorsHit = find.byKey(const Key('handbook-hit-go-effective-errors'));
    await tester.ensureVisible(errorsHit);
    await tester.tap(errorsHit);
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'Effective Go: Errors',
    );
    final effectiveCode = tester.widget<SelectableText>(
      codeBlockFinder().first,
    );
    final effectiveSpans = effectiveCode.textSpan!.children!.cast<TextSpan>();
    expect(effectiveSpans.length, greaterThan(1));
    final effectiveColors = {
      for (final span in effectiveSpans) span.style?.color,
    }..remove(null);
    expect(effectiveColors.length, greaterThan(1));

    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'Append formats using the default formats',
    );
    await tester.pumpAndSettle();
    final fmtHit = find.byKey(const Key('handbook-hit-go-std-fmt'));
    await tester.ensureVisible(fmtHit);
    await tester.tap(fmtHit);
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'fmt',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Go · Standard Library',
    );
    expect(find.text('Example (Formats)'), findsWidgets);
    final examples = tester
        .widgetList<SelectableText>(codeBlockFinder())
        .where(
          (widget) =>
              widget.textSpan?.toPlainText().contains('func main()') ?? false,
        )
        .toList();
    expect(examples, isNotEmpty);
    final exampleSpans = examples.first.textSpan!.children!.cast<TextSpan>();
    expect(exampleSpans.length, greaterThan(1));
    final exampleColors = {for (final span in exampleSpans) span.style?.color}
      ..remove(null);
    expect(exampleColors.length, greaterThan(1));
  });

  testWidgets('手册页：Ruby 手册可打开并展示类文档与使用示例', (tester) async {
    await pumpHandbook(tester);

    final card = find.byKey(const Key('handbook-card-ruby'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('handbook-tree-pane')), findsOneWidget);
    expect(find.byKey(const Key('handbook-section-245')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('handbook-search')),
      'arbitrary sequence of bytes',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('handbook-hit-ruby-string')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-article-title'))).data,
      'String',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('handbook-breadcrumb'))).data,
      'Ruby · 核心类与模块',
    );
    expect(codeBlockFinder(), findsWidgets);
  });
}

/// 内存版设置存储，避免测试读写开发机上的真实配置。
class _MemoryStore extends SettingsStore {
  _MemoryStore([Map<String, String>? seed]) : values = {...?seed};

  final Map<String, String> values;

  @override
  Future<Map<String, String>> readAll() async => Map<String, String>.of(values);

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}
