import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:develop_assistant/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
