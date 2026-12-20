import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpTools(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      DevelopAssistantApp(
        settings: SettingsController(language: AppLanguage.zhHans),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('工具'));
    await tester.pumpAndSettle();
  }

  Future<void> openTool(WidgetTester tester, String query, String name) async {
    await tester.enterText(find.byKey(const Key('tools-search')), query);
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  String selectable(WidgetTester tester, String key) =>
      tester.widget<SelectableText>(find.byKey(Key(key))).data!;

  String fieldText(WidgetTester tester, String key) =>
      tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

  testWidgets('CIDR 计算器：预设与非法输入', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'CIDR', 'CIDR 计算器');

    expect(selectable(tester, 'cidr-network'), '192.168.1.0');
    expect(selectable(tester, 'cidr-usable'), '254');

    await tester.tap(find.byKey(const Key('cidr-preset-0')));
    await tester.pumpAndSettle();
    expect(selectable(tester, 'cidr-network'), '10.0.0.0');
    expect(selectable(tester, 'cidr-total'), '16777216');

    await tester.enterText(find.byKey(const Key('cidr-input')), 'bad');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cidr-error')), findsOneWidget);
  });

  testWidgets('Chmod 权限：解析、勾选与命令生成', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'chmod', 'Chmod 权限');

    expect(selectable(tester, 'chmod-numeric'), '755');
    expect(selectable(tester, 'chmod-ls'), 'rwxr-xr-x');
    expect(selectable(tester, 'chmod-command'), 'chmod 755 file');

    await tester.enterText(find.byKey(const Key('chmod-filename')), 'run.sh');
    await tester.pumpAndSettle();
    expect(selectable(tester, 'chmod-command'), 'chmod 755 run.sh');

    await tester.tap(find.byKey(const Key('chmod-user-x')));
    await tester.pumpAndSettle();
    expect(selectable(tester, 'chmod-numeric'), '655');

    await tester.enterText(find.byKey(const Key('chmod-parse-input')), '4755');
    await tester.pumpAndSettle();
    expect(selectable(tester, 'chmod-numeric'), '4755');
    expect(selectable(tester, 'chmod-ls'), 'rwsr-xr-x');
    expect(find.byKey(const Key('chmod-notice')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('chmod-parse-input')), 'xyz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chmod-notice')), findsOneWidget);
  });

  testWidgets('BDP 计算页：默认结果、预设与错误提示', (tester) async {
    await pumpTools(tester);
    await openTool(tester, '带宽时延积', '带宽时延积 (BDP)');

    expect(selectable(tester, 'bdp-bits'), '4.00 Mbit');
    expect(selectable(tester, 'bdp-bytes'), '488.28 KiB');
    expect(selectable(tester, 'bdp-inflight'), '343');
    expect(selectable(tester, 'bdp-scale-needed'), '需要');
    expect(selectable(tester, 'bdp-scale-factor'), '3');

    await tester.tap(find.byKey(const Key('bdp-preset-1')));
    await tester.pumpAndSettle();
    expect(selectable(tester, 'bdp-bits'), '1.00 Mbit');
    expect(selectable(tester, 'bdp-scale-factor'), '1');

    await tester.enterText(find.byKey(const Key('bdp-rtt')), 'abc');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bdp-error')), findsOneWidget);
  });

  testWidgets('NVR 存储页：默认容量、预设与错误提示', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'NVR', 'NVR 存储计算');

    expect(selectable(tester, 'nvr-hour'), '1.8 GB');
    expect(selectable(tester, 'nvr-day'), '43.2 GB');
    expect(selectable(tester, 'nvr-raw'), '5.18 TB');
    expect(selectable(tester, 'nvr-total'), '5.7 TB');
    expect(selectable(tester, 'nvr-disks'), '2 × 4 TB');
    expect(selectable(tester, 'nvr-spare'), '2.3 TB');

    await tester.tap(find.byKey(const Key('nvr-preset-3')));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'nvr-cameras'), '4');
    expect(fieldText(tester, 'nvr-bitrate'), '12');
    expect(selectable(tester, 'nvr-disks'), '1 × 4 TB');

    await tester.enterText(find.byKey(const Key('nvr-cameras')), '0');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('nvr-error')), findsOneWidget);
  });

  testWidgets('RAID 容量页：默认 RAID5、预设与错误提示', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'RAID', 'RAID 容量计算');

    expect(selectable(tester, 'raid-usable'), '12 TB');
    expect(selectable(tester, 'raid-raw'), '16 TB');
    expect(selectable(tester, 'raid-tib'), '10.91 TiB');
    expect(selectable(tester, 'raid-util'), '75%');
    expect(selectable(tester, 'raid-data'), '3');
    expect(selectable(tester, 'raid-parity'), '1');
    expect(selectable(tester, 'raid-tolerance'), '可坏 1 块盘');

    await tester.enterText(find.byKey(const Key('raid-spare')), '5');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('raid-error')), findsOneWidget);

    await tester.tap(find.byKey(const Key('raid-preset-1')));
    await tester.pumpAndSettle();
    expect(selectable(tester, 'raid-usable'), '48 TB');
    expect(selectable(tester, 'raid-tolerance'), '可坏 2 块盘');
  });

  testWidgets('正则表达式页：预设填充、匹配与非法正则', (tester) async {
    await pumpTools(tester);
    await openTool(tester, '正则', '正则表达式');

    expect(find.byKey(const Key('regex-preset')), findsOneWidget);
    await tester.tap(find.byKey(const Key('regex-fill-sample')));
    await tester.pumpAndSettle();
    expect(
      fieldText(tester, 'regex-content'),
      contains('zhangsan@example.com'),
    );

    await tester.enterText(find.byKey(const Key('regex-pattern')), r'^\d+$');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('regex-summary')), findsWidgets);
    expect(find.textContaining('12345'), findsWidgets);

    await tester.enterText(find.byKey(const Key('regex-pattern')), '[');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('regex-error')), findsOneWidget);

    await tester.tap(find.byKey(const Key('regex-clear-content')));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'regex-content'), isEmpty);
  });

  testWidgets('WebSocket 调试页：地址校验与未连接发送提示', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'WebSocket', 'WebSocket 调试');

    expect(find.byKey(const Key('ws-status')), findsOneWidget);
    expect(find.byKey(const Key('ws-log')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('ws-url')),
      'ftp://example.com',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ws-connect')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ws-url-error')), findsOneWidget);

    await tester.tap(find.byKey(const Key('ws-send')));
    await tester.pump();
    expect(find.text('请先连接'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('CSS 配色页：色板搜索、格式切换与点击复制', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpTools(tester);
    await openTool(tester, '配色', 'CSS 配色');

    expect(find.byKey(const Key('color-grid')), findsOneWidget);
    expect(find.byKey(const Key('color-count')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('color-search')), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('color-empty')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('color-search')), '妃色');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('color-grid')), findsOneWidget);

    await tester.tap(find.byKey(const Key('color-type-rgba')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Slider>(find.byKey(const Key('color-opacity'))).onChanged,
      isNotNull,
    );
    await tester.tap(find.byKey(const Key('color-type-hex1')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Slider>(find.byKey(const Key('color-opacity'))).onChanged,
      isNull,
    );

    final firstCard = find
        .descendant(
          of: find.byKey(const Key('color-grid')),
          matching: find.byType(InkWell),
        )
        .first;
    await tester.tap(firstCard);
    await tester.pumpAndSettle();
    expect(copied, isNotEmpty);
    expect(copied.last, startsWith('#'));
    expect(find.text('复制到粘贴板成功'), findsOneWidget);
  });

  testWidgets('番茄时钟页：从工具墙打开并切换阶段', (tester) async {
    await pumpTools(tester);
    await openTool(tester, '番茄', '番茄时钟');

    expect(find.byKey(const Key('pomodoro-stage')), findsOneWidget);
    expect(fieldText(tester, 'pomodoro-work-minutes'), '25');
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-clock'))).data,
      '25:00',
    );

    await tester.enterText(find.byKey(const Key('pomodoro-work-minutes')), '1');
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-clock'))).data,
      '01:00',
    );

    await tester.tap(find.byKey(const Key('pomodoro-phase-short')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-clock'))).data,
      '05:00',
    );
  });
  testWidgets('时间戳转换页：输入、快捷时间与错误提示', (tester) async {
    await pumpTools(tester);
    await openTool(tester, '时间戳', '时间戳转换');

    await tester.enterText(find.byKey(const Key('time-input')), '1578193445');
    await tester.pumpAndSettle();
    expect(selectable(tester, 'time-ts10'), '1578193445');
    expect(selectable(tester, 'time-ts13'), '1578193445000');
    expect(selectable(tester, 'time-iso'), '2020-01-05T03:04:05.000Z');
    expect(selectable(tester, 'time-utc'), 'Sun, 05 Jan 2020 03:04:05 GMT');
    expect(selectable(tester, 'time-glonass'), '2020-01-05 06:04:05');
    expect(selectable(tester, 'time-gps-week'), '2087 周 + 11063 秒');
    expect(selectable(tester, 'time-gps-csv'), '2087, 11063');
    expect(selectable(tester, 'time-gps-total'), '1262228663');
    expect(find.byKey(const Key('time-error')), findsNothing);
    expect(find.byKey(const Key('time-empty')), findsNothing);

    await tester.enterText(find.byKey(const Key('time-input')), 'hello');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('time-error')), findsOneWidget);
    expect(find.byKey(const Key('time-empty')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('time-clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('time-clear')));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'time-input'), isEmpty);
    expect(find.byKey(const Key('time-error')), findsNothing);
    expect(find.byKey(const Key('time-empty')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('time-preset-nowTs')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('time-preset-nowTs')));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'time-input'), isNotEmpty);
    expect(int.tryParse(selectable(tester, 'time-ts10')), isNotNull);
  });

  testWidgets('进制转换页：实时转换、选项与错误提示', (tester) async {
    await pumpTools(tester);
    await openTool(tester, '进制', '进制转换');

    await tester.enterText(find.byKey(const Key('number-input')), '255');
    await tester.pumpAndSettle();
    expect(selectable(tester, 'number-result-bin'), '11111111');
    expect(selectable(tester, 'number-result-oct'), '377');
    expect(selectable(tester, 'number-result-dec'), '255');
    expect(selectable(tester, 'number-result-hex'), 'ff');
    expect(find.byKey(const Key('number-error')), findsNothing);

    await tester.tap(find.byKey(const Key('number-upper')));
    await tester.pumpAndSettle();
    expect(selectable(tester, 'number-result-hex'), 'FF');

    await tester.tap(find.byKey(const Key('number-group')));
    await tester.pumpAndSettle();
    expect(selectable(tester, 'number-result-bin'), '1111 1111');

    await tester.tap(find.byKey(const Key('number-type-3')));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'number-input'), isEmpty);
    expect(selectable(tester, 'number-result-dec'), '');

    await tester.enterText(find.byKey(const Key('number-input')), 'ff');
    await tester.pumpAndSettle();
    expect(selectable(tester, 'number-result-dec'), '255');
    expect(selectable(tester, 'number-result-hex'), 'FF');

    await tester.tap(find.byKey(const Key('number-type-0')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('number-input')), '102');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('number-error')), findsOneWidget);
    expect(selectable(tester, 'number-result-dec'), '');

    await tester.ensureVisible(find.byKey(const Key('number-clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('number-clear')));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'number-input'), isEmpty);
    expect(find.byKey(const Key('number-error')), findsNothing);
  });

  testWidgets('颜色格式转换页：自动识别、大小写与配色方案', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await pumpTools(tester);
    await openTool(tester, '颜色格式', '颜色格式转换');

    await tester.enterText(find.byKey(const Key('color-input')), '#577196');
    await tester.pumpAndSettle();
    expect(find.text('自动识别: HEX'), findsOneWidget);
    expect(selectable(tester, 'color-main-value'), '#577196');
    expect(selectable(tester, 'color-comp-value'), '#a88e69');
    expect(selectable(tester, 'color-result-HEX'), '#577196');
    expect(selectable(tester, 'color-result-RGB'), 'rgb(87, 113, 150)');
    expect(selectable(tester, 'color-result-HSL'), 'hsl(215, 27, 46)');
    expect(selectable(tester, 'color-result-CMYK'), 'cmyk(42, 25, 0, 41)');
    expect(selectable(tester, 'color-result-KEYWORD'), 'slategray');
    expect(selectable(tester, 'color-result-LAB'), 'lab(47, 1, -23)');

    await tester.ensureVisible(find.byKey(const Key('color-upper')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('color-upper')));
    await tester.pumpAndSettle();
    expect(selectable(tester, 'color-result-KEYWORD'), 'SLATEGRAY');
    expect(selectable(tester, 'color-result-RGB'), 'RGB(87, 113, 150)');
    expect(selectable(tester, 'color-comp-value'), '#A88E69');

    await tester.enterText(
      find.byKey(const Key('color-input')),
      'rgb(87, 113, 150)',
    );
    await tester.pumpAndSettle();
    expect(find.text('自动识别: RGB'), findsOneWidget);
    expect(selectable(tester, 'color-main-value'), 'RGB(87, 113, 150)');
    expect(selectable(tester, 'color-result-HEX'), '#577196');
    expect(selectable(tester, 'color-result-KEYWORD'), 'SLATEGRAY');

    await tester.enterText(find.byKey(const Key('color-input')), '#FF0000');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('color-tab-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('color-tab-1')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('color-scheme-title-analogous')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('color-scheme-title-split')), findsOneWidget);

    final swatch = find.byKey(const Key('color-swatch-analogous-1'));
    await tester.ensureVisible(swatch);
    await tester.pumpAndSettle();
    await tester.tap(swatch);
    await tester.pumpAndSettle();
    expect(copied.last, '#FF0080');
    expect(find.textContaining('已复制'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('color-type-HEX')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('color-type-HEX')));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'color-input'), isEmpty);
    expect(find.byKey(const Key('color-scheme-empty')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('color-input')), '#abc');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('color-tab-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('color-tab-0')));
    await tester.pumpAndSettle();
    expect(selectable(tester, 'color-result-HEX'), '#ABC');
    expect(selectable(tester, 'color-result-KEYWORD'), 'LIGHTSTEELBLUE');
    expect(selectable(tester, 'color-result-RGB'), 'RGB(170, 187, 204)');

    await tester.ensureVisible(find.byKey(const Key('color-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('color-picker')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('color-picker-ok')), findsOneWidget);
    await tester.tap(find.byKey(const Key('color-picker-ok')));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'color-input'), startsWith('#'));
    expect(selectable(tester, 'color-result-HEX'), startsWith('#'));
  });

  testWidgets('Umask 权限页：默认权限、预设、位开关与非法输入', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'Umask', 'Umask 与权限计算');

    expect(selectable(tester, 'umask-octal'), '644');
    expect(selectable(tester, 'umask-symbolic'), 'rw-r--r--');
    expect(find.byKey(const Key('umask-default')), findsOneWidget);
    expect(selectable(tester, 'umask-chmod-octal'), 'chmod 644 <file>');
    expect(
      selectable(tester, 'umask-chmod-symbolic'),
      'chmod u=rw,g=r,o=r <file>',
    );

    await tester.tap(find.byKey(const Key('umask-preset-027')));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'umask-input'), '027');
    expect(selectable(tester, 'umask-octal'), '640');
    expect(selectable(tester, 'umask-symbolic'), 'rw-r-----');

    final ownerWrite = find.byKey(const Key('umask-owner-w'));
    await tester.ensureVisible(ownerWrite);
    await tester.tap(ownerWrite);
    await tester.pumpAndSettle();
    expect(selectable(tester, 'umask-octal'), '440');
    expect(selectable(tester, 'umask-symbolic'), 'r--r-----');
    expect(selectable(tester, 'umask-chmod-octal'), 'chmod 440 <file>');

    await tester.enterText(find.byKey(const Key('umask-input')), '999');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('umask-error')), findsOneWidget);
  });

  testWidgets('LVM 规划页：默认结果、预设与错误提示', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'LVM', 'LVM 规划计算器');

    expect(selectable(tester, 'lvm-raw'), '8 TB');
    expect(selectable(tester, 'lvm-reserve-gb'), '819.2 GB');
    expect(selectable(tester, 'lvm-usable'), '7.2 TB');
    expect(selectable(tester, 'lvm-allocated'), '366 GB / 7.2 TB');
    expect(selectable(tester, 'lvm-remaining'), '6.84 TB');
    expect(selectable(tester, 'lvm-overhead-gb'), '7 GB');
    expect(selectable(tester, 'lvm-writable'), '359 GB');
    expect(selectable(tester, 'lvm-usage'), '5.0%');
    expect(
      selectable(tester, 'lvm-commands'),
      contains('lvcreate -L 50G -n lv_root vg_data'),
    );

    await tester.tap(find.byKey(const Key('lvm-preset-1')));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'lvm-reserve'), '20');
    expect(fieldText(tester, 'lvm-lv-name-1'), 'lv_data');
    expect(fieldText(tester, 'lvm-lv-size-1'), '500');
    expect(selectable(tester, 'lvm-raw'), '8 TB');

    await tester.enterText(find.byKey(const Key('lvm-count')), '0');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lvm-error')), findsOneWidget);
    expect(find.byKey(const Key('lvm-commands')), findsNothing);
  });

  testWidgets('磁盘水位页：预测结果、日期推算、预算与零增速', (tester) async {
    await pumpTools(tester);
    await openTool(tester, '水位', '磁盘水位预估');

    expect(selectable(tester, 'disk-current'), '1.24 TB (62.0%)');
    expect(selectable(tester, 'disk-free'), '778.24 GB');
    expect(selectable(tester, 'disk-threshold-value'), '1.70 TB (85%)');
    expect(selectable(tester, 'disk-daily'), '5.00 GB/d');
    expect(selectable(tester, 'disk-monthly'), '150.00 GB');
    expect(selectable(tester, 'disk-yearly'), '1.78 TB');
    expect(selectable(tester, 'disk-to-threshold'), '3.1 个月 (94 天)');
    expect(selectable(tester, 'disk-to-full'), '5.2 个月 (155 天)');
    expect(selectable(tester, 'disk-sustain-limit'), '2.62 GB/d');
    expect(selectable(tester, 'disk-suggested'), '2.49 TB');
    expect(
      tester.widget<Text>(find.byKey(const Key('disk-budget-status'))).data,
      contains('已超出预算'),
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('disk-extra'))).data,
      contains('504.66 GB'),
    );
    expect(selectable(tester, 'disk-commands'), contains('df -hT /data'));

    await tester.enterText(
      find.byKey(const Key('disk-base-date')),
      '2025-02-30',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('disk-date-error')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('disk-base-date')),
      '2025-01-01',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('disk-date-error')), findsNothing);
    expect(
      selectable(tester, 'disk-to-threshold'),
      contains('2025-04-05'),
    );
    expect(selectable(tester, 'disk-to-full'), contains('2025-06-05'));

    await tester.enterText(find.byKey(const Key('disk-rate')), '0');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('disk-no-growth')), findsOneWidget);
    expect(find.byKey(const Key('disk-to-threshold')), findsNothing);
    expect(find.byKey(const Key('disk-to-full')), findsNothing);
  });
}
