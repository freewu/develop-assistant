import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/l10n/app_strings.dart';
import 'package:develop_assistant/services/settings_store.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStore extends SettingsStore {
  final Map<String, String> values = <String, String>{};

  @override
  Future<Map<String, String>> readAll() async => Map<String, String>.of(values);

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

void main() {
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
