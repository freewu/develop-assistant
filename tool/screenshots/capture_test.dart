// 官网（docs/）截图生成器：用 flutter_test 以 1280×900 渲染真实界面并写成 PNG。
//
// 运行：flutter test tool/screenshots/capture_test.dart
//
// 只在需要更新官网截图时手工运行，不参与日常 `flutter test`（它会把文件写到
// docs/assets/screenshots 下）。界面字体用系统里的 Noto Sans SC，等宽字体用
// Consolas（`monospace` 家族名），换机器时改 _fontDirs 即可。
import 'dart:io';
import 'dart:ui' as ui;

import 'package:develop_assistant/l10n/app_i18n.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/services/settings_store.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:develop_assistant/theme/app_theme.dart';
import 'package:develop_assistant/ui/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const List<String> _fontDirs = [
  r'C:\Windows\Fonts',
  '/usr/share/fonts/truetype/noto',
  '/System/Library/Fonts',
];

const String _uiFont = 'NotoSC';
const String _monoFont = 'monospace';

String? _findFont(List<String> names) {
  for (final dir in _fontDirs) {
    for (final name in names) {
      final file = File('$dir${Platform.pathSeparator}$name');
      if (file.existsSync()) return file.path;
    }
  }
  return null;
}

Future<ByteData> _readFont(String path) async {
  final bytes = File(path).readAsBytesSync();
  return ByteData.view(Uint8List.fromList(bytes).buffer);
}

/// 找 Flutter SDK 自带的 MaterialIcons 字体：测试环境没注册图标字体，
/// 不加载的话所有 [Icon] 都会渲染成空心方框。
String? _findMaterialIconsFont() {
  final roots = <String>[];
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) roots.add(env);
  // flutter test 的 resolvedExecutable 是 flutter_tester，往上能回到 SDK 根。
  var dir = File(Platform.resolvedExecutable).parent;
  while (true) {
    roots.add(dir.path);
    final parent = dir.parent;
    if (parent.path == dir.path) break;
    dir = parent;
  }
  const rels = <String>[
    'bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    'artifacts/material_fonts/materialicons-regular.otf',
    'artifacts/material_fonts/MaterialIcons-Regular.otf',
  ];
  for (final root in roots) {
    for (final rel in rels) {
      final file = File(
        '$root${Platform.pathSeparator}${rel.replaceAll('/', Platform.pathSeparator)}',
      );
      if (file.existsSync()) return file.path;
    }
  }
  return null;
}

Future<void> _loadFonts() async {
  final uiRegular = _findFont([
    'Noto Sans SC.ttf',
    'NotoSansSC-Regular.otf',
    'msyh.ttc',
  ]);
  final uiBold = _findFont([
    'Noto Sans SC Bold (TrueType).otf',
    'NotoSansSC-Bold.otf',
    'simhei.ttf',
  ]);
  final mono = _findFont(['consola.ttf', 'DejaVuSansMono.ttf', 'Menlo.ttc']);
  final monoBold = _findFont(['consolab.ttf', 'DejaVuSansMono-Bold.ttf']);

  if (uiRegular != null) {
    final loader = FontLoader(_uiFont)..addFont(_readFont(uiRegular));
    if (uiBold != null) loader.addFont(_readFont(uiBold));
    await loader.load();
  }
  if (mono != null) {
    final loader = FontLoader(_monoFont)..addFont(_readFont(mono));
    if (monoBold != null) loader.addFont(_readFont(monoBold));
    await loader.load();
  }
  final materialIcons = _findMaterialIconsFont();
  if (materialIcons != null) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(_readFont(materialIcons));
    await loader.load();
  } else {
    stderr.writeln('[screenshots] 没找到 Flutter SDK 的 MaterialIcons 字体，图标会显示成方框');
  }
}

/// 与 `DevelopAssistantApp` 相同的 MaterialApp 外壳，只是把界面字体固定成 [_uiFont]，
/// 否则测试环境默认字体是 Ahem，中文会全渲染成方块。
class _ShotApp extends StatefulWidget {
  const _ShotApp({required this.settings});

  final SettingsController settings;

  @override
  State<_ShotApp> createState() => _ShotAppState();
}

class _ShotAppState extends State<_ShotApp> {
  @override
  void initState() {
    super.initState();
    currentSettings = widget.settings;
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    final palette = settings.paletteFor(Brightness.dark);
    AppColors.apply(palette);
    applyAppLanguage(settings.language);
    final base = AppTheme.of(palette);
    final navLabels = base.navigationBarTheme.labelTextStyle;
    return MaterialApp(
      title: t.appTitle,
      debugShowCheckedModeBanner: false,
      locale: settings.language.locale,
      theme: base.copyWith(
        textTheme: base.textTheme.apply(fontFamily: _uiFont),
        navigationBarTheme: navLabels == null
            ? null
            : base.navigationBarTheme.copyWith(
                labelTextStyle: WidgetStateProperty.resolveWith((states) {
                  final style = navLabels.resolve(states) ?? const TextStyle();
                  return style.copyWith(fontFamily: _uiFont);
                }),
              ),
      ),
      home: HomePage(settings: settings),
    );
  }
}

/// 内存设置存储，避免截图时读写开发机的真实配置。
class _MemoryStore extends SettingsStore {
  @override
  Future<Map<String, String>> readAll() async => const <String, String>{};

  @override
  Future<void> write(String key, String value) async {}
}

void main() {
  final captureKey = GlobalKey();

  setUpAll(() async {
    await _loadFonts();
    Directory('docs/assets/screenshots').createSync(recursive: true);
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.zhHans,
    AppThemeMode themeMode = AppThemeMode.dark,
  }) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = SettingsController(
      store: _MemoryStore(),
      language: language,
      themeMode: themeMode,
    );
    await tester.pumpWidget(
      RepaintBoundary(key: captureKey, child: _ShotApp(settings: settings)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          captureKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('docs/assets/screenshots/$name.png')
          .writeAsBytesSync(data!.buffer.asUint8List());
      image.dispose();
    });
  }

  Future<void> tapNav(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
  }

  testWidgets('命令速查列表', (tester) async {
    await pumpApp(tester);
    await shot(tester, 'commands');
  });

  testWidgets('命令速查详情', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('cheatsheet-linux-commands')));
    await tester.pumpAndSettle();
    await shot(tester, 'commands-detail');
  });

  testWidgets('命令速查搜索', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('commands-search')), 'tar');
    await tester.pumpAndSettle();
    await shot(tester, 'commands-search');
  });

  testWidgets('工具列表', (tester) async {
    await pumpApp(tester);
    await tapNav(tester, '工具');
    await shot(tester, 'tools');
  });

  testWidgets('Base64 工具', (tester) async {
    await pumpApp(tester);
    await tapNav(tester, '工具');
    await tester.tap(find.text('Base64 编解码'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('codec-input')),
      'Develop Assistant 开发助手',
    );
    await tester.tap(find.byKey(const Key('codec-forward')));
    await tester.pumpAndSettle();
    await shot(tester, 'tool-base64');
  });

  testWidgets('哈希工具', (tester) async {
    await pumpApp(tester);
    await tapNav(tester, '工具');
    await tester.enterText(find.byKey(const Key('tools-search')), 'Hash');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hash 值计算'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('hash-input')), 'hello');
    await tester.pumpAndSettle();
    await shot(tester, 'tool-hash');
  });

  testWidgets('手册列表', (tester) async {
    await pumpApp(tester);
    await tapNav(tester, '手册');
    await shot(tester, 'handbook');
  });

  testWidgets('手册阅读页', (tester) async {
    await pumpApp(tester);
    await tapNav(tester, '手册');
    await tester.tap(find.byKey(const Key('handbook-card-java')));
    await tester.pumpAndSettle();
    await shot(tester, 'handbook-reading');
  });

  testWidgets('设置页', (tester) async {
    await pumpApp(tester);
    await tapNav(tester, '设置');
    await shot(tester, 'settings');
  });

  testWidgets('浅色主题', (tester) async {
    await pumpApp(tester, themeMode: AppThemeMode.light);
    await shot(tester, 'commands-light');
  });

  testWidgets('浅色主题：命令速查详情', (tester) async {
    await pumpApp(tester, themeMode: AppThemeMode.light);
    await tester.tap(find.byKey(const Key('cheatsheet-linux-commands')));
    await tester.pumpAndSettle();
    await shot(tester, 'commands-detail-light');
  });

  testWidgets('浅色主题：命令速查搜索', (tester) async {
    await pumpApp(tester, themeMode: AppThemeMode.light);
    await tester.enterText(find.byKey(const Key('commands-search')), 'tar');
    await tester.pumpAndSettle();
    await shot(tester, 'commands-search-light');
  });

  testWidgets('浅色主题：工具列表', (tester) async {
    await pumpApp(tester, themeMode: AppThemeMode.light);
    await tapNav(tester, '工具');
    await shot(tester, 'tools-light');
  });

  testWidgets('浅色主题：Base64 工具', (tester) async {
    await pumpApp(tester, themeMode: AppThemeMode.light);
    await tapNav(tester, '工具');
    await tester.tap(find.text('Base64 编解码'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('codec-input')),
      'Develop Assistant 开发助手',
    );
    await tester.tap(find.byKey(const Key('codec-forward')));
    await tester.pumpAndSettle();
    await shot(tester, 'tool-base64-light');
  });

  testWidgets('浅色主题：哈希工具', (tester) async {
    await pumpApp(tester, themeMode: AppThemeMode.light);
    await tapNav(tester, '工具');
    await tester.enterText(find.byKey(const Key('tools-search')), 'Hash');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hash 值计算'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('hash-input')), 'hello');
    await tester.pumpAndSettle();
    await shot(tester, 'tool-hash-light');
  });

  testWidgets('浅色主题：手册列表', (tester) async {
    await pumpApp(tester, themeMode: AppThemeMode.light);
    await tapNav(tester, '手册');
    await shot(tester, 'handbook-light');
  });

  testWidgets('浅色主题：手册阅读页', (tester) async {
    await pumpApp(tester, themeMode: AppThemeMode.light);
    await tapNav(tester, '手册');
    await tester.tap(find.byKey(const Key('handbook-card-java')));
    await tester.pumpAndSettle();
    await shot(tester, 'handbook-reading-light');
  });

  testWidgets('浅色主题：设置页', (tester) async {
    await pumpApp(tester, themeMode: AppThemeMode.light);
    await tapNav(tester, '设置');
    await shot(tester, 'settings-light');
  });

  testWidgets('英文界面', (tester) async {
    await pumpApp(tester, language: AppLanguage.en);
    await shot(tester, 'commands-en');
  });

  testWidgets('繁体界面', (tester) async {
    await pumpApp(tester, language: AppLanguage.zhHant);
    await shot(tester, 'commands-zh-hant');
  });

  testWidgets('日文界面', (tester) async {
    await pumpApp(tester, language: AppLanguage.ja);
    await shot(tester, 'commands-ja');
  });

  testWidgets('西班牙文界面', (tester) async {
    await pumpApp(tester, language: AppLanguage.es);
    await shot(tester, 'commands-es');
  });
}
