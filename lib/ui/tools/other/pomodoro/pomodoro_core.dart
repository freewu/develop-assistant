// 番茄时钟：纯逻辑（参数范围 / 归一化 / 计时换算 / 阶段轮换），不依赖 Flutter。

/// 各阶段默认时长（分钟）。
const int kWorkMinDefault = 25;
const int kShortMinDefault = 5;
const int kLongMinDefault = 15;

/// 每完成几个「专注」后进入长休息。
const int kRoundsDefault = 4;

/// 可设定的分钟数范围。
const int kMinutesMin = 1;
const int kMinutesMax = 180;

/// 长休轮次范围。
const int kRoundsMin = 1;
const int kRoundsMax = 12;

/// 完成提示音重复次数范围。
const int kRepeatMin = 1;
const int kRepeatMax = 5;
const int kRepeatDefault = 1;

/// 时钟刷新间隔（毫秒）。
const int kTickMs = 250;

/// 默认背景 / 专注数字 / 休息数字颜色。
const String kBackgroundDefault = '#000000';
const String kWorkColorDefault = '#ffffff';
const String kBreakColorDefault = '#34d399';

/// 预置背景色板：深色系默认，也含浅色可选。
const List<String> kColorPresets = <String>[
  '#000000',
  '#1f2937',
  '#111827',
  '#0f172a',
  '#1e293b',
  '#27272a',
  '#14532d',
  '#4c1d95',
  '#f8fafc',
  '#e2e8f0',
  '#ffffff',
  '#fef3c7',
];

/// 番茄时钟阶段。
enum PomodoroPhase { focus, short, long }

const List<PomodoroPhase> kPomodoroPhases = <PomodoroPhase>[
  PomodoroPhase.focus,
  PomodoroPhase.short,
  PomodoroPhase.long,
];

/// 番茄时钟参数。
class PomodoroOptions {
  const PomodoroOptions({
    this.workMinutes = kWorkMinDefault,
    this.shortMinutes = kShortMinDefault,
    this.longMinutes = kLongMinDefault,
    this.roundsBeforeLong = kRoundsDefault,
    this.soundEnabled = true,
    this.repeatCount = kRepeatDefault,
    this.autoNext = true,
    this.notify = true,
    this.background = kBackgroundDefault,
    this.workColor = kWorkColorDefault,
    this.breakColor = kBreakColorDefault,
  });

  final int workMinutes;
  final int shortMinutes;
  final int longMinutes;
  final int roundsBeforeLong;
  final bool soundEnabled;
  final int repeatCount;
  final bool autoNext;
  final bool notify;
  final String background;
  final String workColor;
  final String breakColor;

  Map<String, Object?> toJson() => <String, Object?>{
    'workMinutes': workMinutes,
    'shortMinutes': shortMinutes,
    'longMinutes': longMinutes,
    'roundsBeforeLong': roundsBeforeLong,
    'soundEnabled': soundEnabled,
    'repeatCount': repeatCount,
    'autoNext': autoNext,
    'notify': notify,
    'background': background,
    'workColor': workColor,
    'breakColor': breakColor,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PomodoroOptions &&
          workMinutes == other.workMinutes &&
          shortMinutes == other.shortMinutes &&
          longMinutes == other.longMinutes &&
          roundsBeforeLong == other.roundsBeforeLong &&
          soundEnabled == other.soundEnabled &&
          repeatCount == other.repeatCount &&
          autoNext == other.autoNext &&
          notify == other.notify &&
          background == other.background &&
          workColor == other.workColor &&
          breakColor == other.breakColor;

  @override
  int get hashCode => Object.hash(
    workMinutes,
    shortMinutes,
    longMinutes,
    roundsBeforeLong,
    soundEnabled,
    repeatCount,
    autoNext,
    notify,
    background,
    workColor,
    breakColor,
  );
}

const PomodoroOptions kPomodoroDefaults = PomodoroOptions();

double? _toNum(Object? value) {
  if (value is num && value.isFinite) return value.toDouble();
  if (value is String) {
    final text = value.trim();
    if (text.isEmpty) return null;
    final parsed = double.tryParse(text);
    return parsed != null && parsed.isFinite ? parsed : null;
  }
  return null;
}

int clampInt(Object? value, int min, int max, int fallback) {
  final n = _toNum(value);
  if (n == null) return fallback;
  final rounded = n.round();
  if (rounded < min) return min;
  if (rounded > max) return max;
  return rounded;
}

/// 分钟数：1 ~ 180（非法回退默认）。
int clampMinutes(Object? value, int fallback) =>
    clampInt(value, kMinutesMin, kMinutesMax, fallback);

/// 轮次：1 ~ 12。
int clampRounds(Object? value) =>
    clampInt(value, kRoundsMin, kRoundsMax, kRoundsDefault);

/// 提示音次数：1 ~ 5。
int clampRepeat(Object? value) =>
    clampInt(value, kRepeatMin, kRepeatMax, kRepeatDefault);

final RegExp _hexPattern = RegExp(r'^#[0-9a-fA-F]{6}$');

/// 只接受 `#RRGGBB`。
bool isHexColor(Object? value) =>
    value is String && _hexPattern.hasMatch(value.trim());

/// 颜色：只接受 #RRGGBB（非法回退 fallback）。
String normalizeHex(Object? value, String fallback) =>
    isHexColor(value) ? (value as String).trim() : fallback;

String normalizeBackground(Object? value) =>
    normalizeHex(value, kBackgroundDefault);

String normalizeWorkColor(Object? value) =>
    normalizeHex(value, kWorkColorDefault);

String normalizeBreakColor(Object? value) =>
    normalizeHex(value, kBreakColorDefault);

bool _boolOr(Object? value, bool fallback) => value is bool ? value : fallback;

/// 任意输入 → 完整合法参数。
PomodoroOptions normalizePomodoroOptions([Map<String, Object?>? raw]) {
  final r = raw ?? const <String, Object?>{};
  return PomodoroOptions(
    workMinutes: clampMinutes(r['workMinutes'], kWorkMinDefault),
    shortMinutes: clampMinutes(r['shortMinutes'], kShortMinDefault),
    longMinutes: clampMinutes(r['longMinutes'], kLongMinDefault),
    roundsBeforeLong: clampRounds(r['roundsBeforeLong']),
    soundEnabled: _boolOr(r['soundEnabled'], true),
    repeatCount: clampRepeat(r['repeatCount']),
    autoNext: _boolOr(r['autoNext'], true),
    notify: _boolOr(r['notify'], true),
    background: normalizeBackground(r['background']),
    workColor: normalizeWorkColor(r['workColor']),
    breakColor: normalizeBreakColor(r['breakColor']),
  );
}

/// 局部更新参数并规整。
PomodoroOptions patchPomodoroOptions(
  PomodoroOptions base,
  Map<String, Object?> patch,
) => normalizePomodoroOptions(<String, Object?>{...base.toJson(), ...patch});

/// 两组参数是否一致（用于「保存为默认设置」按钮的禁用状态）。
bool isSameOptions(PomodoroOptions a, PomodoroOptions b) => a == b;

/// 剩余秒数：由截止时刻推算（负数取 0）。
int remainingOf(int deadlineMs, int nowMs) {
  final diff = deadlineMs - nowMs;
  if (diff <= 0) return 0;
  return (diff / 1000).ceil();
}

/// 秒 → mm:ss（超过 1 小时则 h:mm:ss）。
String formatClock(int seconds) {
  final total = seconds < 0 ? 0 : seconds;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  String pad(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${pad(m)}:${pad(s)}' : '${pad(m)}:${pad(s)}';
}

int phaseMinutes(PomodoroPhase phase, PomodoroOptions options) =>
    switch (phase) {
      PomodoroPhase.focus => options.workMinutes,
      PomodoroPhase.short => options.shortMinutes,
      PomodoroPhase.long => options.longMinutes,
    };

/// 当前阶段时长（秒）。
int phaseSeconds(PomodoroPhase phase, PomodoroOptions options) =>
    phaseMinutes(phase, options) * 60;

/// 依据当前阶段判断下一个阶段（专注是否长休由调用方按轮次决定）。
PomodoroPhase nextPhaseOf(PomodoroPhase current) {
  if (current == PomodoroPhase.focus) return PomodoroPhase.short;
  return PomodoroPhase.focus;
}

/// 是否该进入长休：本组专注已完成 roundsBeforeLong 个。
bool shouldLongBreak(int completedFocusInCycle, int roundsBeforeLong) =>
    completedFocusInCycle >= clampRounds(roundsBeforeLong);

/// 当前阶段结束后推进到的阶段与累计专注轮数。
class PomodoroTransition {
  const PomodoroTransition({
    required this.nextPhase,
    required this.completedRounds,
    required this.enteredLongBreak,
  });

  final PomodoroPhase nextPhase;
  final int completedRounds;
  final bool enteredLongBreak;
}

/// 阶段结束后的推进：完成专注则轮数 +1，达到阈值进长休，否则短休；休息结束回专注。
PomodoroTransition advancePhase({
  required PomodoroPhase current,
  required int completedFocusRounds,
  required int roundsBeforeLong,
}) {
  if (current != PomodoroPhase.focus) {
    return PomodoroTransition(
      nextPhase: PomodoroPhase.focus,
      completedRounds: completedFocusRounds,
      enteredLongBreak: false,
    );
  }
  final nextRounds = completedFocusRounds + 1;
  final longBreak = shouldLongBreak(nextRounds, roundsBeforeLong);
  return PomodoroTransition(
    nextPhase: longBreak ? PomodoroPhase.long : PomodoroPhase.short,
    completedRounds: nextRounds,
    enteredLongBreak: longBreak,
  );
}

/// 页面上展示的当前轮次（不超过每轮专注数）。
int currentRoundNumber(int completedRounds, int roundsBeforeLong) {
  final maxRound = clampRounds(roundsBeforeLong);
  final next = completedRounds + 1;
  return next > maxRound ? maxRound : next;
}
