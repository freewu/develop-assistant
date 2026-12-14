import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/services/settings_store.dart';
import 'package:develop_assistant/services/tray_service.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 内存版设置存储：测试里不去读写开发机上的真实配置文件。
class _MemoryStore extends SettingsStore {
  _MemoryStore([Map<String, String>? seed]) : values = {...?seed};

  final Map<String, String> values;

  @override
  Future<Map<String, String>> readAll() async => Map<String, String>.of(values);

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

/// 设置页（含桌面端的「窗口 / 托盘」卡片）的回归测试。
void main() {
  setUp(() => SettingsController.defaultStore = _MemoryStore());
  tearDown(() => SettingsController.defaultStore = null);

  test('托盘开关默认打开，改动能读回', () async {
    final store = _MemoryStore();
    final controller = SettingsController(store: store);
    expect(controller.minimizeToTray, isTrue);

    await controller.setMinimizeToTray(false);
    expect(store.values['minimize_to_tray'], '0');

    final reloaded = SettingsController(store: store);
    await reloaded.load();
    expect(reloaded.minimizeToTray, isFalse);

    await reloaded.setMinimizeToTray(true);
    expect(store.values['minimize_to_tray'], '1');
  });

  testWidgets('设置页展示托盘开关，切换后写回设置', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = _MemoryStore();
    await tester.pumpWidget(
      DevelopAssistantApp(
        settings: SettingsController(store: store, language: AppLanguage.zhHans),
      ),
    );
    await tester.pumpAndSettle();

    // 侧栏切到「设置」tab。
    await tester.tap(find.text('设置').first);
    await tester.pumpAndSettle();

    // 托盘只对桌面端有意义；测试跑在桌面宿主上，卡片应该出现。
    final switchFinder = find.byKey(const Key('settings-minimize-to-tray'));
    if (!TrayService.isSupported) {
      expect(switchFinder, findsNothing);
      return;
    }
    expect(find.text('窗口'), findsOneWidget);
    expect(switchFinder, findsOneWidget);
    expect(tester.widget<Switch>(switchFinder).value, isTrue);

    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(switchFinder).value, isFalse);
    expect(store.values['minimize_to_tray'], '0');
  });
}
