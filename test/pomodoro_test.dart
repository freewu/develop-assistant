import 'package:develop_assistant/ui/tools/other/pomodoro/pomodoro_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('默认参数与归一化', () {
    test('默认值符合 25 + 5 + 4 个番茄后长休 15 分钟', () {
      const o = kPomodoroDefaults;
      expect(o.workMinutes, 25);
      expect(o.shortMinutes, 5);
      expect(o.longMinutes, 15);
      expect(o.roundsBeforeLong, 4);
      expect(o.soundEnabled, isTrue);
      expect(o.repeatCount, 1);
      expect(o.autoNext, isTrue);
      expect(o.notify, isTrue);
      expect(o.background, '#000000');
      expect(o.workColor, '#ffffff');
      expect(o.breakColor, '#34d399');
    });

    test('时长 / 轮次 / 提示次数都夹在范围内', () {
      expect(clampMinutes(0, 25), 1);
      expect(clampMinutes(-10, 25), 1);
      expect(clampMinutes(181, 25), 180);
      expect(clampMinutes(999, 25), 180);
      expect(clampMinutes('30', 25), 30);
      expect(clampMinutes(30.4, 25), 30);
      expect(clampMinutes(30.6, 25), 31);
      expect(clampMinutes('bad', 25), 25);
      expect(clampMinutes(null, 25), 25);

      expect(clampRounds(0), 1);
      expect(clampRounds(13), 12);
      expect(clampRounds('bad'), 4);

      expect(clampRepeat(0), 1);
      expect(clampRepeat(6), 5);
      expect(clampRepeat('bad'), 1);
    });

    test('颜色只接受 #RRGGBB', () {
      expect(isHexColor('#ffffff'), isTrue);
      expect(isHexColor(' #AbCdEf '), isTrue);
      expect(isHexColor('#fff'), isFalse);
      expect(isHexColor('ffffff'), isFalse);
      expect(isHexColor('#1234567'), isFalse);
      expect(isHexColor(123), isFalse);

      expect(normalizeHex('#AbCdEf', '#000000'), '#AbCdEf');
      expect(normalizeHex(' #123456 ', '#000000'), '#123456');
      expect(normalizeHex('bad', '#000000'), '#000000');
      expect(normalizeHex(null, '#000000'), '#000000');
    });

    test('整包归一化与局部更新', () {
      final normalized = normalizePomodoroOptions(<String, Object?>{
        'workMinutes': 0,
        'shortMinutes': 999,
        'longMinutes': '20',
        'roundsBeforeLong': 99,
        'soundEnabled': false,
        'repeatCount': 0,
        'autoNext': 'yes',
        'notify': false,
        'background': 'bad',
        'workColor': '#abc',
        'breakColor': '#00ff00',
      });
      expect(normalized.workMinutes, 1);
      expect(normalized.shortMinutes, 180);
      expect(normalized.longMinutes, 20);
      expect(normalized.roundsBeforeLong, 12);
      expect(normalized.soundEnabled, isFalse);
      expect(normalized.repeatCount, 1);
      expect(normalized.autoNext, isTrue);
      expect(normalized.notify, isFalse);
      expect(normalized.background, kBackgroundDefault);
      expect(normalized.workColor, kWorkColorDefault);
      expect(normalized.breakColor, '#00ff00');

      final patched = patchPomodoroOptions(kPomodoroDefaults, <String, Object?>{
        'workMinutes': 50,
        'repeatCount': 9,
        'notify': false,
      });
      expect(patched.workMinutes, 50);
      expect(patched.repeatCount, 5);
      expect(patched.notify, isFalse);
      expect(patched.shortMinutes, 5);
      expect(isSameOptions(patched, kPomodoroDefaults), isFalse);
      expect(
        isSameOptions(patched, normalizePomodoroOptions(patched.toJson())),
        isTrue,
      );
      expect(patchPomodoroOptions(patched, <String, Object?>{}), patched);
    });
  });

  group('计时换算与阶段轮换', () {
    test('formatClock 输出 mm:ss，超过一小时输出 h:mm:ss', () {
      expect(formatClock(0), '00:00');
      expect(formatClock(59), '00:59');
      expect(formatClock(60), '01:00');
      expect(formatClock(3599), '59:59');
      expect(formatClock(3600), '1:00:00');
      expect(formatClock(3661), '1:01:01');
      expect(formatClock(-5), '00:00');
    });

    test('remainingOf 向上取整，过期取 0', () {
      expect(remainingOf(1000, 0), 1);
      expect(remainingOf(1001, 0), 2);
      expect(remainingOf(2500, 0), 3);
      expect(remainingOf(1000, 1000), 0);
      expect(remainingOf(1000, 2000), 0);
    });

    test('各阶段时长取自参数', () {
      const o = PomodoroOptions(
        workMinutes: 30,
        shortMinutes: 6,
        longMinutes: 20,
      );
      expect(phaseMinutes(PomodoroPhase.focus, o), 30);
      expect(phaseMinutes(PomodoroPhase.short, o), 6);
      expect(phaseMinutes(PomodoroPhase.long, o), 20);
      expect(phaseSeconds(PomodoroPhase.focus, o), 1800);
      expect(phaseSeconds(PomodoroPhase.short, o), 360);
      expect(phaseSeconds(PomodoroPhase.long, o), 1200);
    });

    test('专注结束按轮次进短休或长休，休息结束回专注', () {
      final first = advancePhase(
        current: PomodoroPhase.focus,
        completedFocusRounds: 0,
        roundsBeforeLong: 4,
      );
      expect(first.nextPhase, PomodoroPhase.short);
      expect(first.completedRounds, 1);
      expect(first.enteredLongBreak, isFalse);

      final fourth = advancePhase(
        current: PomodoroPhase.focus,
        completedFocusRounds: 3,
        roundsBeforeLong: 4,
      );
      expect(fourth.nextPhase, PomodoroPhase.long);
      expect(fourth.completedRounds, 4);
      expect(fourth.enteredLongBreak, isTrue);

      final shortDone = advancePhase(
        current: PomodoroPhase.short,
        completedFocusRounds: 4,
        roundsBeforeLong: 4,
      );
      expect(shortDone.nextPhase, PomodoroPhase.focus);
      expect(shortDone.completedRounds, 4);
      expect(shortDone.enteredLongBreak, isFalse);

      final longDone = advancePhase(
        current: PomodoroPhase.long,
        completedFocusRounds: 4,
        roundsBeforeLong: 4,
      );
      expect(longDone.nextPhase, PomodoroPhase.focus);
      expect(longDone.completedRounds, 4);
      expect(longDone.enteredLongBreak, isFalse);
    });

    test('长休阈值夹在 1..12 且轮次显示不超过上限', () {
      expect(shouldLongBreak(4, 4), isTrue);
      expect(shouldLongBreak(3, 4), isFalse);
      expect(shouldLongBreak(12, 99), isTrue);
      expect(shouldLongBreak(11, 99), isFalse);
      expect(shouldLongBreak(1, 0), isTrue);

      expect(nextPhaseOf(PomodoroPhase.focus), PomodoroPhase.short);
      expect(nextPhaseOf(PomodoroPhase.short), PomodoroPhase.focus);
      expect(nextPhaseOf(PomodoroPhase.long), PomodoroPhase.focus);

      expect(currentRoundNumber(0, 4), 1);
      expect(currentRoundNumber(3, 4), 4);
      expect(currentRoundNumber(4, 4), 4);
      expect(currentRoundNumber(5, 2), 2);
    });

    test('预置色板全部为合法 #RRGGBB', () {
      expect(kColorPresets, hasLength(12));
      for (final hex in kColorPresets) {
        expect(isHexColor(hex), isTrue, reason: hex);
      }
    });
  });
}
