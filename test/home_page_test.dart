import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_i18n.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/services/settings_store.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:develop_assistant/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStore extends SettingsStore {
  final Map<String, String> values = {};

  @override
  Future<Map<String, String>> readAll() async => Map<String, String>.of(values);

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

/// 顶部固定导航在主框架里的回归测试。
void main() {
  setUp(() => SettingsController.defaultStore = _MemoryStore());
  tearDown(() => SettingsController.defaultStore = null);

  testWidgets('窄屏顶部固定展示命令 / 工具 / 手册 / 设置并可切换', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    applyAppLanguage(AppLanguage.zhHans);
    AppColors.apply(kDarkPalette);

    await tester.pumpWidget(
      DevelopAssistantApp(
        settings: SettingsController(
          store: _MemoryStore(),
          language: AppLanguage.zhHans,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final topNav = find.byKey(const Key('home-top-nav'));
    expect(topNav, findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    for (final label in const ['命令', '工具', '手册', '设置']) {
      expect(
        find.descendant(of: topNav, matching: find.text(label)),
        findsOneWidget,
      );
    }
    expect(
      tester.getTopLeft(find.byKey(const Key('home-top-nav'))).dy,
      lessThanOrEqualTo(1),
    );

    for (final tab in const [
      ('nav-tab-tools', 'tools-title'),
      ('nav-tab-handbook', 'handbook-title'),
      ('nav-tab-settings', 'settings-title'),
      ('nav-tab-commands', 'commands-title'),
    ]) {
      await tester.tap(find.byKey(Key(tab.$1)));
      await tester.pumpAndSettle();
      expect(find.byKey(Key(tab.$2)), findsOneWidget);
    }
  });

  testWidgets('宽屏顶部导航展示品牌并保持四 tab 固定', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    applyAppLanguage(AppLanguage.zhHans);
    AppColors.apply(kDarkPalette);

    await tester.pumpWidget(
      DevelopAssistantApp(
        settings: SettingsController(
          store: _MemoryStore(),
          language: AppLanguage.zhHans,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-top-nav')), findsOneWidget);
    expect(find.text('开发助手'), findsOneWidget);
    expect(find.byKey(const Key('nav-tab-commands')), findsOneWidget);
    expect(find.byKey(const Key('nav-tab-tools')), findsOneWidget);
    expect(find.byKey(const Key('nav-tab-handbook')), findsOneWidget);
    expect(find.byKey(const Key('nav-tab-settings')), findsOneWidget);
  });
}
