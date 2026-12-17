import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../core/app_version.dart';
import '../l10n/app_language.dart';
import '../l10n/app_strings.dart';
import '../state/settings_controller.dart';

/// 托盘图标：与 `assets/logo.jpg` 同源的 64px PNG，声明在 `pubspec.yaml` 的 assets 里。
const String kTrayIconAsset = 'assets/tray/tray_icon.png';

/// 桌面三端的系统托盘：一个图标、一个右键菜单，外加「关窗收进托盘」。
///
/// 只在 Windows / macOS / Linux 上有意义，移动端 [start] 直接返回。
/// 托盘是锦上添花的功能，任何一步失败都只记日志，不影响主窗口。
class TrayService {
  TrayService._(this._settings);

  static TrayService? _instance;

  /// 已挂上的托盘；非桌面平台、测试环境或初始化失败时为 null。
  static TrayService? get instance => _instance;

  /// 当前平台是否支持系统托盘。
  static bool get isSupported =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  /// 是否是「测试里跑起来的」进程。
  ///
  /// widget 测试里没有原生库，碰一下就抛异常，所以主入口要能识别出这种情况。
  static bool get _inTest => Platform.environment.containsKey('FLUTTER_TEST');

  final SettingsController _settings;

  TrayIcon? _icon;

  /// 菜单以及它的菜单项（含子菜单）都必须由 Dart 侧持有：
  /// 一旦被 GC，nativeapi 的 finalizer 会把原生菜单释放掉。
  // ignore: unused_field
  Menu? _menu;
  MenuItem? _versionItem;
  MenuItem? _showItem;
  MenuItem? _quitItem;
  MenuItem? _themeItem;
  MenuItem? _languageItem;
  // ignore: unused_field
  Menu? _themeMenu;
  // ignore: unused_field
  Menu? _languageMenu;
  final Map<AppThemeMode, MenuItem> _themeOptions = {};
  final Map<AppLanguage, MenuItem> _languageOptions = {};
  Window? _window;

  /// 从托盘菜单退出时置位，避免关窗被当成「收进托盘」再拦一次。
  bool _quitting = false;

  /// 挂上托盘图标；重复调用无副作用。
  static Future<void> start(SettingsController settings) async {
    if (!isSupported || _inTest || _instance != null) return;
    final service = TrayService._(settings);
    try {
      await service._setup();
      _instance = service;
      settings.addListener(service._syncLabels);
    } catch (error, stackTrace) {
      debugPrint('系统托盘初始化失败：$error\n$stackTrace');
    }
  }

  Future<void> _setup() async {
    final tray = TrayIcon.create();
    if (tray == null) throw StateError('系统不支持托盘图标');
    _icon = tray;

    final strings = AppStrings.of(_settings.language);
    tray.icon = ImageAsset.fromAsset(kTrayIconAsset);
    tray
      ..isIconTemplate = Platform.isMacOS
      ..setTooltip(appTitleWithVersion(strings.appTitle));

    // 顶部用禁用项展示应用名与版本号，既可见又不会被误点。
    final version = MenuItem.createWithLabelAndType(
      appTitleWithVersion(strings.appTitle),
      MenuItemType.normal,
    );
    final show = MenuItem.createWithLabelAndType(
      strings.trayShowWindow,
      MenuItemType.normal,
    );
    final quit = MenuItem.createWithLabelAndType(
      strings.trayQuit,
      MenuItemType.normal,
    );
    if (version == null || show == null || quit == null) {
      throw StateError('创建托盘菜单项失败');
    }
    version.isEnabled = false;
    _versionItem = version;
    _showItem = show;
    _quitItem = quit;
    show.addListener((event) {
      if (event is MenuItemClickedEvent) _showWindow();
    });
    quit.addListener((event) {
      if (event is MenuItemClickedEvent) _quitApp();
    });

    final menu = Menu.create();
    if (menu == null) throw StateError('创建托盘菜单失败');
    _menu = menu;
    menu
      ..addItem(version)
      ..addSeparator()
      ..addItem(show)
      ..addSeparator()
      ..addItem(_buildThemeSubmenu(strings))
      ..addItem(_buildLanguageSubmenu(strings))
      ..addSeparator()
      ..addItem(quit);
    tray
      ..setContextMenu(menu)
      ..setContextMenuTrigger(ContextMenuTrigger.rightClicked)
      ..setVisible(true);

    // Windows / macOS 上单击图标也算「把窗口叫回来」。
    tray.addListener((event) {
      if (event is TrayIconClickedEvent ||
          event is TrayIconDoubleClickedEvent) {
        _showWindow();
      }
    });

    final window = await _currentWindow();
    if (window == null) return;
    _window = window;
    window.addListener((event) async {
      if (event is! WindowCloseRequestedEvent) return;
      if (_quitting || !_settings.minimizeToTray) return;
      event.request.cancel();
      window.hide();
    });
  }

  /// 主窗口有时比 `runApp` 晚一点点才注册进来，短暂重试几次。
  Future<Window?> _currentWindow() async {
    for (var attempt = 0; attempt < 10; attempt++) {
      final window = WindowManager.instance.getCurrent();
      if (window != null) return window;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    return null;
  }

  void _showWindow() {
    final window = _window;
    if (window == null) return;
    window
      ..show()
      ..focus();
  }

  Future<void> _quitApp() async {
    _quitting = true;
    _icon?.setVisible(false);
    final window = _window;
    if (window != null && window.close()) return;
    exit(0);
  }

  /// 主题子菜单：跟随系统 / 浅色 / 深色，单选。
  MenuItem _buildThemeSubmenu(AppStrings strings) {
    final menu = Menu.create();
    if (menu == null) throw StateError('创建托盘主题菜单失败');
    _themeMenu = menu;
    for (final mode in AppThemeMode.values) {
      final item = MenuItem.createWithLabelAndType(
        _themeLabel(strings, mode),
        MenuItemType.radio,
      );
      if (item == null) throw StateError('创建托盘主题菜单项失败');
      item
        ..radioGroup = 1
        ..state = mode == _settings.themeMode
            ? MenuItemState.checked
            : MenuItemState.unchecked;
      item.addListener((event) {
        if (event is! MenuItemClickedEvent) return;
        unawaited(_settings.setThemeMode(mode));
        // 已选中时 setThemeMode 会直接返回，这里仍重置一次单选状态。
        _syncLabels();
      });
      menu.addItem(item);
      _themeOptions[mode] = item;
    }
    final parent = MenuItem.createWithLabelAndType(
      strings.trayTheme,
      MenuItemType.submenu,
    );
    if (parent == null) throw StateError('创建托盘主题子菜单失败');
    parent.submenu = menu;
    _themeItem = parent;
    return parent;
  }

  /// 语言子菜单：五种界面语言，单选。
  MenuItem _buildLanguageSubmenu(AppStrings strings) {
    final menu = Menu.create();
    if (menu == null) throw StateError('创建托盘语言菜单失败');
    _languageMenu = menu;
    for (final language in AppLanguage.values) {
      final item = MenuItem.createWithLabelAndType(
        language.nativeLabel,
        MenuItemType.radio,
      );
      if (item == null) throw StateError('创建托盘语言菜单项失败');
      item
        ..radioGroup = 2
        ..state = language == _settings.language
            ? MenuItemState.checked
            : MenuItemState.unchecked;
      item.addListener((event) {
        if (event is! MenuItemClickedEvent) return;
        unawaited(_settings.setLanguage(language));
        // 已选中时 setLanguage 会直接返回，这里仍重置一次单选状态。
        _syncLabels();
      });
      menu.addItem(item);
      _languageOptions[language] = item;
    }
    final parent = MenuItem.createWithLabelAndType(
      strings.settingsLanguage,
      MenuItemType.submenu,
    );
    if (parent == null) throw StateError('创建托盘语言子菜单失败');
    parent.submenu = menu;
    _languageItem = parent;
    return parent;
  }

  /// 语言切换后刷新托盘文案与提示。
  void _syncLabels() {
    final strings = AppStrings.of(_settings.language);
    final title = appTitleWithVersion(strings.appTitle);
    _icon?.setTooltip(title);
    _versionItem?.label = title;
    _showItem?.label = strings.trayShowWindow;
    _quitItem?.label = strings.trayQuit;
    _themeItem?.label = strings.trayTheme;
    _languageItem?.label = strings.settingsLanguage;
    for (final entry in _themeOptions.entries) {
      entry.value
        ..label = _themeLabel(strings, entry.key)
        ..state = entry.key == _settings.themeMode
            ? MenuItemState.checked
            : MenuItemState.unchecked;
    }
    for (final entry in _languageOptions.entries) {
      entry.value
        ..label = entry.key.nativeLabel
        ..state = entry.key == _settings.language
            ? MenuItemState.checked
            : MenuItemState.unchecked;
    }
  }

  static String _themeLabel(AppStrings strings, AppThemeMode mode) =>
      switch (mode) {
        AppThemeMode.system => strings.themeSystem,
        AppThemeMode.light => strings.themeLight,
        AppThemeMode.dark => strings.themeDark,
      };
}
