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

/// 托盘右键菜单各选项的 32px 透明底图标（声明在 `pubspec.yaml` 的 assets 里）。
const String _kTrayMenuIconDir = 'assets/tray/menu';
const String kTrayMenuAppIcon = '$_kTrayMenuIconDir/app.png';
const String kTrayMenuShowWindowIcon = '$_kTrayMenuIconDir/show_window.png';
const String kTrayMenuThemeIcon = '$_kTrayMenuIconDir/theme.png';
const String kTrayMenuThemeSystemIcon = '$_kTrayMenuIconDir/theme_system.png';
const String kTrayMenuThemeLightIcon = '$_kTrayMenuIconDir/theme_light.png';
const String kTrayMenuThemeDarkIcon = '$_kTrayMenuIconDir/theme_dark.png';
const String kTrayMenuLanguageIcon = '$_kTrayMenuIconDir/language.png';
const String kTrayMenuLanguageZhHansIcon =
    '$_kTrayMenuIconDir/lang_zh_hans.png';
const String kTrayMenuLanguageZhHantIcon =
    '$_kTrayMenuIconDir/lang_zh_hant.png';
const String kTrayMenuLanguageEnIcon = '$_kTrayMenuIconDir/lang_en.png';
const String kTrayMenuLanguageJaIcon = '$_kTrayMenuIconDir/lang_ja.png';
const String kTrayMenuLanguageEsIcon = '$_kTrayMenuIconDir/lang_es.png';
const String kTrayMenuQuitIcon = '$_kTrayMenuIconDir/quit.png';

/// 供测试核对菜单图标资源是否齐全、已打包。
const List<String> kTrayMenuIconAssets = [
  kTrayMenuAppIcon,
  kTrayMenuShowWindowIcon,
  kTrayMenuThemeIcon,
  kTrayMenuThemeSystemIcon,
  kTrayMenuThemeLightIcon,
  kTrayMenuThemeDarkIcon,
  kTrayMenuLanguageIcon,
  kTrayMenuLanguageZhHansIcon,
  kTrayMenuLanguageZhHantIcon,
  kTrayMenuLanguageEnIcon,
  kTrayMenuLanguageJaIcon,
  kTrayMenuLanguageEsIcon,
  kTrayMenuQuitIcon,
];

String trayThemeIconAsset(AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => kTrayMenuThemeSystemIcon,
  AppThemeMode.light => kTrayMenuThemeLightIcon,
  AppThemeMode.dark => kTrayMenuThemeDarkIcon,
};

String trayLanguageIconAsset(AppLanguage language) => switch (language) {
  AppLanguage.zhHans => kTrayMenuLanguageZhHansIcon,
  AppLanguage.zhHant => kTrayMenuLanguageZhHantIcon,
  AppLanguage.en => kTrayMenuLanguageEnIcon,
  AppLanguage.ja => kTrayMenuLanguageJaIcon,
  AppLanguage.es => kTrayMenuLanguageEsIcon,
};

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
  final List<Image> _images = [];
  Window? _window;

  /// 从托盘菜单退出时置位，避免关窗被当成「收进托盘」再拦一次。
  bool _quitting = false;

  /// 退出时已经释放过原生句柄。
  bool _disposed = false;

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
    tray.icon = _loadImage(kTrayIconAsset);
    tray
      ..isIconTemplate = Platform.isMacOS
      ..setTooltip(appTitleWithVersion(strings.appTitle));

    final menu = Menu.create();
    if (menu == null) throw StateError('创建托盘菜单失败');
    _menu = menu;

    final themeMenu = _buildThemeMenu(strings);
    final languageMenu = _buildLanguageMenu(strings);

    // 顶部用禁用项展示应用名与版本号，既可见又不会被误点。
    final version = _createItem(
      appTitleWithVersion(strings.appTitle),
      MenuItemType.normal,
    );
    final show = _createItem(strings.trayShowWindow, MenuItemType.normal);
    final theme = _createItem(strings.trayTheme, MenuItemType.submenu);
    final language = _createItem(
      strings.settingsLanguage,
      MenuItemType.submenu,
    );
    final quit = _createItem(strings.trayQuit, MenuItemType.normal);

    version.isEnabled = false;
    _versionItem = version;
    _showItem = show;
    _themeItem = theme;
    _languageItem = language;
    _quitItem = quit;
    show.addListener((event) {
      if (event is MenuItemClickedEvent) _showWindow();
    });
    quit.addListener((event) {
      if (event is MenuItemClickedEvent) _quitApp();
    });

    menu
      ..addItem(version)
      ..addSeparator()
      ..addItem(show)
      ..addSeparator()
      ..addItem(theme)
      ..addItem(language)
      ..addSeparator()
      ..addItem(quit);

    // 图标要在菜单项加入菜单之后再设置：Windows 端 SetIcon 依赖 parent_menu。
    _applyIcon(version, kTrayMenuAppIcon);
    _applyIcon(show, kTrayMenuShowWindowIcon);
    _applyIcon(theme, kTrayMenuThemeIcon);
    _applyIcon(language, kTrayMenuLanguageIcon);
    _applyIcon(quit, kTrayMenuQuitIcon);

    // 先设图标再挂子菜单：Windows 端 SetSubmenu 会保留已设置的 bitmap。
    theme.submenu = themeMenu;
    language.submenu = languageMenu;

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
    window.title = appTitleWithVersion(strings.appTitle);
    window.addListener((event) async {
      if (event is! WindowCloseRequestedEvent) return;
      if (!_quitting && _settings.minimizeToTray) {
        event.request.cancel();
        window.hide();
        return;
      }
      // 放行关闭前先把托盘、菜单、窗口的 nativeapi 句柄全部释放。否则这些
      // 句柄会留到进程退出时由 HandleTable 单例的析构函数清理，那时
      // WindowMessageDispatcher / TaskbarRestartWatcher 单例很可能已经先
      // 销毁，TrayIcon / MenuItem 析构里再访问它们就会崩溃。
      _quitting = true;
      _disposeNativeResources();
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
    final window = _window;
    final closed = window != null && window.close();
    _disposeNativeResources();
    if (closed) return;
    exit(0);
  }

  /// 在进程退出前显式释放所有 nativeapi 句柄。
  ///
  /// nativeapi 的若干 C++ 单例（HandleTable、WindowMessageDispatcher、
  /// TaskbarRestartWatcher）按 Meyer's singleton 实现，进程退出时的析构顺序
  /// 与构造顺序相反。把句柄留到静态析构阶段，TrayIcon / MenuItem 的析构函数
  /// 会去访问已经销毁的单例而崩溃。这里在 Dart 还活着的时候逐个 dispose。
  void _disposeNativeResources() {
    if (_disposed) return;
    _disposed = true;
    _settings.removeListener(_syncLabels);

    final icon = _icon;
    _icon = null;
    final menu = _menu;
    _menu = null;
    final themeMenu = _themeMenu;
    _themeMenu = null;
    final languageMenu = _languageMenu;
    _languageMenu = null;
    final items = <MenuItem>[
      ?_versionItem,
      ?_showItem,
      ?_quitItem,
      ?_themeItem,
      ?_languageItem,
      ..._themeOptions.values,
      ..._languageOptions.values,
    ];
    _versionItem = null;
    _showItem = null;
    _quitItem = null;
    _themeItem = null;
    _languageItem = null;
    _themeOptions.clear();
    _languageOptions.clear();
    final images = List<Image>.of(_images);
    _images.clear();
    final window = _window;
    _window = null;

    // 先销毁托盘图标（会移除任务栏图标并取消相关监听），再依次释放菜单项、
    // 菜单、图标和主窗口句柄。
    icon?.dispose();
    for (final item in items) {
      item.dispose();
    }
    menu?.dispose();
    themeMenu?.dispose();
    languageMenu?.dispose();
    for (final image in images) {
      image.dispose();
    }
    window?.dispose();
  }

  MenuItem _createItem(String label, MenuItemType type) {
    final item = MenuItem.createWithLabelAndType(label, type);
    if (item == null) throw StateError('创建托盘菜单项失败：$label');
    return item;
  }

  Image? _loadImage(String asset) {
    final image = ImageAsset.fromAsset(asset);
    if (image == null) {
      debugPrint('托盘图标加载失败：$asset');
      return null;
    }
    _images.add(image);
    return image;
  }

  /// 必须在菜单项 `addItem` 之后调用，Windows 端 `SetIcon` 依赖父菜单。
  void _applyIcon(MenuItem item, String asset) {
    final image = _loadImage(asset);
    if (image == null) return;
    item.icon = image;
  }

  /// 主题子菜单：跟随系统 / 浅色 / 深色，单选。
  Menu _buildThemeMenu(AppStrings strings) {
    final menu = Menu.create();
    if (menu == null) throw StateError('创建托盘主题菜单失败');
    _themeMenu = menu;
    for (final mode in AppThemeMode.values) {
      final item = _createItem(_themeLabel(strings, mode), MenuItemType.radio);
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
      _applyIcon(item, trayThemeIconAsset(mode));
      _themeOptions[mode] = item;
    }
    return menu;
  }

  /// 语言子菜单：五种界面语言，单选。
  Menu _buildLanguageMenu(AppStrings strings) {
    final menu = Menu.create();
    if (menu == null) throw StateError('创建托盘语言菜单失败');
    _languageMenu = menu;
    for (final language in AppLanguage.values) {
      final item = _createItem(language.nativeLabel, MenuItemType.radio);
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
      _applyIcon(item, trayLanguageIconAsset(language));
      _languageOptions[language] = item;
    }
    return menu;
  }

  /// 语言切换后刷新托盘文案与提示。
  void _syncLabels() {
    final strings = AppStrings.of(_settings.language);
    final title = appTitleWithVersion(strings.appTitle);
    _icon?.setTooltip(title);
    _window?.title = title;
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
