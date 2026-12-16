import 'package:develop_assistant/l10n/app_i18n.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/ui/tools/other/pomodoro/pomodoro_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void configureView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PomodoroPage(
          nowMs: () => tester.binding.clock.now().millisecondsSinceEpoch,
        ),
      ),
    );
    await tester.pump();
  }

  List<MethodCall> mockPlatform(WidgetTester tester) {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return calls;
  }

  bool isAlertCall(List<MethodCall> calls) => calls.any(
    (call) =>
        call.method == 'SystemSound.play' &&
        '${call.arguments}'.contains('alert'),
  );

  String clockText(WidgetTester tester, [String key = 'pomodoro-clock']) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;

  String fieldText(WidgetTester tester, String key) =>
      tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

  Color stageColor(WidgetTester tester) {
    final container = tester.widget<Container>(
      find.byKey(const Key('pomodoro-stage')),
    );
    return (container.decoration! as BoxDecoration).color!;
  }

  testWidgets('默认展示 25:00 专注，编辑时长会规整并同步时钟', (tester) async {
    configureView(tester);
    await pumpPage(tester);

    expect(clockText(tester), '25:00');
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-status'))).data,
      '已暂停',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-phase-label'))).data,
      '专注 25 分钟 · 第 1 轮',
    );

    await tester.enterText(find.byKey(const Key('pomodoro-work-minutes')), '1');
    await tester.pump();
    expect(clockText(tester), '01:00');

    await tester.enterText(
      find.byKey(const Key('pomodoro-work-minutes')),
      '999',
    );
    await tester.pump();
    expect(fieldText(tester, 'pomodoro-work-minutes'), '180');
    expect(clockText(tester), '3:00:00');

    await tester.enterText(find.byKey(const Key('pomodoro-work-minutes')), '0');
    await tester.pump();
    expect(fieldText(tester, 'pomodoro-work-minutes'), '1');
    expect(clockText(tester), '01:00');

    await tester.enterText(
      find.byKey(const Key('pomodoro-short-minutes')),
      '7',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('pomodoro-phase-short')));
    await tester.pump();
    expect(clockText(tester), '07:00');
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-phase-label'))).data,
      '短休 7 分钟 · 第 1 轮',
    );

    await tester.tap(find.byKey(const Key('pomodoro-phase-focus')));
    await tester.pump();
    expect(clockText(tester), '01:00');

    await tester.tap(find.byKey(const Key('pomodoro-skip')));
    await tester.pump();
    expect(clockText(tester), '07:00');
    await tester.tap(find.byKey(const Key('pomodoro-skip')));
    await tester.pump();
    expect(clockText(tester), '01:00');
  });

  testWidgets('开始、暂停冻结剩余时间、继续与重置', (tester) async {
    configureView(tester);
    await pumpPage(tester);
    await tester.enterText(find.byKey(const Key('pomodoro-work-minutes')), '1');
    await tester.pump();

    await tester.tap(find.byKey(const Key('pomodoro-toggle')));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-status'))).data,
      '进行中',
    );
    expect(find.text('暂停'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(clockText(tester), '00:59');

    await tester.tap(find.byKey(const Key('pomodoro-toggle')));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-status'))).data,
      '已暂停',
    );
    expect(clockText(tester), '00:59');

    await tester.pump(const Duration(seconds: 5));
    expect(clockText(tester), '00:59');

    await tester.tap(find.byKey(const Key('pomodoro-toggle')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    expect(clockText(tester), '00:29');

    await tester.tap(find.byKey(const Key('pomodoro-reset')));
    await tester.pump();
    expect(clockText(tester), '01:00');
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-status'))).data,
      '已暂停',
    );
  });

  testWidgets('阶段结束自动进入短休，播放系统提示音并显示页面提醒', (tester) async {
    configureView(tester);
    final calls = mockPlatform(tester);
    await pumpPage(tester);
    await tester.enterText(find.byKey(const Key('pomodoro-work-minutes')), '1');
    await tester.pump();

    await tester.tap(find.byKey(const Key('pomodoro-toggle')));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-status'))).data,
      '进行中',
    );

    await tester.pump(const Duration(seconds: 60));
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-status'))).data,
      '进行中',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-phase-label'))).data,
      '短休 5 分钟 · 第 2 轮',
    );
    expect(clockText(tester), '05:00');
    expect(find.text('阶段结束提醒 · 专注结束，休息一下吧'), findsOneWidget);
    expect(isAlertCall(calls), isTrue);

    await tester.tap(find.byKey(const Key('pomodoro-toggle')));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-status'))).data,
      '已暂停',
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });

  testWidgets('关闭自动开始后停在下一阶段，并能在长休结束后回到专注', (tester) async {
    configureView(tester);
    final calls = mockPlatform(tester);
    await pumpPage(tester);

    await tester.enterText(find.byKey(const Key('pomodoro-work-minutes')), '1');
    await tester.enterText(find.byKey(const Key('pomodoro-long-minutes')), '2');
    await tester.enterText(find.byKey(const Key('pomodoro-rounds')), '1');
    await tester.pump();
    await tester.tap(find.byKey(const Key('pomodoro-autonext')));
    await tester.pump();
    expect(
      tester.widget<Switch>(find.byKey(const Key('pomodoro-autonext'))).value,
      isFalse,
    );

    await tester.tap(find.byKey(const Key('pomodoro-toggle')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 60));
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-status'))).data,
      '已暂停',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-phase-label'))).data,
      '长休 2 分钟 · 第 1 轮',
    );
    expect(clockText(tester), '02:00');
    expect(find.text('阶段结束提醒 · 完成 1 个番茄，进入长休息'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pomodoro-toggle')));
    await tester.pump();
    await tester.pump(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-status'))).data,
      '已暂停',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-phase-label'))).data,
      '专注 1 分钟 · 第 1 轮',
    );
    expect(clockText(tester), '01:00');
    expect(find.text('阶段结束提醒 · 休息结束，开始专注吧'), findsOneWidget);
    expect(
      calls
          .where(
            (call) =>
                call.method == 'SystemSound.play' &&
                '${call.arguments}'.contains('alert'),
          )
          .length,
      2,
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });

  testWidgets('开关、配色校验、色板与保存默认设置', (tester) async {
    addTearDown(PomodoroPage.resetSavedDefaults);
    configureView(tester);
    await pumpPage(tester);

    OutlinedButton saveButton() => tester.widget<OutlinedButton>(
      find.byKey(const Key('pomodoro-save-defaults')),
    );
    expect(saveButton().onPressed, isNull);

    await tester.tap(find.byKey(const Key('pomodoro-sound')));
    await tester.tap(find.byKey(const Key('pomodoro-notify')));
    await tester.tap(find.byKey(const Key('pomodoro-autonext')));
    await tester.pump();
    expect(
      tester.widget<Switch>(find.byKey(const Key('pomodoro-sound'))).value,
      isFalse,
    );
    expect(
      tester.widget<Switch>(find.byKey(const Key('pomodoro-notify'))).value,
      isFalse,
    );
    expect(
      tester.widget<Switch>(find.byKey(const Key('pomodoro-autonext'))).value,
      isFalse,
    );

    await tester.tap(find.byKey(const Key('pomodoro-work-color-preset-1')));
    await tester.pump();
    expect(fieldText(tester, 'pomodoro-work-color-input'), '#1f2937');
    expect(saveButton().onPressed, isNotNull);

    await tester.enterText(
      find.byKey(const Key('pomodoro-background-input')),
      '#zzzzzz',
    );
    await tester.pump();
    expect(find.byKey(const Key('pomodoro-background-error')), findsOneWidget);
    expect(find.text('颜色格式应为 #RRGGBB'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('pomodoro-background-input')),
      '#112233',
    );
    await tester.pump();
    expect(find.byKey(const Key('pomodoro-background-error')), findsNothing);
    expect(fieldText(tester, 'pomodoro-background-input'), '#112233');
    expect(stageColor(tester), const Color(0xFF112233));

    await tester.tap(find.byKey(const Key('pomodoro-background-preset-9')));
    await tester.pump();
    expect(fieldText(tester, 'pomodoro-background-input'), '#e2e8f0');
    expect(stageColor(tester), const Color(0xFFE2E8F0));

    await tester.tap(find.byKey(const Key('pomodoro-save-defaults')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('已保存为默认设置'), findsOneWidget);
    expect(saveButton().onPressed, isNull);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await tester.pumpWidget(
      MaterialApp(
        home: PomodoroPage(
          nowMs: () => tester.binding.clock.now().millisecondsSinceEpoch,
        ),
      ),
    );
    await tester.pump();

    expect(fieldText(tester, 'pomodoro-background-input'), '#e2e8f0');
    expect(fieldText(tester, 'pomodoro-work-color-input'), '#1f2937');
    expect(stageColor(tester), const Color(0xFFE2E8F0));
    expect(
      tester.widget<Switch>(find.byKey(const Key('pomodoro-sound'))).value,
      isFalse,
    );
    expect(
      tester.widget<Switch>(find.byKey(const Key('pomodoro-notify'))).value,
      isFalse,
    );
    expect(
      tester.widget<Switch>(find.byKey(const Key('pomodoro-autonext'))).value,
      isFalse,
    );
    expect(saveButton().onPressed, isNull);
  });

  testWidgets('全屏模式：空格开始暂停、退出按钮与 Esc 返回', (tester) async {
    configureView(tester);
    await pumpPage(tester);

    await tester.tap(find.byKey(const Key('pomodoro-fullscreen')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pomodoro-fullscreen-view')), findsOneWidget);
    expect(clockText(tester, 'pomodoro-fullscreen-clock'), '25:00');
    expect(
      tester
          .widget<Text>(find.byKey(const Key('pomodoro-fullscreen-status')))
          .data,
      '已暂停',
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(
      tester
          .widget<Text>(find.byKey(const Key('pomodoro-fullscreen-status')))
          .data,
      '进行中',
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(
      tester
          .widget<Text>(find.byKey(const Key('pomodoro-fullscreen-status')))
          .data,
      '已暂停',
    );

    await tester.tap(find.byKey(const Key('pomodoro-exit-fullscreen')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pomodoro-fullscreen-view')), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-status'))).data,
      '已暂停',
    );

    await tester.tap(find.byKey(const Key('pomodoro-fullscreen')));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pomodoro-fullscreen-view')), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const Key('pomodoro-status'))).data,
      '已暂停',
    );
  });

  testWidgets('窄屏 5 种语言布局不溢出', (tester) async {
    addTearDown(() => applyAppLanguage(AppLanguage.zhHans));
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final language in AppLanguage.values) {
      applyAppLanguage(language);
      await tester.pumpWidget(MaterialApp(home: PomodoroPage(nowMs: () => 0)));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: language.name);
    }
  });
}
