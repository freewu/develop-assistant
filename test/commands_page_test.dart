import 'package:develop_assistant/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 命令页的端到端冒烟测试：列表 → 搜索 → 打开手册 → 页内搜索。
///
/// 直接加载真实的内置数据库，所以既能验证 UI 结构，也能验证数据能被读出来。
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
    expect(find.text('命令速查'), findsOneWidget);
    expect(find.byKey(const Key('cheatsheet-linux-commands')), findsOneWidget);

    // 领域筛选：切到「CI/CD 与 IaC」后 git 手册可见（筛选条要横向滚动）。
    await tester.dragUntilVisible(
      find.byKey(const Key('commands-category-cicd')),
      find.byKey(const Key('commands-categories')),
      const Offset(-160, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('commands-category-cicd')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('cheatsheet-git-ops-commands')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('cheatsheet-linux-commands')), findsNothing);

    // 全局搜索：跨手册命中，结果带出处。
    await tester.enterText(
      find.byKey(const Key('commands-search')),
      'git fetch',
    );
    await tester.pumpAndSettle();
    expect(find.text('搜索结果'), findsOneWidget);
    expect(find.textContaining('git fetch'), findsWidgets);

    // 清空搜索后回到列表，进入 git 手册详情页。
    await tester.tap(find.byKey(const Key('commands-search-clear')));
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
}
