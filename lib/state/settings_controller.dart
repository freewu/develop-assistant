import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../l10n/app_language.dart';
import '../services/settings_store.dart';
import '../theme/app_theme.dart';

/// 当前生效的设置控制器。
///
/// 和 `AppColors` / `t` 一样是全局入口：页面拿不到设置页的构造参数，
/// 靠它读当前主题与语言。
SettingsController? currentSettings;

/// 可置顶的三个页面分区：工具 / 命令 / 手册。各自维护独立的置顶列表。
enum PinnedKind {
  tool('pinned_tools'),
  command('pinned_commands'),
  handbook('pinned_handbooks');

  const PinnedKind(this.storageKey);

  /// 持久化用的设置键。
  final String storageKey;
}

/// 主题模式：跟随系统、浅色、深色。
enum AppThemeMode {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemeMode(this.code);

  /// 持久化用的稳定标识。
  final String code;

  static AppThemeMode? fromCode(String? code) {
    if (code == null) return null;
    for (final mode in AppThemeMode.values) {
      if (mode.code == code) return mode;
    }
    return null;
  }
}

/// 应用设置：主题模式、界面语言、关窗行为，改动后立即生效并写回本地。
class SettingsController extends ChangeNotifier {
  SettingsController({
    SettingsStore? store,
    this.themeMode = AppThemeMode.system,
    this.language = AppLanguage.zhHans,
    this.minimizeToTray = true,
  }) : _store = store ?? defaultStore ?? const SettingsStore();

  /// 测试用：不显式传 `store` 时改用这个存储，免得读写开发机上的真实配置。
  @visibleForTesting
  static SettingsStore? defaultStore;

  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'language';
  static const String _minimizeToTrayKey = 'minimize_to_tray';
  static const String _pinnedLimitKey = 'pinned_limit';

  /// 每个页面最多置顶的条目数（可选项与默认值）。
  static const int minPinnedLimit = 2;
  static const int maxPinnedLimit = 5;
  static const int defaultPinnedLimit = 3;
  static const List<int> pinnedLimitOptions = <int>[2, 3, 4, 5];

  final SettingsStore _store;

  AppThemeMode themeMode;
  AppLanguage language;

  /// 关闭窗口时是否收进系统托盘（仅桌面端有效）。
  bool minimizeToTray;

  /// 每个页面最多可置顶的条目数。
  int pinnedLimit = defaultPinnedLimit;

  final List<String> _pinnedTools = <String>[];
  final List<String> _pinnedCommands = <String>[];
  final List<String> _pinnedHandbooks = <String>[];

  /// 已置顶的工具 / 命令 / 手册 id（保持添加顺序，页面展示时按目录顺序重排）。
  List<String> get pinnedTools => List<String>.unmodifiable(_pinnedTools);
  List<String> get pinnedCommands => List<String>.unmodifiable(_pinnedCommands);
  List<String> get pinnedHandbooks =>
      List<String>.unmodifiable(_pinnedHandbooks);

  List<String> _pinnedList(PinnedKind kind) => switch (kind) {
    PinnedKind.tool => _pinnedTools,
    PinnedKind.command => _pinnedCommands,
    PinnedKind.handbook => _pinnedHandbooks,
  };

  /// 该页面分区是否已经置顶 [id]。
  bool isPinned(PinnedKind kind, String id) => _pinnedList(kind).contains(id);

  /// 读取本地设置；没有存过或读取失败时保持构造时的默认值。
  Future<void> load() async {
    final values = await _store.readAll();
    var changed = false;
    final storedMode = AppThemeMode.fromCode(values[_themeKey]);
    if (storedMode != null && storedMode != themeMode) {
      themeMode = storedMode;
      changed = true;
    }
    final storedLanguage = AppLanguage.fromCode(values[_languageKey]);
    if (storedLanguage != null && storedLanguage != language) {
      language = storedLanguage;
      changed = true;
    }
    final storedTray = values[_minimizeToTrayKey];
    if (storedTray != null) {
      final minimize = storedTray == '1';
      if (minimize != minimizeToTray) {
        minimizeToTray = minimize;
        changed = true;
      }
    }
    final storedLimit = int.tryParse(values[_pinnedLimitKey] ?? '');
    if (storedLimit != null) {
      final limit = storedLimit.clamp(minPinnedLimit, maxPinnedLimit);
      if (limit != pinnedLimit) {
        pinnedLimit = limit;
        changed = true;
      }
    }
    for (final kind in PinnedKind.values) {
      final raw = values[kind.storageKey];
      if (raw == null) continue;
      final ids = _decodeIds(raw);
      final target = _pinnedList(kind);
      final trimmed = ids.length > pinnedLimit
          ? ids.sublist(0, pinnedLimit)
          : ids;
      if (!listEquals(trimmed, target)) {
        target
          ..clear()
          ..addAll(trimmed);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  /// 置顶 / 取消置顶一个条目；到达上限时返回 false 且不修改列表。
  Future<bool> togglePinned(PinnedKind kind, String id) async {
    final list = _pinnedList(kind);
    if (list.remove(id)) {
      notifyListeners();
      await _store.write(kind.storageKey, jsonEncode(list));
      return true;
    }
    if (list.length >= pinnedLimit) return false;
    list.add(id);
    notifyListeners();
    await _store.write(kind.storageKey, jsonEncode(list));
    return true;
  }

  /// 修改每个页面的置顶上限；调小时自动截掉各列表末尾超出的条目。
  Future<void> setPinnedLimit(int value) async {
    final limit = value.clamp(minPinnedLimit, maxPinnedLimit);
    if (limit == pinnedLimit) return;
    pinnedLimit = limit;
    final trimmed = <PinnedKind>[];
    for (final kind in PinnedKind.values) {
      final list = _pinnedList(kind);
      if (list.length > limit) {
        list.removeRange(limit, list.length);
        trimmed.add(kind);
      }
    }
    notifyListeners();
    await _store.write(_pinnedLimitKey, '$limit');
    for (final kind in trimmed) {
      await _store.write(kind.storageKey, jsonEncode(_pinnedList(kind)));
    }
  }

  List<String> _decodeIds(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <String>[];
      return <String>[
        for (final item in decoded)
          if (item is String && item.isNotEmpty) item,
      ];
    } on FormatException {
      return const <String>[];
    }
  }

  /// 切换主题模式。
  Future<void> setThemeMode(AppThemeMode mode) async {
    if (mode == themeMode) return;
    themeMode = mode;
    notifyListeners();
    await _store.write(_themeKey, mode.code);
  }

  /// 切换界面语言。
  Future<void> setLanguage(AppLanguage value) async {
    if (value == language) return;
    language = value;
    notifyListeners();
    await _store.write(_languageKey, value.code);
  }

  /// 切换「关闭窗口时收进托盘」。
  Future<void> setMinimizeToTray(bool value) async {
    if (value == minimizeToTray) return;
    minimizeToTray = value;
    notifyListeners();
    await _store.write(_minimizeToTrayKey, value ? '1' : '0');
  }

  /// 结合系统明暗，得出当前应该使用的配色。
  AppPalette paletteFor(Brightness platformBrightness) => switch (themeMode) {
    AppThemeMode.dark => kDarkPalette,
    AppThemeMode.light => kLightPalette,
    AppThemeMode.system =>
      platformBrightness == Brightness.dark ? kDarkPalette : kLightPalette,
  };
}
