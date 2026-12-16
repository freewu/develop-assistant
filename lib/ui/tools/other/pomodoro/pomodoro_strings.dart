import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import 'pomodoro_core.dart';

/// 番茄时钟页文案（5 种语言）。
class PomodoroStrings {
  const PomodoroStrings(this.language);

  final AppLanguage language;

  static PomodoroStrings of(AppLanguage language) => PomodoroStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '专注 / 短休 / 长休三阶段循环，按截止时刻计时，切后台也不会跑偏；阶段结束时可播放系统提示音并在页面内提醒。',
    '專注 / 短休 / 長休三階段循環，依截止時刻計時，切背景也不會跑偏；階段結束時可播放系統提示音並在頁面內提醒。',
    'Focus / short break / long break cycle timed from a deadline, so it stays accurate in the background. On phase end you can play a system alert and show an on-page notice.',
    'フォーカス / ショート休憩 / ロング休憩の 3 フェーズを締切時刻から計算して切り替えます。バックグラウンドでもずれにくく、終了時にはシステム音と画面内通知で知らせます。',
    'Ciclo de enfoque / descanso corto / descanso largo calculado desde la hora límite, así no se desfasa en segundo plano. Al terminar una fase puede sonar una alerta y mostrar un aviso en pantalla.',
  );

  String phaseName(PomodoroPhase phase) => switch (phase) {
    PomodoroPhase.focus => _t('专注', '專注', 'Focus', 'フォーカス', 'Enfoque'),
    PomodoroPhase.short => _t(
      '短休息',
      '短休息',
      'Short break',
      'ショート休憩',
      'Descanso corto',
    ),
    PomodoroPhase.long => _t(
      '长休息',
      '長休息',
      'Long break',
      'ロング休憩',
      'Descanso largo',
    ),
  };

  String phaseWithMinutes(PomodoroPhase phase, int minutes) => switch (phase) {
    PomodoroPhase.focus => _t(
      '专注 $minutes 分钟',
      '專注 $minutes 分鐘',
      '$minutes min focus',
      'フォーカス $minutes 分',
      'Enfoque $minutes min',
    ),
    PomodoroPhase.short => _t(
      '短休 $minutes 分钟',
      '短休 $minutes 分鐘',
      '$minutes min short break',
      'ショート休憩 $minutes 分',
      'Descanso corto $minutes min',
    ),
    PomodoroPhase.long => _t(
      '长休 $minutes 分钟',
      '長休 $minutes 分鐘',
      '$minutes min long break',
      'ロング休憩 $minutes 分',
      'Descanso largo $minutes min',
    ),
  };

  String round(int number) => _t(
    '第 $number 轮',
    '第 $number 輪',
    'Round $number',
    '第 $number ラウンド',
    'Ronda $number',
  );

  String get running => _t('进行中', '進行中', 'Running', '進行中', 'En curso');

  String get paused => _t('已暂停', '已暫停', 'Paused', '一時停止中', 'En pausa');

  String get start => _t('开始', '開始', 'Start', '開始', 'Iniciar');
  String get pause => _t('暂停', '暫停', 'Pause', '一時停止', 'Pausar');
  String get reset => _t('重置', '重設', 'Reset', 'リセット', 'Reiniciar');

  String get skipPhase =>
      _t('跳过当前阶段', '跳過目前階段', 'Skip phase', '現在のフェーズをスキップ', 'Saltar fase');

  String get fullscreen =>
      _t('全屏', '全螢幕', 'Fullscreen', '全画面', 'Pantalla completa');

  String get exitFullscreen => _t(
    '退出全屏',
    '退出全螢幕',
    'Exit fullscreen',
    '全画面を終了',
    'Salir de pantalla completa',
  );

  String get fullscreenHint => _t(
    '空格 / 回车 开始·暂停 · Esc 退出全屏',
    '空白鍵 / Enter 開始·暫停 · Esc 退出全螢幕',
    'Space / Enter start·pause · Esc exit fullscreen',
    'スペース / Enter で開始・一時停止 · Esc で全画面終了',
    'Espacio / Enter iniciar·pausar · Esc salir de pantalla completa',
  );

  String get settingsTitle => _t(
    '计时与提醒',
    '計時與提醒',
    'Timer & alerts',
    'タイマーと通知',
    'Temporizador y avisos',
  );

  String get appearanceTitle =>
      _t('外观', '外觀', 'Appearance', '外観', 'Apariencia');

  String get workMinutesLabel => _t(
    '专注时长 (分钟)',
    '專注時長 (分鐘)',
    'Focus length (min)',
    'フォーカス時間 (分)',
    'Enfoque (min)',
  );

  String get shortMinutesLabel => _t(
    '短休息 (分钟)',
    '短休息 (分鐘)',
    'Short break (min)',
    'ショート休憩 (分)',
    'Descanso corto (min)',
  );

  String get longMinutesLabel => _t(
    '长休息 (分钟)',
    '長休息 (分鐘)',
    'Long break (min)',
    'ロング休憩 (分)',
    'Descanso largo (min)',
  );

  String get roundsLabel => _t(
    '每几个专注后长休',
    '每幾個專注後長休',
    'Long break after',
    '長休までのフォーカス数',
    'Descanso largo tras',
  );

  String get soundEnabled =>
      _t('完成提示音', '完成提示音', 'Alert sound', '完了時に音を鳴らす', 'Sonido al terminar');

  String get repeatLabel => _t(
    '提示次数 (1-5)',
    '提示次數 (1-5)',
    'Repeat count (1-5)',
    '再生回数 (1-5)',
    'Repeticiones (1-5)',
  );

  String get notifyLabel => _t(
    '完成时弹通知',
    '完成時彈通知',
    'Notify on finish',
    '完了時に通知',
    'Avisar al terminar',
  );

  String get autoNext => _t(
    '自动开始下一阶段',
    '自動開始下一階段',
    'Auto-start next phase',
    '次のフェーズを自動開始',
    'Iniciar siguiente fase automáticamente',
  );

  String get backgroundLabel =>
      _t('背景颜色', '背景顏色', 'Background color', '背景色', 'Color de fondo');

  String get workColorLabel =>
      _t('专注颜色', '專注顏色', 'Focus color', 'フォーカス色', 'Color de enfoque');

  String get breakColorLabel =>
      _t('休息颜色', '休息顏色', 'Break color', '休憩色', 'Color de descanso');

  String get colorHint => '#RRGGBB';

  String get invalidColor => _t(
    '颜色格式应为 #RRGGBB',
    '顏色格式應為 #RRGGBB',
    'Use the #RRGGBB format',
    '色は #RRGGBB 形式で入力してください',
    'Usa el formato #RRGGBB',
  );

  String get saveDefaults => _t(
    '保存为默认设置',
    '儲存為預設設定',
    'Save as defaults',
    '既定値として保存',
    'Guardar como predeterminado',
  );

  String get savedDefaults => _t(
    '已保存为默认设置',
    '已儲存為預設設定',
    'Saved as defaults',
    '既定値として保存しました',
    'Guardado como predeterminado',
  );

  String get phaseFinishedTitle =>
      _t('阶段结束提醒', '階段結束提醒', 'Phase finished', 'フェーズ終了', 'Fase terminada');

  String get finishedFocusShort => _t(
    '专注结束，休息一下吧',
    '專注結束，休息一下吧',
    'Focus done — time for a short break',
    'フォーカス終了、少し休憩しましょう',
    'Enfoque terminado: toma un descanso corto',
  );

  String finishedFocusLong(int rounds) => _t(
    '完成 $rounds 个番茄，进入长休息',
    '完成 $rounds 個番茄，進入長休息',
    '$rounds pomodoros done — take a long break',
    '$rounds 個のポモドーロ完了、ロング休憩へ',
    '$rounds pomodoros completados: descanso largo',
  );

  String get finishedBreak => _t(
    '休息结束，开始专注吧',
    '休息結束，開始專注吧',
    'Break over — time to focus',
    '休憩終了、フォーカスを始めましょう',
    'Descanso terminado: vuelve al enfoque',
  );
}

PomodoroStrings get pomodoroS => PomodoroStrings.of(appLanguage);
