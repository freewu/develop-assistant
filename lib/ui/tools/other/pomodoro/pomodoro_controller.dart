import 'dart:async';

import 'package:flutter/foundation.dart';

import 'pomodoro_core.dart';

/// 阶段结束事件：供页面播放提示音 / 显示提醒。
class PomodoroFinishEvent {
  const PomodoroFinishEvent({
    required this.endedPhase,
    required this.transition,
    required this.autoStarted,
  });

  final PomodoroPhase endedPhase;
  final PomodoroTransition transition;
  final bool autoStarted;
}

typedef PomodoroNow = int Function();

int _systemNowMs() => DateTime.now().millisecondsSinceEpoch;

/// 番茄时钟的状态机：按「截止时刻」推算剩余秒数，切后台 / 卡顿都不会跑偏。
class PomodoroController extends ChangeNotifier {
  PomodoroController({
    PomodoroOptions initialOptions = kPomodoroDefaults,
    PomodoroNow? nowMs,
    this.onPhaseFinished,
  }) : _options = normalizePomodoroOptions(initialOptions.toJson()),
       _now = nowMs ?? _systemNowMs {
    _totalSec = phaseSeconds(PomodoroPhase.focus, _options);
    _leftSec = _totalSec;
  }

  final PomodoroNow _now;
  final void Function(PomodoroFinishEvent event)? onPhaseFinished;

  PomodoroOptions _options;
  PomodoroPhase _phase = PomodoroPhase.focus;
  bool _running = false;
  int _doneRounds = 0;
  int _totalSec = 0;
  int _leftSec = 0;
  int _deadlineMs = 0;
  Timer? _timer;

  PomodoroOptions get options => _options;
  PomodoroPhase get phase => _phase;
  bool get running => _running;
  int get doneRounds => _doneRounds;
  int get totalSec => _totalSec;
  int get leftSec => _leftSec;

  /// 局部更新参数；未运行时若当前阶段时长变化会重置已显示的时间。
  void updateOptions(Map<String, Object?> patch) {
    final next = patchPomodoroOptions(_options, patch);
    if (next == _options) return;
    final oldPhaseSec = phaseSeconds(_phase, _options);
    final newPhaseSec = phaseSeconds(_phase, next);
    _options = next;
    if (_running && _deadlineMs > 0) {
      _totalSec = newPhaseSec;
      _leftSec = remainingOf(_deadlineMs, _now());
      if (_leftSec <= 0) {
        _completePhase();
        return;
      }
    } else if (newPhaseSec != oldPhaseSec) {
      _totalSec = newPhaseSec;
      _leftSec = newPhaseSec;
      _deadlineMs = 0;
    }
    notifyListeners();
  }

  /// 开始 / 从暂停处继续。
  void start() {
    if (_running) return;
    if (_leftSec <= 0) {
      _totalSec = phaseSeconds(_phase, _options);
      _leftSec = _totalSec;
    }
    _deadlineMs = _now() + _leftSec * 1000;
    _running = true;
    _startTimer();
    notifyListeners();
  }

  /// 暂停并冻结当前剩余时间。
  void pause() {
    if (!_running) return;
    _running = false;
    _cancelTimer();
    _leftSec = remainingOf(_deadlineMs, _now());
    _deadlineMs = 0;
    notifyListeners();
  }

  void toggle() {
    if (_running) {
      pause();
    } else {
      start();
    }
  }

  /// 重置当前阶段到完整时长。
  void reset() {
    _running = false;
    _cancelTimer();
    _deadlineMs = 0;
    _totalSec = phaseSeconds(_phase, _options);
    _leftSec = _totalSec;
    notifyListeners();
  }

  /// 手动切换到指定阶段并停止计时。
  void switchPhase(PomodoroPhase phase) {
    _running = false;
    _cancelTimer();
    _deadlineMs = 0;
    _phase = phase;
    _totalSec = phaseSeconds(_phase, _options);
    _leftSec = _totalSec;
    notifyListeners();
  }

  /// 跳过当前阶段（与源应用一致：专注 → 短休，其余 → 专注）。
  void skip() {
    switchPhase(
      _phase == PomodoroPhase.focus ? PomodoroPhase.short : PomodoroPhase.focus,
    );
  }

  void _startTimer() {
    _cancelTimer();
    _timer = Timer.periodic(
      const Duration(milliseconds: kTickMs),
      (_) => _tick(),
    );
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    if (!_running) return;
    final left = remainingOf(_deadlineMs, _now());
    if (left <= 0) {
      _completePhase();
      return;
    }
    if (left != _leftSec) {
      _leftSec = left;
      notifyListeners();
    }
  }

  void _completePhase() {
    _cancelTimer();
    _running = false;
    _deadlineMs = 0;
    final ended = _phase;
    final transition = advancePhase(
      current: ended,
      completedFocusRounds: _doneRounds,
      roundsBeforeLong: _options.roundsBeforeLong,
    );
    _doneRounds = transition.completedRounds;
    _phase = transition.nextPhase;
    _totalSec = phaseSeconds(_phase, _options);
    _leftSec = _totalSec;
    final autoStarted = _options.autoNext;
    if (autoStarted) {
      _running = true;
      _deadlineMs = _now() + _leftSec * 1000;
      _startTimer();
    }
    notifyListeners();
    onPhaseFinished?.call(
      PomodoroFinishEvent(
        endedPhase: ended,
        transition: transition,
        autoStarted: autoStarted,
      ),
    );
  }

  @override
  void dispose() {
    _cancelTimer();
    super.dispose();
  }
}
