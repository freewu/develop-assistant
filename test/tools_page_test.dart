import 'dart:convert';
import 'dart:io';

import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/services/settings_store.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:develop_assistant/ui/tools/tool_info.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 工具页的端到端冒烟测试：卡片列表 → 搜索 → 打开工具 → 编解码。
/// 取输入框实际绘制边框的矩形，确保与下拉外框视觉同高。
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
  Future<void> pumpTools(
    WidgetTester tester, {
    SettingsController? settings,
  }) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      DevelopAssistantApp(
        settings: settings ?? SettingsController(language: AppLanguage.zhHans),
      ),
    );
    await tester.pumpAndSettle();

    // 侧栏切到「工具」tab。
    await tester.tap(find.text('工具'));
    await tester.pumpAndSettle();
  }

  testWidgets('工具页列出编解码工具并能搜索', (tester) async {
    await pumpTools(tester);

    expect(find.byKey(const Key('tools-search')), findsOneWidget);
    expect(find.text('Base64 编解码'), findsOneWidget);
    expect(find.text('摩斯电码'), findsOneWidget);
    expect(find.byKey(const Key('tools-empty')), findsNothing);

    // 搜索框按名称过滤。
    await tester.enterText(find.byKey(const Key('tools-search')), 'morse');
    await tester.pumpAndSettle();
    expect(find.text('Morse code'), findsNothing); // 中文界面下名称是「摩斯电码」
    await tester.enterText(find.byKey(const Key('tools-search')), '摩斯');
    await tester.pumpAndSettle();
    expect(find.text('摩斯电码'), findsOneWidget);
    expect(find.text('Base64 编解码'), findsNothing);

    // 搜不到时给空态提示。
    await tester.enterText(find.byKey(const Key('tools-search')), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tools-search-empty')), findsOneWidget);
  });

  testWidgets('工具页置顶：置顶项排在最前，搜索时不单独分组', (tester) async {
    final store = _MemoryStore();
    final controller = SettingsController(
      store: store,
      language: AppLanguage.zhHans,
    );
    await pumpTools(tester, settings: controller);

    expect(find.byKey(const Key('tools-pinned')), findsNothing);

    // 先点目录里靠后的 base58，再点靠前的 base64；置顶区仍按目录顺序排列。
    await tester.tap(find.byKey(const Key('tool-pin-base58')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tools-pinned')), findsOneWidget);
    expect(find.text('置顶工具'), findsOneWidget);
    expect(find.text('已置顶 1 / 3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tool-pin-base64')));
    await tester.pumpAndSettle();
    expect(find.text('已置顶 2 / 3'), findsOneWidget);
    expect(controller.pinnedTools, ['base58', 'base64']);
    expect(store.values['pinned_tools'], '["base58","base64"]');
    expect(
      tester.getTopLeft(find.byKey(const Key('tool-base64'))).dx,
      lessThan(tester.getTopLeft(find.byKey(const Key('tool-base58'))).dx),
    );

    // 搜索时不再单独展示置顶分区，但卡片上的图钉状态保留。
    await tester.enterText(find.byKey(const Key('tools-search')), 'Base64');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tools-pinned')), findsNothing);
    expect(find.byKey(const Key('tool-base64')), findsOneWidget);
    expect(find.byKey(const Key('tool-pin-base64')), findsOneWidget);

    // 清空搜索后置顶分区恢复。
    await tester.tap(find.byKey(const Key('tools-search-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tools-pinned')), findsOneWidget);
  });

  testWidgets('工具页达到置顶上限时给出提示', (tester) async {
    final store = _MemoryStore();
    await store.write('pinned_tools', '["base64","base58","morse"]');
    final controller = SettingsController(
      store: store,
      language: AppLanguage.zhHans,
    );
    await pumpTools(tester, settings: controller);

    expect(find.byKey(const Key('tools-pinned')), findsOneWidget);
    expect(find.text('已置顶 3 / 3'), findsOneWidget);

    final pinUrl = find.byKey(const Key('tool-pin-url'));
    await tester.ensureVisible(pinUrl);
    await tester.pumpAndSettle();
    await tester.tap(pinUrl);
    await tester.pumpAndSettle();

    expect(find.text('每个页面最多置顶 3 项，可在设置页调整上限'), findsOneWidget);
    expect(controller.pinnedTools, ['base64', 'base58', 'morse']);
  });

  testWidgets('打开 Base64 工具：编码 / 解码 / 复制', (tester) async {
    await pumpTools(tester);

    await tester.tap(find.text('Base64 编解码'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('codec-input')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('codec-input')), 'hello');
    await tester.tap(find.byKey(const Key('codec-forward')));
    await tester.pumpAndSettle();
    expect(find.text('aGVsbG8='), findsOneWidget);

    // 反方向：把结果框的内容解码回输入框。
    await tester.enterText(find.byKey(const Key('codec-output')), 'aGVsbG8=');
    await tester.tap(find.byKey(const Key('codec-backward')));
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsOneWidget);

    // 清空两侧。
    await tester.tap(find.byKey(const Key('codec-clear')));
    await tester.pumpAndSettle();
    expect(find.text('aGVsbG8='), findsNothing);
  });

  testWidgets('空输入与非法输入都会给错误提示', (tester) async {
    await pumpTools(tester);

    await tester.tap(find.text('Base58 编解码'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('codec-forward')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('codec-error')), findsOneWidget);

    // Base58 字母表里没有 0 / O / I / l。
    await tester.enterText(find.byKey(const Key('codec-output')), '0OIl');
    await tester.tap(find.byKey(const Key('codec-backward')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('codec-error')), findsOneWidget);
  });

  testWidgets('JWT 工具解析 token 显示三段内容', (tester) async {
    await pumpTools(tester);

    await tester.tap(find.text('JWT 解析'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('jwt-input')),
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'
      '.eyJzdWIiOiIxIiwibmFtZSI6IuW8oOS4iSIsImV4cCI6MTcwMDAwMDAwMH0'
      '.c2ln',
    );
    await tester.tap(find.byKey(const Key('jwt-decode')));
    await tester.pumpAndSettle();

    expect(find.text('Header'), findsOneWidget);
    expect(find.text('Payload'), findsOneWidget);
    expect(find.text('Signature'), findsOneWidget);
    expect(find.textContaining('HS256'), findsWidgets);
    expect(find.textContaining('张三'), findsWidgets);
    expect(find.byKey(const Key('jwt-error')), findsNothing);
  });

  testWidgets('Hash 工具边输入边算出摘要，可切换大写', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'Hash');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hash 值计算'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hash-input')), findsOneWidget);
    expect(find.byKey(const Key('hash-empty')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('hash-input')), 'abc');
    await tester.pumpAndSettle();

    String value(String id) =>
        tester.widget<SelectableText>(find.byKey(Key('hash-result-$id'))).data!;

    expect(value('md5'), '900150983cd24fb0d6963f7d28e17f72');
    expect(value('md5-16'), '3cd24fb0d6963f7d');
    expect(
      value('sha256'),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
    expect(find.byKey(const Key('hash-empty')), findsNothing);

    // 切换大写后所有结果变成大写。
    await tester.tap(find.byKey(const Key('hash-uppercase')));
    await tester.pumpAndSettle();
    expect(value('md5'), '900150983CD24FB0D6963F7D28E17F72');

    // 点常用弱口令直接填入并算出摘要。
    await tester.tap(find.byKey(const Key('hash-pick-admin')));
    await tester.pumpAndSettle();
    expect(value('md5'), '21232F297A57A5A743894A0E4A801FC3');

    await tester.tap(find.byKey(const Key('hash-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hash-empty')), findsOneWidget);
  });

  testWidgets('工具页按分类分组，下拉筛选与右侧计数同步', (tester) async {
    await pumpTools(tester);

    // 搜索框与分类下拉外框同高、上下对齐。
    final searchRect = tester.getRect(find.byKey(const Key('tools-search')));
    final selectRect = tester.getRect(
      find.byKey(const Key('tools-category-box')),
    );
    expect(searchRect.height, 40);
    final borderRect = _searchBorderRect(tester, const Key('tools-search'));
    expect(borderRect.height, 40);
    expect(borderRect.top, selectRect.top);
    expect(borderRect.bottom, selectRect.bottom);
    expect(selectRect.height, searchRect.height);
    expect(selectRect.top, searchRect.top);
    expect(selectRect.bottom, searchRect.bottom);
    // 宽屏下拉宽度固定 220，与命令页一致。
    expect(selectRect.width, 220);

    // 应用总数用命令页同款徽标展示在标题旁；离线说明贴右。
    final titleRect = tester.getRect(find.byKey(const Key('tools-title')));
    final countRect = tester.getRect(find.byKey(const Key('tools-count')));
    expect((countRect.center.dy - titleRect.center.dy).abs(), lessThan(1.0));
    expect(countRect.left, greaterThan(titleRect.right));
    final offline = find.byKey(const Key('tools-offline'));
    expect(tester.widget<Text>(offline).textAlign, TextAlign.right);
    expect(tester.getTopRight(offline).dx, closeTo(1280 - 18, 1));

    // 分类分组标题带数量。
    expect(find.text('编解码'), findsWidgets);
    expect(find.text('( 13 )'), findsOneWidget);
    expect(find.text('( 23 )'), findsOneWidget);
    final list = find.byType(ListView).first;
    for (final label in [
      '( 4 )',
      '( 11 )',
      '( 7 )',
      '( 5 )',
      '( 31 )',
      '( 37 )',
      '( 9 )',
    ]) {
      await tester.dragUntilVisible(
        find.text(label),
        list,
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byKey(const Key('tools-count')), findsOneWidget);
    expect(
      (tester.widget<Text>(find.byKey(const Key('tools-count')))).data,
      '140 个应用',
    );

    // 分类名也参与搜索：输入「编解码」仍应列出全部工具。
    await tester.enterText(find.byKey(const Key('tools-search')), '编解码');
    await tester.pumpAndSettle();
    expect(find.text('Base64 编解码'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tools-search-clear')));
    await tester.pumpAndSettle();

    // 下拉里列出四个有工具的分类，选中编解码后只留 13 个。
    await tester.tap(find.byKey(const Key('tools-category')));
    await tester.pumpAndSettle();
    expect(find.text('全部分类'), findsWidgets);
    expect(find.text('加解密'), findsWidgets);
    expect(find.text('哈希'), findsWidgets);
    expect(find.text('值计算'), findsWidgets);
    expect(find.text('格式化'), findsWidgets);
    expect(find.text('生成器'), findsWidgets);
    expect(find.text('运维工具'), findsWidgets);
    expect(find.text('其他'), findsWidgets);
    await tester.tap(find.text('编解码').last);
    await tester.pumpAndSettle();
    expect(find.text('Base64 编解码'), findsOneWidget);
    expect(find.text('AES 加解密'), findsNothing);
    expect(
      (tester.widget<Text>(find.byKey(const Key('tools-count')))).data,
      '13 个应用',
    );
  });

  testWidgets('分类下拉与命令页同宽，选项与收起态都带图标', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      DevelopAssistantApp(
        settings: SettingsController(language: AppLanguage.zhHans),
      ),
    );
    await tester.pumpAndSettle();

    final commandSearch = tester.getRect(
      find.byKey(const Key('commands-search')),
    );
    final commandSelect = tester.getRect(
      find.byKey(const Key('commands-category-box')),
    );
    final commandBorder = _searchBorderRect(
      tester,
      const Key('commands-search'),
    );
    expect(commandSearch.height, 40);
    expect(commandSelect.height, commandSearch.height);
    expect(commandBorder.height, commandSearch.height);
    expect(commandBorder.top, commandSelect.top);
    expect(commandBorder.bottom, commandSelect.bottom);
    final commandWidth = commandSelect.width;
    expect(commandWidth, 220);

    await tester.tap(find.text('工具'));
    await tester.pumpAndSettle();
    final toolsSearch = tester.getRect(find.byKey(const Key('tools-search')));
    final toolsSelect = tester.getRect(
      find.byKey(const Key('tools-category-box')),
    );
    final toolsBorder = _searchBorderRect(tester, const Key('tools-search'));
    expect(toolsSearch.height, commandSearch.height);
    expect(toolsSelect.height, commandSelect.height);
    expect(toolsBorder.height, commandBorder.height);
    expect(toolsSearch.top, commandSearch.top);
    expect(toolsSelect.top, commandSelect.top);
    expect(toolsBorder.top, commandBorder.top);
    expect(toolsBorder.bottom, toolsSelect.bottom);
    final toolsWidth = toolsSelect.width;
    expect(toolsWidth, commandWidth);

    // 收起态显示「全部分类」并带图标。
    final select = find.byKey(const Key('tools-category'));
    expect(
      find.descendant(of: select, matching: find.byIcon(Icons.apps_rounded)),
      findsOneWidget,
    );

    await tester.tap(select);
    await tester.pumpAndSettle();

    // 菜单每一项都配了对应图标。
    final expected = <String, IconData>{
      'all': Icons.apps_rounded,
      'codec': Icons.swap_horiz_rounded,
      'crypto': Icons.enhanced_encryption_rounded,
      'hash': Icons.fingerprint_rounded,
      'value': Icons.calculate_rounded,
      'formatter': Icons.auto_fix_high_rounded,
      'generator': Icons.auto_awesome_rounded,
      'network': Icons.lan_rounded,
      'ops': Icons.miscellaneous_services_rounded,
      'other': Icons.widgets_rounded,
    };
    for (final entry in expected.entries) {
      final item = find.byKey(Key('tools-category-item-${entry.key}'));
      expect(item, findsOneWidget);
      expect(
        find.descendant(of: item, matching: find.byIcon(entry.value)),
        findsOneWidget,
      );
    }

    // 选中「编解码」后收起态图标同步切换，计数也跟着筛选。
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('tools-category-item-codec')),
        matching: find.text('编解码'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<DropdownButton<ToolCategory?>>(select).value,
      ToolCategory.codec,
    );
    expect(
      (tester.widget<Text>(find.byKey(const Key('tools-count')))).data,
      '13 个应用',
    );
    expect(
      find.descendant(
        of: select,
        matching: find.byIcon(Icons.swap_horiz_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets('桌面端紧凑密度下搜索框与分类下拉下边框对齐', (tester) async {
    // Windows / macOS / Linux 的默认紧凑密度下，InputDecorator 曾按内容
    // 收缩边框容器，导致可见边框只有 32 高、下边框比分类下拉高一截。
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      await pumpTools(tester);

      void expectAligned(String prefix) {
        final selectRect = tester.getRect(
          find.byKey(Key('$prefix-category-box')),
        );
        final borderRect = _searchBorderRect(tester, Key('$prefix-search'));
        expect(borderRect.height, 40);
        expect(borderRect.top, selectRect.top);
        expect(borderRect.bottom, selectRect.bottom);
      }

      expectAligned('tools');

      await tester.tap(find.text('命令'));
      await tester.pumpAndSettle();
      expectAligned('commands');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('BCC 校验页支持 HEX / 文本与期望值比对', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'BCC');
    await tester.pumpAndSettle();
    await tester.tap(find.text('BCC 校验'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('bcc-input')),
      '01 03 00 00 00 02',
    );
    await tester.pumpAndSettle();
    String value(String id) =>
        tester.widget<SelectableText>(find.byKey(Key('bcc-result-$id'))).data!;
    expect(value('hex'), '00');
    expect(value('len'), '6 字节');

    // 填入期望值自动比对。
    await tester.enterText(find.byKey(const Key('bcc-expected')), '0x00');
    await tester.pumpAndSettle();
    expect(find.text('✓ 校验通过'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('bcc-expected')), 'FF');
    await tester.pumpAndSettle();
    expect(find.textContaining('校验不通过'), findsOneWidget);

    // 切换 ASCII 输入。
    await tester.tap(find.byKey(const Key('bcc-mode-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('bcc-input')), 'ABC');
    await tester.pumpAndSettle();
    expect(value('hex'), '40');

    await tester.tap(find.byKey(const Key('bcc-clear')));
    await tester.pumpAndSettle();
    expect(find.text('输入内容后自动计算'), findsOneWidget);
  });

  testWidgets('LRC 校验页支持补码 / 累加和切换', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'LRC');
    await tester.pumpAndSettle();
    await tester.tap(find.text('LRC 校验'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('lrc-input')),
      '01 03 04 02 00 01 00',
    );
    await tester.pumpAndSettle();
    String hex() => tester
        .widget<SelectableText>(find.byKey(const Key('lrc-result-hex')))
        .data!;
    expect(hex(), 'F5');

    await tester.tap(find.byKey(const Key('lrc-algo-1')));
    await tester.pumpAndSettle();
    expect(hex(), '0B');
  });

  testWidgets('CRC 校验页切换算法实时重算', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'CRC');
    await tester.pumpAndSettle();
    await tester.tap(find.text('CRC 校验'));
    await tester.pumpAndSettle();

    // 切到 ASCII 输入，输入标准测试串 123456789。
    await tester.tap(find.byKey(const Key('crc-mode-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('crc-input')), '123456789');
    await tester.pumpAndSettle();
    String hex() => tester
        .widget<SelectableText>(find.byKey(const Key('crc-result-hex')))
        .data!;
    expect(hex(), '4B37');

    // 快捷切换算法：CRC-16/CCITT-FALSE -> 29B1。
    await tester.tap(find.byKey(const Key('crc-algo-quick-1')));
    await tester.pumpAndSettle();
    expect(hex(), '29B1');
    expect(find.textContaining('x16 + x12 + x5 + 1'), findsOneWidget);
  });

  testWidgets('补码计算页编码与解码互转', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), '补码');
    await tester.pumpAndSettle();
    await tester.tap(find.text('原码/反码/补码计算'));
    await tester.pumpAndSettle();

    String value(String id) => tester
        .widget<SelectableText>(find.byKey(Key('complement-result-$id')))
        .data!;

    await tester.enterText(find.byKey(const Key('complement-input')), '-5');
    await tester.pumpAndSettle();
    expect(value('sm'), '10000101');
    expect(value('oc'), '11111010');
    expect(value('tc'), '11111011');
    expect(value('hex'), '0xFB');

    // -128 只有补码能表示。
    await tester.enterText(find.byKey(const Key('complement-input')), '-128');
    await tester.pumpAndSettle();
    expect(value('tc'), '10000000');
    expect(find.textContaining('超出原码'), findsWidgets);

    // 切到解码：补码十六进制 FB -> -5。
    await tester.tap(find.byKey(const Key('complement-mode-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('complement-kind-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('complement-input')), 'FB');
    await tester.pumpAndSettle();
    expect(value('dec'), '-5');
    expect(value('hex'), '0xFB');
  });

  testWidgets('PPI 计算页实时给出结果与预设', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'PPI');
    await tester.pumpAndSettle();
    await tester.tap(find.text('PPI 计算'));
    await tester.pumpAndSettle();

    String std() =>
        tester.widget<Text>(find.byKey(const Key('ppi-result-std'))).data!;
    expect(std(), '400.53');
    expect(find.text('9:16'), findsOneWidget);
    expect(find.text('2,073,600 (2.07 MP)'), findsOneWidget);

    // 改成 1920×1080 @ 24″ 显示器。
    await tester.enterText(find.byKey(const Key('ppi-width')), '1920');
    await tester.enterText(find.byKey(const Key('ppi-height')), '1080');
    await tester.enterText(find.byKey(const Key('ppi-diag')), '24');
    await tester.pumpAndSettle();
    expect(std(), '91.79');
    expect(find.text('16:9'), findsOneWidget);

    // 非法尺寸给出错误。
    await tester.enterText(find.byKey(const Key('ppi-diag')), '0');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ppi-error')), findsOneWidget);
  });

  testWidgets('SHA3 页计算 SHA3 家族与自定义长度 SHAKE', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'SHA3');
    await tester.pumpAndSettle();
    await tester.tap(find.text('SHA3 / SHAKE 哈希'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('sha3-input')), 'abc');
    await tester.pumpAndSettle();
    String value(String id) =>
        tester.widget<SelectableText>(find.byKey(Key('sha3-result-$id'))).data!;
    expect(
      value('sha3_256'),
      '3a985da74fe225b2045c172d6bd390bd855f086e3e9d525b46bfe24511431532',
    );
    expect(value('shake128').length, 64);

    // 输出长度必须是 8 的倍数。
    await tester.enterText(find.byKey(const Key('sha3-shake-bits')), '100');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sha3-shake-error')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('sha3-shake-bits')), '512');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sha3-shake-error')), findsNothing);
    expect(value('shake128').length, 128);
    expect(value('shake256').length, 128);

    // 大写展示。
    await tester.tap(find.byKey(const Key('sha3-uppercase')));
    await tester.pumpAndSettle();
    expect(value('sha3_224'), value('sha3_224').toUpperCase());
  });

  testWidgets('Keccak 页计算原始 Keccak 摘要', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'Keccak');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keccak 哈希'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('keccak-input')), 'abc');
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SelectableText>(
            find.byKey(const Key('keccak-result-keccak_256')),
          )
          .data,
      '4e03657aea45a94fc7d47ba826c8d667c0d1e6e33a64a036ec44f58fa12d6c45',
    );
  });

  testWidgets('HMAC 页随密钥与内容实时重算', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'HMAC');
    await tester.pumpAndSettle();
    await tester.tap(find.text('HMAC 计算'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('hmac-input')),
      'The quick brown fox jumps over the lazy dog',
    );
    await tester.enterText(find.byKey(const Key('hmac-key')), 'key');
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SelectableText>(find.byKey(const Key('hmac-result-sha256')))
          .data,
      'f7bc83f430538424b13298e6aa6fb143ef4d59a14946175997479dbc2d1a3cd8',
    );
    expect(
      tester
          .widget<SelectableText>(find.byKey(const Key('hmac-result-sha3')))
          .data!
          .length,
      128,
    );
  });

  testWidgets('PBKDF2 页实时派生密钥并可切换大写', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'PBKDF2');
    await tester.pumpAndSettle();
    await tester.tap(find.text('PBKDF2 派生密钥'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('pbkdf2-input')), 'password');
    await tester.enterText(find.byKey(const Key('pbkdf2-salt')), 'salt');
    await tester.enterText(find.byKey(const Key('pbkdf2-iter')), '1');
    await tester.enterText(find.byKey(const Key('pbkdf2-key-len')), '256');
    await tester.pumpAndSettle();

    String result() => tester
        .widget<TextField>(find.byKey(const Key('pbkdf2-result')))
        .controller!
        .text;
    const expected =
        '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b';
    expect(result(), expected);

    await tester.tap(find.byKey(const Key('pbkdf2-uppercase')));
    await tester.pumpAndSettle();
    expect(result(), expected.toUpperCase());

    await tester.tap(find.byKey(const Key('pbkdf2-clear')));
    await tester.pumpAndSettle();
    expect(result(), isEmpty);
  });

  testWidgets('Scrypt 页校验口令并按 N/r/p 派生密钥', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'Scrypt');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scrypt 派生密钥'));
    await tester.pumpAndSettle();

    // 空口令时点计算给出错误。
    await tester.tap(find.byKey(const Key('scrypt-compute')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('scrypt-error')), findsOneWidget);
    expect(find.textContaining('请输入口令'), findsOneWidget);

    // 切到最小 N=1024，避免默认 16384 在测试里耗时过长。
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('scrypt-n')),
        matching: find.byType(DropdownButton<int>),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('1024 (2^10)').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('scrypt-password')),
      'password',
    );
    await tester.enterText(find.byKey(const Key('scrypt-salt')), 'NaCl');
    await tester.tap(find.byKey(const Key('scrypt-compute')));
    await tester.pumpAndSettle();

    String result() => tester
        .widget<TextField>(find.byKey(const Key('scrypt-result')))
        .controller!
        .text;
    expect(find.byKey(const Key('scrypt-error')), findsNothing);
    expect(result(), hasLength(64));

    await tester.tap(find.byKey(const Key('scrypt-uppercase')));
    await tester.pumpAndSettle();
    expect(result(), result().toUpperCase());

    await tester.tap(find.byKey(const Key('scrypt-clear')));
    await tester.pumpAndSettle();
    expect(result(), isEmpty);
  });

  testWidgets('HKDF 页按 RFC 5869 派生密钥', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'HKDF');
    await tester.pumpAndSettle();
    await tester.tap(find.text('HKDF 派生密钥'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('hkdf-compute')));
    await tester.pumpAndSettle();
    expect(find.textContaining('IKM 不能为空'), findsOneWidget);

    // 切到 HEX 输入并填入 RFC 5869 A.1 向量。
    await tester.tap(find.byKey(const Key('hkdf-format-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('hkdf-ikm')), '0b' * 22);
    await tester.enterText(
      find.byKey(const Key('hkdf-salt')),
      '000102030405060708090a0b0c',
    );
    await tester.enterText(
      find.byKey(const Key('hkdf-info')),
      'f0f1f2f3f4f5f6f7f8f9',
    );
    await tester.enterText(find.byKey(const Key('hkdf-out-len')), '42');
    await tester.pumpAndSettle();

    String result() => tester
        .widget<TextField>(find.byKey(const Key('hkdf-result')))
        .controller!
        .text;
    expect(find.byKey(const Key('hkdf-error')), findsNothing);
    expect(
      result(),
      '3cb25f25faacd57a90434f64d0362f2a2d2d0a90cf1a5a4c5db02d56ecc4c5bf'
      '34007208d5b887185865',
    );

    await tester.tap(find.byKey(const Key('hkdf-clear')));
    await tester.pumpAndSettle();
    expect(result(), isEmpty);
  });

  testWidgets('BCrypt 页生成随机盐哈希并校验口令', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'BCrypt');
    await tester.pumpAndSettle();
    await tester.tap(find.text('BCrypt').last);
    await tester.pumpAndSettle();

    // 切到成本 4，避免默认 10 在测试里耗时过长。
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('bcrypt-cost')),
        matching: find.byType(DropdownButton<int>),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('4').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('bcrypt-password')),
      'password',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bcrypt-generate')));
    await tester.pumpAndSettle();

    String result() => tester
        .widget<TextField>(find.byKey(const Key('bcrypt-result')))
        .controller!
        .text;
    final hash = result();
    expect(hash, matches(RegExp(r'^\$2b\$04\$[./0-9A-Za-z]{53}$')));
    expect(hash.length, 60);
    expect(find.byKey(const Key('bcrypt-error')), findsNothing);

    // 校验通过。
    await tester.enterText(
      find.byKey(const Key('bcrypt-verify-password')),
      'password',
    );
    await tester.enterText(find.byKey(const Key('bcrypt-verify-hash')), hash);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bcrypt-verify-btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bcrypt-match')), findsOneWidget);
    expect(find.textContaining('校验通过'), findsOneWidget);

    // 换错误口令 → 不匹配。
    await tester.enterText(
      find.byKey(const Key('bcrypt-verify-password')),
      'wrong',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bcrypt-verify-btn')));
    await tester.pumpAndSettle();
    expect(find.textContaining('校验失败: 口令与哈希不匹配'), findsOneWidget);

    // 切回默认成本 10 → 给出成本因子不同的提示。
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('bcrypt-cost')),
        matching: find.byType(DropdownButton<int>),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('10').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bcrypt-cost-hint')), findsOneWidget);

    // 清除后结果与校验状态都清空。
    await tester.tap(find.byKey(const Key('bcrypt-clear')));
    await tester.pumpAndSettle();
    expect(result(), isEmpty);
    expect(find.byKey(const Key('bcrypt-match')), findsNothing);
  });

  testWidgets('CMAC 页计算 AES-CMAC 并支持 HEX 输入与大写', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'CMAC');
    await tester.pumpAndSettle();
    await tester.tap(find.text('CMAC 计算').last);
    await tester.pumpAndSettle();

    // 空密钥点击计算给出提示。
    await tester.tap(find.byKey(const Key('cmac-compute')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cmac-error')), findsOneWidget);
    expect(find.text('密钥不能为空'), findsOneWidget);

    // 切到 HEX 输入 RFC 4493 单块向量。
    await tester.tap(find.byKey(const Key('cmac-format-1')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('cmac-message')),
      '6bc1bee22e409f96e93d7e117393172a',
    );
    await tester.enterText(
      find.byKey(const Key('cmac-key')),
      '2b7e151628aed2a6abf7158809cf4f3c',
    );
    await tester.pumpAndSettle();

    String result() => tester
        .widget<TextField>(find.byKey(const Key('cmac-result')))
        .controller!
        .text;
    const expected = '070a16b46b4d4144f79bdd9dd04a287c';
    expect(find.byKey(const Key('cmac-error')), findsNothing);
    expect(result(), expected);

    await tester.tap(find.byKey(const Key('cmac-uppercase')));
    await tester.pumpAndSettle();
    expect(result(), expected.toUpperCase());

    // 密钥位数切到 AES-192 但密钥仍是 16 字节 → 长度错误。
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('cmac-bits')),
        matching: find.byType(DropdownButton<int>),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('AES-192').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cmac-error')), findsOneWidget);
    expect(find.textContaining('48 个十六进制字符'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cmac-clear')));
    await tester.pumpAndSettle();
    expect(result(), isEmpty);
  });

  testWidgets('KMAC 页按 SP 800-185 计算 KMAC128 输出', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'KMAC');
    await tester.pumpAndSettle();
    await tester.tap(find.text('KMAC 计算').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('kmac-compute')));
    await tester.pumpAndSettle();
    expect(find.text('密钥不能为空'), findsOneWidget);

    final keyHex = List<String>.generate(
      32,
      (i) => (0x40 + i).toRadixString(16).padLeft(2, '0'),
    ).join();
    await tester.enterText(find.byKey(const Key('kmac-key')), keyHex);
    await tester.enterText(find.byKey(const Key('kmac-message')), '00010203');
    await tester.pumpAndSettle();

    String result() => tester
        .widget<TextField>(find.byKey(const Key('kmac-result')))
        .controller!
        .text;
    expect(find.byKey(const Key('kmac-error')), findsNothing);
    expect(
      result(),
      'e5780b0d3ea6f7d3a429c5706aa43a00fadbd7d49628839e3187243f456ee14e',
    );

    await tester.enterText(
      find.byKey(const Key('kmac-custom')),
      'My Tagged Application',
    );
    await tester.pumpAndSettle();
    expect(
      result(),
      '3b1fba963cd8b0b59e8c1a6d71888b7143651af8ba0a7070c0979e2811324aa5',
    );

    await tester.tap(find.byKey(const Key('kmac-xof')));
    await tester.pumpAndSettle();
    expect(
      result(),
      '31a44527b4ed9f5c6101d11de6d26f0620aa5c341def41299657fe9df1a3b16c',
    );

    await tester.enterText(find.byKey(const Key('kmac-out-len')), '0');
    await tester.pumpAndSettle();
    expect(find.textContaining('1 - 8192'), findsOneWidget);

    await tester.tap(find.byKey(const Key('kmac-clear')));
    await tester.pumpAndSettle();
    expect(result(), isEmpty);
  });

  testWidgets('AES 加解密页能加密再解密回原文', (tester) async {
    await pumpTools(tester);

    // 搜索直达，避免滚动找卡片。
    await tester.enterText(find.byKey(const Key('tools-search')), 'AES');
    await tester.pumpAndSettle();
    await tester.tap(find.text('AES 加解密'));
    await tester.pumpAndSettle();

    const key = '1234567890123456';
    const iv = 'abcdefghijklmnop';
    await tester.enterText(find.byKey(const Key('cipher-input')), 'hello AES');
    await tester.enterText(find.byKey(const Key('cipher-key')), key);
    await tester.enterText(find.byKey(const Key('cipher-iv')), iv);
    await tester.tap(find.byKey(const Key('cipher-encrypt')));
    await tester.pumpAndSettle();

    String output() => tester
        .widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('cipher-output')),
            matching: find.byType(TextField),
          ),
        )
        .controller!
        .text;

    expect(find.byKey(const Key('cipher-error')), findsNothing);
    final cipherText = output();
    expect(cipherText, isNotEmpty);
    expect(base64Decode(cipherText), isNotEmpty);

    // 把密文放回输入框，解密应还原明文。
    await tester.enterText(find.byKey(const Key('cipher-input')), cipherText);
    await tester.tap(find.byKey(const Key('cipher-decrypt')));
    await tester.pumpAndSettle();
    expect(output(), 'hello AES');
  });

  testWidgets('密钥长度不对时给出错误提示', (tester) async {
    await pumpTools(tester);
    await tester.enterText(find.byKey(const Key('tools-search')), 'AES');
    await tester.pumpAndSettle();
    await tester.tap(find.text('AES 加解密'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('cipher-input')), 'hello');
    await tester.enterText(find.byKey(const Key('cipher-key')), 'short');
    await tester.tap(find.byKey(const Key('cipher-encrypt')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('cipher-error')), findsOneWidget);
    expect(find.textContaining('16 / 24 / 32'), findsWidgets);
  });

  testWidgets('凯撒密码页能加密再解密回原文', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), '凯撒');
    await tester.pumpAndSettle();
    await tester.tap(find.text('凯撒密码'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('text-cipher-input')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('text-cipher-input')), 'Hello');
    await tester.enterText(find.byKey(const Key('text-cipher-param')), '3');
    await tester.tap(find.byKey(const Key('text-cipher-encrypt')));
    await tester.pumpAndSettle();

    String output() => tester
        .widget<TextField>(find.byKey(const Key('text-cipher-output')))
        .controller!
        .text;

    expect(find.byKey(const Key('text-cipher-error')), findsNothing);
    expect(output(), 'Khoor');

    // 解密同样的内容应还原（密文填回内容框）。
    await tester.enterText(find.byKey(const Key('text-cipher-input')), 'Khoor');
    await tester.tap(find.byKey(const Key('text-cipher-decrypt')));
    await tester.pumpAndSettle();
    expect(output(), 'Hello');
  });

  testWidgets('位移量非整数时给出错误提示', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), '凯撒');
    await tester.pumpAndSettle();
    await tester.tap(find.text('凯撒密码'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('text-cipher-input')), 'abc');
    await tester.enterText(find.byKey(const Key('text-cipher-param')), 'x');
    await tester.tap(find.byKey(const Key('text-cipher-encrypt')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('text-cipher-error')), findsOneWidget);
  });

  testWidgets('TEA 加解密页能加密再解密回原文', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'TEA');
    await tester.pumpAndSettle();
    await tester.tap(find.text('TEA 加解密').first);
    await tester.pumpAndSettle();

    String output() => tester
        .widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('cipher-output')),
            matching: find.byType(TextField),
          ),
        )
        .controller!
        .text;

    await tester.enterText(find.byKey(const Key('cipher-input')), 'hello TEA');
    await tester.enterText(
      find.byKey(const Key('cipher-key')),
      '1234567890123456',
    );
    await tester.enterText(find.byKey(const Key('cipher-iv')), 'abcdefgh');
    await tester.tap(find.byKey(const Key('cipher-encrypt')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('cipher-error')), findsNothing);
    final cipherText = output();
    expect(cipherText, isNotEmpty);

    await tester.enterText(find.byKey(const Key('cipher-input')), cipherText);
    await tester.tap(find.byKey(const Key('cipher-decrypt')));
    await tester.pumpAndSettle();
    expect(output(), 'hello TEA');
  });

  testWidgets('XXTEA 页能加密再解密回原文', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'XXTEA');
    await tester.pumpAndSettle();
    await tester.tap(find.text('XXTEA 加解密'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('xxtea-input')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('xxtea-input')), 'hello XXTEA');
    await tester.enterText(
      find.byKey(const Key('xxtea-key')),
      '1234567890123456',
    );
    await tester.tap(find.byKey(const Key('xxtea-encrypt')));
    await tester.pumpAndSettle();

    String output() => tester
        .widget<TextField>(find.byKey(const Key('xxtea-output')))
        .controller!
        .text;

    expect(find.byKey(const Key('xxtea-error')), findsNothing);
    final cipherText = output();
    expect(base64Decode(cipherText), isNotEmpty);

    await tester.enterText(find.byKey(const Key('xxtea-input')), cipherText);
    await tester.tap(find.byKey(const Key('xxtea-decrypt')));
    await tester.pumpAndSettle();
    expect(output(), 'hello XXTEA');
  });

  testWidgets('RSA 页能用 PEM 密钥加密再解密', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'RSA');
    await tester.pumpAndSettle();
    await tester.tap(find.text('RSA 加解密'));
    await tester.pumpAndSettle();

    final publicPem = File('test/fixtures/rsa_public.pem').readAsStringSync();
    final privatePem = File('test/fixtures/rsa_private.pem').readAsStringSync();

    String output() => tester
        .widget<TextField>(find.byKey(const Key('rsa-output')))
        .controller!
        .text;

    await tester.enterText(find.byKey(const Key('rsa-input')), 'hello RSA');
    await tester.enterText(find.byKey(const Key('rsa-public-key')), publicPem);
    await tester.tap(find.byKey(const Key('rsa-encrypt')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('rsa-error')), findsNothing);
    final cipherText = output();
    expect(base64Decode(cipherText).length, 256);

    await tester.enterText(find.byKey(const Key('rsa-input')), cipherText);
    await tester.enterText(
      find.byKey(const Key('rsa-private-key')),
      privatePem,
    );
    await tester.tap(find.byKey(const Key('rsa-decrypt')));
    await tester.pumpAndSettle();
    expect(output(), 'hello RSA');
  });

  testWidgets('SM2 页能生成密钥对并加解密', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'SM2');
    await tester.pumpAndSettle();
    await tester.tap(find.text('SM2 加解密'));
    await tester.pumpAndSettle();

    String fieldText(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

    await tester.tap(find.byKey(const Key('sm2-generate')));
    await tester.pumpAndSettle();
    expect(fieldText('sm2-private-key').length, 64);
    expect(fieldText('sm2-public-key').startsWith('04'), isTrue);

    await tester.enterText(find.byKey(const Key('sm2-input')), 'hello SM2');
    await tester.tap(find.byKey(const Key('sm2-encrypt')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sm2-error')), findsNothing);

    final cipherText = fieldText('sm2-output');
    expect(cipherText.length, (64 + 32 + 'hello SM2'.length) * 2);

    await tester.enterText(find.byKey(const Key('sm2-input')), cipherText);
    await tester.tap(find.byKey(const Key('sm2-decrypt')));
    await tester.pumpAndSettle();
    expect(fieldText('sm2-output'), 'hello SM2');
  });

  testWidgets('ZUC 页能加密再解密回原文（HEX 输出）', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'ZUC');
    await tester.pumpAndSettle();
    await tester.tap(find.text('ZUC 加解密'));
    await tester.pumpAndSettle();

    String fieldText(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

    await tester.enterText(find.byKey(const Key('zuc-input')), 'hello ZUC');
    await tester.enterText(
      find.byKey(const Key('zuc-key')),
      '000102030405060708090a0b0c0d0e0f',
    );
    await tester.enterText(
      find.byKey(const Key('zuc-iv')),
      '0f0e0d0c0b0a09080706050403020100',
    );
    await tester.tap(find.byKey(const Key('zuc-encrypt')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('zuc-error')), findsNothing);
    final cipherText = fieldText('zuc-output');
    expect(cipherText.length, 'hello ZUC'.length * 2);

    await tester.enterText(find.byKey(const Key('zuc-input')), cipherText);
    await tester.tap(find.byKey(const Key('zuc-decrypt')));
    await tester.pumpAndSettle();
    expect(fieldText('zuc-output'), 'hello ZUC');
  });

  testWidgets('SM9 页能生成主密钥、提取用户私钥并加解密', (tester) async {
    await pumpTools(tester);

    await tester.enterText(find.byKey(const Key('tools-search')), 'SM9');
    await tester.pumpAndSettle();
    await tester.tap(find.text('SM9 标识密码'));
    await tester.pumpAndSettle();

    String fieldText(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

    await tester.tap(find.byKey(const Key('sm9-generate')));
    await tester.pumpAndSettle();
    expect(fieldText('sm9-master-key').length, 64);
    expect(fieldText('sm9-public-key').startsWith('04'), isTrue);
    expect(fieldText('sm9-public-key').length, 130);

    await tester.enterText(
      find.byKey(const Key('sm9-id')),
      'Alice@example.com',
    );
    await tester.enterText(find.byKey(const Key('sm9-input')), 'hello SM9');
    await tester.tap(find.byKey(const Key('sm9-encrypt')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sm9-error')), findsNothing);
    final cipherText = fieldText('sm9-output');

    await tester.tap(find.byKey(const Key('sm9-extract')));
    await tester.pumpAndSettle();
    expect(fieldText('sm9-user-key').length, 258);

    await tester.enterText(find.byKey(const Key('sm9-input')), cipherText);
    await tester.tap(find.byKey(const Key('sm9-decrypt')));
    await tester.pumpAndSettle();
    expect(fieldText('sm9-output'), 'hello SM9');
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
