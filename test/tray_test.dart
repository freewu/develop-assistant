import 'dart:typed_data';

import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/l10n/app_strings.dart';
import 'package:develop_assistant/services/settings_store.dart';
import 'package:develop_assistant/services/tray_service.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStore extends SettingsStore {
  final Map<String, String> values = <String, String>{};

  @override
  Future<Map<String, String>> readAll() async => Map<String, String>.of(values);

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('托盘菜单图标资源齐全且已打包为 32×32 PNG', () async {
    for (final asset in kTrayMenuIconAssets) {
      final data = await rootBundle.load(asset);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      expect(
        bytes.sublist(0, 8),
        [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
        reason: '$asset 不是 PNG',
      );
      expect(data.getUint32(16, Endian.big), 32, reason: '$asset 宽度');
      expect(data.getUint32(20, Endian.big), 32, reason: '$asset 高度');
    }

    expect(trayThemeIconAsset(AppThemeMode.system), kTrayMenuThemeSystemIcon);
    expect(trayThemeIconAsset(AppThemeMode.light), kTrayMenuThemeLightIcon);
    expect(trayThemeIconAsset(AppThemeMode.dark), kTrayMenuThemeDarkIcon);
    final languageIcons = {
      for (final language in AppLanguage.values)
        trayLanguageIconAsset(language),
    };
    expect(languageIcons, hasLength(AppLanguage.values.length));
    for (final asset in languageIcons) {
      expect(kTrayMenuIconAssets, contains(asset));
    }
  });

  test('托盘菜单的主题与语言文案覆盖五种语言', () {
    const expectedTheme = <AppLanguage, String>{
      AppLanguage.zhHans: '显示主题',
      AppLanguage.zhHant: '顯示主題',
      AppLanguage.en: 'Theme',
      AppLanguage.ja: '表示テーマ',
      AppLanguage.es: 'Tema',
    };
    for (final language in AppLanguage.values) {
      final strings = AppStrings.of(language);
      expect(strings.trayTheme, expectedTheme[language]);
      expect(strings.settingsLanguage, isNotEmpty);
      expect(strings.trayShowWindow, isNotEmpty);
      expect(strings.trayQuit, isNotEmpty);
      expect(strings.themeSystem, isNotEmpty);
      expect(strings.themeLight, isNotEmpty);
      expect(strings.themeDark, isNotEmpty);
      expect(strings.themeLight, isNot(strings.themeDark));
    }
  });

  test('托盘里切换主题 / 语言会立即通知并写回设置', () async {
    final store = _MemoryStore();
    final controller = SettingsController(store: store);
    var notifications = 0;
    controller.addListener(() => notifications++);

    await controller.setThemeMode(AppThemeMode.light);
    expect(controller.themeMode, AppThemeMode.light);
    expect(store.values['theme_mode'], 'light');

    await controller.setLanguage(AppLanguage.ja);
    expect(controller.language, AppLanguage.ja);
    expect(store.values['language'], 'ja');

    // 已选中项重复点击不会触发无意义的重建。
    await controller.setThemeMode(AppThemeMode.light);
    await controller.setLanguage(AppLanguage.ja);
    expect(notifications, 2);
  });
}
