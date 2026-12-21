import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_i18n.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/l10n/app_strings.dart';
import 'package:develop_assistant/services/external_link.dart';
import 'package:develop_assistant/services/settings_store.dart';
import 'package:develop_assistant/services/tray_service.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:develop_assistant/theme/app_theme.dart';
import 'package:develop_assistant/ui/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
        settings: SettingsController(
          store: store,
          language: AppLanguage.zhHans,
        ),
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

  test('开发者与反馈文案覆盖五种语言', () {
    for (final language in AppLanguage.values) {
      final strings = AppStrings.of(language);
      expect(strings.settingsDeveloper, isNotEmpty);
      expect(strings.developerRole, isNotEmpty);
      expect(strings.aboutIssue, isNotEmpty);
      expect(strings.aboutIssueAction, isNotEmpty);
      expect(strings.linkOpenFailed, isNotEmpty);
    }
  });

  testWidgets('设置页展示开发者头像、GitHub、邮箱与提交 Issue 链接', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    AppColors.apply(kLightPalette);

    final opened = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SettingsPage(
            controller: SettingsController(
              store: _MemoryStore(),
              language: AppLanguage.zhHans,
            ),
            openLink: (uri) async {
              opened.add(uri);
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final avatar = find.byKey(const Key('settings-developer-avatar'));
    await tester.dragUntilVisible(
      avatar,
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    expect(find.text('开发者'), findsOneWidget);
    expect(find.text(kDeveloperName), findsOneWidget);
    final avatarImage = tester.widget<Image>(
      find.descendant(of: avatar, matching: find.byType(Image)),
    );
    expect((avatarImage.image as AssetImage).assetName, kDeveloperAvatarAsset);

    await tester.tap(avatar);
    await tester.pumpAndSettle();
    expect(opened.last, Uri.parse(kDeveloperGithubUrl));

    await tester.tap(find.byKey(const Key('settings-developer-github')));
    await tester.pumpAndSettle();
    expect(opened.last, Uri.parse(kDeveloperGithubUrl));

    await tester.tap(find.byKey(const Key('settings-developer-email')));
    await tester.pumpAndSettle();
    expect(opened.last, Uri(scheme: 'mailto', path: kDeveloperEmail));

    final issueLink = find.byKey(const Key('settings-issue-link'));
    await tester.dragUntilVisible(
      issueLink,
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(find.text('GitHub Issues'), findsOneWidget);
    await tester.tap(issueLink);
    await tester.pumpAndSettle();
    expect(opened.last, Uri.parse(kRepositoryIssuesUrl));
  });

  testWidgets('外部链接打不开时提示失败', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    applyAppLanguage(AppLanguage.zhHans);
    AppColors.apply(kLightPalette);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SettingsPage(
            controller: SettingsController(
              store: _MemoryStore(),
              language: AppLanguage.zhHans,
            ),
            openLink: (_) async => false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final avatar = find.byKey(const Key('settings-developer-avatar'));
    await tester.dragUntilVisible(
      avatar,
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(avatar);
    await tester.pumpAndSettle();
    expect(find.text('无法打开链接，请稍后重试'), findsOneWidget);
  });

  test('外部链接通过原生通道发送 open 方法与完整 URL', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('develop_assistant/external_link');
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    expect(
      await openExternalLink(Uri.parse('https://example.com/a?b=1')),
      isTrue,
    );
    expect(calls.single.method, 'open');
    expect(calls.single.arguments, 'https://example.com/a?b=1');
  });

  test('原生通道缺失时外部链接安全返回 false', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(await openExternalLink(Uri.parse('mailto:a@b.com')), isFalse);
  });
}
