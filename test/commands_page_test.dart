import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/services/settings_store.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 命令页的端到端冒烟测试：列表 → 搜索 → 打开手册 → 页内搜索。
///
/// 直接加载真实的内置数据库，所以既能验证 UI 结构，也能验证数据能被读出来。

/// 取输入框实际绘制边框的矩形（InputDecoration.constraints 只约束外框，
/// 内部边框会按内容收缩，必须量这个 CustomPaint 才能发现视觉高度不一致）。
Rect _searchBorderRect(WidgetTester tester, Key key) {
  final paints = find.descendant(
    of: find.byKey(key),
    matching: find.byWidgetPredicate(
      (w) =>
          w is CustomPaint &&
          w.foregroundPainter?.runtimeType.toString().contains(
                'InputBorderPainter',
              ) ==
              true,
    ),
  );
  expect(paints, findsOneWidget);
  return tester.getRect(paints);
}

void main() {
  testWidgets('命令页：列表、全局搜索、进入手册', (tester) async {
    // 用宽屏尺寸，避免默认 800x600 下底部导航挤压列表。
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DevelopAssistantApp());
    await tester.pumpAndSettle();

    // 默认停在「命令」页：标题、搜索框、卡片都在。
    expect(find.byKey(const Key('commands-search')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('commands-title'))).data,
      '命令',
    );
    expect(find.byKey(const Key('cheatsheet-linux-commands')), findsOneWidget);

    // 领域筛选：下拉切到「文本处理与查找」后只剩该领域的分类。
    // 搜索框与领域下拉在同一行（垂直居中对齐）。
    final searchCenter = tester.getCenter(
      find.byKey(const Key('commands-search')),
    );
    final selectCenter = tester.getCenter(
      find.byKey(const Key('commands-category')),
    );
    expect((searchCenter.dy - selectCenter.dy).abs(), lessThan(1.0));
    expect(selectCenter.dx, greaterThan(searchCenter.dx));
    // 搜索框与分类下拉外框同高、上下对齐。
    final searchRect = tester.getRect(find.byKey(const Key('commands-search')));
    final selectRect = tester.getRect(
      find.byKey(const Key('commands-category-box')),
    );
    expect(searchRect.height, 40);
    final borderRect = _searchBorderRect(tester, const Key('commands-search'));
    expect(borderRect.height, 40);
    expect(borderRect.top, selectRect.top);
    expect(borderRect.bottom, selectRect.bottom);
    expect(selectRect.height, searchRect.height);
    expect(selectRect.top, searchRect.top);
    expect(selectRect.bottom, searchRect.bottom);
    // 宽屏下拉宽度固定 220，与工具页一致。
    expect(selectRect.width, 220);

    // 副标题贴右（与左侧标题、计数分离）。
    final subtitle = find.byKey(const Key('commands-subtitle'));
    expect(tester.widget<Text>(subtitle).textAlign, TextAlign.right);
    expect(tester.getTopRight(subtitle).dx, closeTo(1280 - 18, 1));

    await tester.tap(find.byKey(const Key('commands-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('文本处理与查找').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-linux-commands')), findsNothing);
    expect(find.byKey(const Key('cheatsheet-git-ops-commands')), findsNothing);

    // 选回「全部」后所有手册又都回来了（菜单会滚到选中项，要往回拖）。
    await tester.tap(find.byKey(const Key('commands-category')));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('全部'),
      find.byType(ListView).last,
      const Offset(0, 80),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('全部').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-linux-commands')), findsOneWidget);

    // 全局搜索：跨手册命中，结果带出处。
    await tester.enterText(
      find.byKey(const Key('commands-search')),
      'git fetch',
    );
    await tester.pumpAndSettle();
    expect(find.text('搜索结果'), findsOneWidget);
    expect(find.textContaining('git fetch'), findsWidgets);
    // 没有按名称命中的命令集时，上方的命令集分区整体不展示。
    expect(find.byKey(const Key('commands-sheet-results')), findsNothing);

    // 清空搜索后回到列表，进入 git 手册详情页。
    await tester.tap(find.byKey(const Key('commands-search-clear')));
    await tester.pumpAndSettle();
    // 全部手册的网格里，git 手册在下方，先滚到可见再点。
    await tester.dragUntilVisible(
      find.byKey(const Key('cheatsheet-git-ops-commands')),
      find.byType(GridView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cheatsheet-git-ops-commands')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('cheatsheet-search')), findsOneWidget);
    expect(find.text('仓库与远程'), findsOneWidget);

    // 页内搜索只保留命中的分组内容。
    await tester.enterText(
      find.byKey(const Key('cheatsheet-search')),
      'reset --hard',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('reset --hard'), findsWidgets);
  });

  testWidgets('命令页：搜索按名称命中的命令集展示在顶部，下方保留命令结果', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DevelopAssistantApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('commands-search')), 'git');
    await tester.pumpAndSettle();

    // 上方：按名称命中的命令集卡片。
    expect(find.byKey(const Key('commands-sheet-results')), findsOneWidget);
    expect(find.text('匹配的命令集'), findsOneWidget);
    expect(
      find.byKey(const Key('cheatsheet-git-ops-commands')),
      findsOneWidget,
    );
    // 下方：原有的命令搜索结果，位置在命令集分区之后。
    expect(find.byKey(const Key('commands-hit-results')), findsOneWidget);
    expect(find.text('搜索结果'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('commands-sheet-results'))).dy,
      lessThan(
        tester.getTopLeft(find.byKey(const Key('commands-hit-results'))).dy,
      ),
    );

    // 点上方命令集卡片直接进入该手册详情。
    await tester.tap(find.byKey(const Key('cheatsheet-git-ops-commands')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-search')), findsOneWidget);
    expect(find.text('仓库与远程'), findsOneWidget);
  });

  testWidgets('命令页：ADB 速查（补充抓取）能搜到并打开', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DevelopAssistantApp());
    await tester.pumpAndSettle();

    // 这部速查不在站点分类页里，靠搜索也能命中。
    await tester.enterText(
      find.byKey(const Key('commands-search')),
      'adb devices',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('adb devices'), findsWidgets);

    // 点搜索结果（说明文案处）进入详情页。
    await tester.tap(find.textContaining('查看已连接设备').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-search')), findsOneWidget);
    expect(find.textContaining('adb devices'), findsWidgets);
  });

  testWidgets('命令页：grep 速查（自定义整理）能搜到并打开', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DevelopAssistantApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('commands-search')), 'grep');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-grep-commands')), findsOneWidget);

    await tester.tap(find.byKey(const Key('cheatsheet-grep-commands')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-search')), findsOneWidget);
    expect(find.text('基础搜索'), findsOneWidget);
    expect(find.textContaining('grep "match_pattern" file_name'), findsWidgets);
  });

  testWidgets('命令页：supervisor 速查（自定义整理）能搜到并打开', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DevelopAssistantApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('commands-search')),
      'supervisor',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('cheatsheet-supervisor-commands')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('cheatsheet-supervisor-commands')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-search')), findsOneWidget);
    expect(find.text('安装与初始化'), findsOneWidget);
    expect(find.textContaining('echo_supervisord_conf'), findsWidgets);
  });

  testWidgets('命令页：tc 速查（自定义整理）能搜到并打开', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DevelopAssistantApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('commands-search')), 'tc');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-tc-commands')), findsOneWidget);

    await tester.tap(find.byKey(const Key('cheatsheet-tc-commands')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-search')), findsOneWidget);
    expect(find.text('基础语法与对象操作'), findsOneWidget);
    expect(find.textContaining('tc qdisc del dev eth0 root'), findsWidgets);
  });

  testWidgets('命令页：nc 速查（自定义整理）能搜到并打开', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DevelopAssistantApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('commands-search')), 'nc');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-nc-commands')), findsOneWidget);

    await tester.tap(find.byKey(const Key('cheatsheet-nc-commands')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-search')), findsOneWidget);
    expect(find.text('基础语法与常用参数'), findsOneWidget);
    expect(find.textContaining('nc -l -p 4444'), findsWidgets);
  });

  testWidgets('命令页：Linux 性能速查（自定义整理）能搜到并打开', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DevelopAssistantApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('commands-search')),
      'Linux 性能',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('cheatsheet-linux-perf-commands')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('cheatsheet-linux-perf-commands')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cheatsheet-search')), findsOneWidget);
    expect(find.text('一分钟性能排查'), findsOneWidget);
    expect(find.textContaining('mpstat -P ALL 1'), findsWidgets);
  });

  testWidgets('命令页置顶：置顶项排在最前，筛选和搜索时不单独分组', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = _MemoryStore();
    final controller = SettingsController(
      store: store,
      language: AppLanguage.zhHans,
    );
    await tester.pumpWidget(DevelopAssistantApp(settings: controller));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('commands-pinned')), findsNothing);
    await tester.tap(
      find.byKey(const Key('cheatsheet-pin-windows-cmd-commands')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('commands-pinned')), findsOneWidget);
    expect(find.text('置顶命令'), findsOneWidget);
    expect(find.text('已置顶 1 / 3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cheatsheet-pin-linux-commands')));
    await tester.pumpAndSettle();
    expect(find.text('已置顶 2 / 3'), findsOneWidget);
    // 存储保持点击顺序，展示按目录顺序重排（linux 在 windows 之前）。
    expect(controller.pinnedCommands, [
      'windows-cmd-commands',
      'linux-commands',
    ]);
    expect(
      store.values['pinned_commands'],
      '["windows-cmd-commands","linux-commands"]',
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('cheatsheet-linux-commands'))).dx,
      lessThan(
        tester
            .getTopLeft(
              find.byKey(const Key('cheatsheet-windows-cmd-commands')),
            )
            .dx,
      ),
    );

    // 分类筛选时不单独展示置顶分区。
    await tester.tap(find.byKey(const Key('commands-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('文本处理与查找').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('commands-pinned')), findsNothing);

    // 切回全部分类后恢复；搜索时也不单独展示置顶分区。
    await tester.tap(find.byKey(const Key('commands-category')));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('全部'),
      find.byType(ListView).last,
      const Offset(0, 80),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('全部').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('commands-pinned')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('commands-search')), 'git');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('commands-pinned')), findsNothing);
    // 搜索命中命令集卡片里的图钉仍反映置顶状态。
    expect(
      find.byKey(const Key('cheatsheet-pin-git-ops-commands')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('commands-search-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('commands-pinned')), findsOneWidget);
  });

  testWidgets('命令页：没有结果时给出空态', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DevelopAssistantApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('commands-search')),
      'zzz-no-such-command',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('commands-search-empty')), findsOneWidget);
  });

  testWidgets('命令页：手机窄屏 + 大字号 + 5 种语言的头部不溢出', (tester) async {
    // 360x844 是常见手机竖屏宽度；溢出会抛 RenderFlex overflow，测试直接挂。
    tester.view.physicalSize = const Size(360, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(() => SettingsController.defaultStore = null);
    SettingsController.defaultStore = _MemoryStore();

    // 系统辅助字号放大到 1.6 时，「91 部手册 · 13496 条命令」这类文案最容易撑破行。
    for (final scale in [1.0, 1.3, 1.6]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      for (final language in AppLanguage.values) {
        await tester.pumpWidget(
          DevelopAssistantApp(
            settings: SettingsController(
              store: _MemoryStore(),
              language: language,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('commands-search')), findsOneWidget);
        expect(
          tester.takeException(),
          isNull,
          reason: '${language.code} 在字号 $scale 下头部溢出',
        );
      }
    }
  });
}

/// 内存版设置存储，避免测试读写开发机上的真实配置。
class _MemoryStore extends SettingsStore {
  _MemoryStore([Map<String, String>? seed]) : values = {...?seed};

  final Map<String, String> values;

  @override
  Future<Map<String, String>> readAll() async => Map<String, String>.of(values);

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}
