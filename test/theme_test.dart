import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/services/settings_store.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:develop_assistant/theme/app_theme.dart';
import 'package:develop_assistant/ui/settings_page.dart';
import 'package:develop_assistant/ui/widgets/settings_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStore extends SettingsStore {
  final Map<String, String> values = {};

  @override
  Future<Map<String, String>> readAll() async => Map<String, String>.of(values);

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

/// 品牌色与深浅两套配色的回归测试。
void main() {
  testWidgets('浅色主题用品牌绿，命令页正常渲染', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      DevelopAssistantApp(
        settings: SettingsController(
          language: AppLanguage.zhHans,
          themeMode: AppThemeMode.light,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(AppColors.active.isDark, isFalse);
    expect(AppColors.primary, kBrandGreen);
    expect(find.byKey(const Key('commands-search')), findsOneWidget);
  });

  testWidgets('深色主题用加亮的品牌绿', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      DevelopAssistantApp(
        settings: SettingsController(
          language: AppLanguage.zhHans,
          themeMode: AppThemeMode.dark,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(AppColors.active.isDark, isTrue);
    // 品牌色在深色背景上偏暗，深色主题改用它的加亮版本。
    expect(AppColors.primary, isNot(kBrandGreen));
    expect(AppColors.primary.g, greaterThan(kBrandGreen.g));
  });

  testWidgets('切换浅色后命令页 / 工具页 / 设置里的命令卡片同步刷新', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final controller = SettingsController(
      store: _MemoryStore(),
      language: AppLanguage.zhHans,
      themeMode: AppThemeMode.dark,
    );
    await tester.pumpWidget(DevelopAssistantApp(settings: controller));
    await tester.pumpAndSettle();

    Color? fieldFill(Finder finder) =>
        tester.widget<TextField>(finder).decoration?.fillColor;
    // 深色下先分别打开命令、工具与设置页，确保三个页面都留下「旧配色」的渲染结果。
    expect(
      fieldFill(find.byKey(const Key('commands-search'))),
      kDarkPalette.surface,
    );

    await tester.tap(find.byIcon(Icons.apps_outlined));
    await tester.pumpAndSettle();
    expect(
      fieldFill(find.byKey(const Key('tools-search'))),
      kDarkPalette.surface,
    );

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.byType(CommandDataSetting),
      find.byType(ListView),
      const Offset(0, -160),
    );
    await tester.pumpAndSettle();
    final commandCard = find.ancestor(
      of: find.text('命令数据'),
      matching: find.byType(SettingsCard),
    );
    final commandBox = tester.widget<DecoratedBox>(
      find
          .descendant(of: commandCard, matching: find.byType(DecoratedBox))
          .first,
    );
    expect(
      (commandBox.decoration as BoxDecoration).color,
      kDarkPalette.surface,
    );

    // 切到浅色：命令列表、工具列表与设置里的命令数据卡片都要换色。
    controller.setThemeMode(AppThemeMode.light);
    await tester.pumpAndSettle();
    expect(AppColors.active.isDark, isFalse);

    final lightCommandBox = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.ancestor(
              of: find.text('命令数据'),
              matching: find.byType(SettingsCard),
            ),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      (lightCommandBox.decoration as BoxDecoration).color,
      kLightPalette.surface,
    );

    await tester.tap(find.byIcon(Icons.apps_outlined));
    await tester.pumpAndSettle();
    expect(
      fieldFill(find.byKey(const Key('tools-search'))),
      kLightPalette.surface,
    );

    await tester.tap(find.byIcon(Icons.terminal_outlined));
    await tester.pumpAndSettle();
    expect(
      fieldFill(find.byKey(const Key('commands-search'))),
      kLightPalette.surface,
    );
    final sheetCard = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.byKey(const Key('cheatsheet-linux-commands')),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final gradient =
        (sheetCard.decoration as BoxDecoration).gradient as LinearGradient;
    expect(gradient.colors.last, kLightPalette.surface);
  });
}
