import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import 'timestamp_core.dart';

class TimestampStrings {
  const TimestampStrings(this.language);

  final AppLanguage language;

  static TimestampStrings of(AppLanguage language) =>
      TimestampStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '支持 10 位秒级时间戳、13 位毫秒级时间戳、ISO 8601 / UTC 字符串以及 YYYY-MM-DD HH:mm:ss；结果点击即可复制。',
    '支援 10 位秒級時間戳、13 位毫秒級時間戳、ISO 8601 / UTC 字串以及 YYYY-MM-DD HH:mm:ss；結果點擊即可複製。',
    'Accepts 10-digit second timestamps, 13-digit millisecond timestamps, ISO 8601 / UTC strings and YYYY-MM-DD HH:mm:ss. Click any result to copy.',
    '10 桁の秒タイムスタンプ、13 桁のミリ秒タイムスタンプ、ISO 8601 / UTC 文字列、YYYY-MM-DD HH:mm:ss に対応。結果をクリックでコピーできます。',
    'Admite marcas de 10 dígitos (segundos), 13 dígitos (milisegundos), cadenas ISO 8601 / UTC y YYYY-MM-DD HH:mm:ss. Haz clic en un resultado para copiarlo.',
  );
  String get inputTitle => _t(
    '输入与快捷时间',
    '輸入與快捷時間',
    'Input & quick times',
    '入力とクイック時刻',
    'Entrada y horas rápidas',
  );
  String get inputLabel => _t(
    '时间戳 / 日期时间',
    '時間戳 / 日期時間',
    'Timestamp / date-time',
    'タイムスタンプ / 日時',
    'Marca de tiempo / fecha y hora',
  );
  String get placeholder => _t(
    '输入 10位时间戳 / 13位时间戳 / UTC 格式字符串 / YYYY-MM-DD HH:ii:ss 格式字符串',
    '輸入 10 位時間戳 / 13 位時間戳 / UTC 格式字串 / YYYY-MM-DD HH:ii:ss 格式字串',
    'Enter a 10-digit timestamp / 13-digit timestamp / UTC string / YYYY-MM-DD HH:ii:ss string',
    '10 桁のタイムスタンプ / 13 桁のタイムスタンプ / UTC 文字列 / YYYY-MM-DD HH:ii:ss を入力',
    'Introduce una marca de 10 dígitos / 13 dígitos / cadena UTC / YYYY-MM-DD HH:mm:ss',
  );
  String get clear => _t('清除', '清除', 'Clear', 'クリア', 'Limpiar');
  String get invalid => _t(
    '无法识别的时间格式，请检查输入',
    '無法識別的時間格式，請檢查輸入',
    'Unrecognized time format — please check the input',
    '日時形式を認識できません。入力を確認してください',
    'Formato de fecha no reconocido; revisa la entrada',
  );
  String get copied => _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');
  String get resultsTitle =>
      _t('转换结果', '轉換結果', 'Results', '変換結果', 'Resultados');
  String get emptyHint => _t(
    '输入时间或点击上方快捷时间开始转换',
    '輸入時間或點擊上方快捷時間開始轉換',
    'Enter a time or tap a quick time above to start',
    '時刻を入力するか、上のクイック時刻をタップしてください',
    'Introduce una hora o pulsa una hora rápida arriba',
  );
  String get ts10 => _t(
    '时间戳(10位)',
    '時間戳(10 位)',
    'Timestamp (10-digit)',
    'タイムスタンプ (10 桁)',
    'Marca de tiempo (10 dígitos)',
  );
  String get ts13 => _t(
    '时间戳(13位)',
    '時間戳(13 位)',
    'Timestamp (13-digit)',
    'タイムスタンプ (13 桁)',
    'Marca de tiempo (13 dígitos)',
  );
  String get iso8601 => 'ISO 8601';
  String get locale => 'Locale';
  String get utc => 'UTC';
  String get custom => _t(
    'YYYY-MM-DD HH:ii:ss',
    'YYYY-MM-DD HH:ii:ss',
    'YYYY-MM-DD HH:mm:ss',
    'YYYY-MM-DD HH:mm:ss',
    'YYYY-MM-DD HH:mm:ss',
  );
  String get dateOnly => 'YYYY-MM-DD';
  String get gps => _t('GPS 时间', 'GPS 時間', 'GPS Time', 'GPS 時刻', 'Hora GPS');
  String get bdt => _t('北斗时间', '北斗時間', 'BeiDou Time', '北斗時刻', 'Hora BeiDou');
  String get gst =>
      _t('伽利略时间', '伽利略時間', 'Galileo Time', 'ガリレオ時刻', 'Hora Galileo');
  String get weekTow =>
      _t('周 + 秒', '週 + 秒', 'Week + sec', '週 + 秒', 'Semana + s');
  String get weekTowCsv => _t('周, 秒', '週, 秒', 'Week, sec', '週, 秒', 'Semana, s');
  String get total =>
      _t('总秒数', '總秒數', 'Total seconds', '合計秒数', 'Segundos totales');
  String get glonass => _t(
    '格洛纳斯时间 (UTC+3)',
    '格洛納斯時間 (UTC+3)',
    'GLONASS Time (UTC+3)',
    'GLONASS 時刻 (UTC+3)',
    'Hora GLONASS (UTC+3)',
  );
  String get jd => _t(
    '儒略日 (JD)',
    '儒略日 (JD)',
    'Julian Day (JD)',
    'ユリウス日 (JD)',
    'Día juliano (JD)',
  );
  String get mjd => _t(
    '简化儒略日 (MJD)',
    '簡化儒略日 (MJD)',
    'Modified Julian Day (MJD)',
    '修正ユリウス日 (MJD)',
    'Día juliano modificado (MJD)',
  );

  String weekTowText(WeekTow value) => _t(
    '${value.week} 周 + ${value.tow} 秒',
    '${value.week} 週 + ${value.tow} 秒',
    '${value.week} weeks + ${value.tow} sec',
    '${value.week} 週 + ${value.tow} 秒',
    '${value.week} sem. + ${value.tow} s',
  );

  String presetLabel(String key) => switch (key) {
    'nowTs' => _t(
      '当前时间戳',
      '目前時間戳',
      'Current timestamp',
      '現在のタイムスタンプ',
      'Marca actual',
    ),
    'now' => _t('当前时间', '目前時間', 'Now', '現在時刻', 'Ahora'),
    'lastW' => _t('上周', '上週', 'Last week', '先週', 'Semana pasada'),
    'nextW' => _t('下周', '下週', 'Next week', '来週', 'Próxima semana'),
    'lastM' => _t('上月', '上月', 'Last month', '先月', 'Mes pasado'),
    'nextM' => _t('下月', '下月', 'Next month', '来月', 'Próximo mes'),
    'mBegin' => _t(
      '本月初',
      '本月初',
      'This month start',
      '今月の初め',
      'Inicio de este mes',
    ),
    'mEnd' => _t('本月末', '本月末', 'This month end', '今月の終わり', 'Fin de este mes'),
    'lmBegin' => _t(
      '上月初',
      '上月初',
      'Last month start',
      '先月の初め',
      'Inicio del mes pasado',
    ),
    'lmEnd' => _t(
      '上月末',
      '上月末',
      'Last month end',
      '先月の終わり',
      'Fin del mes pasado',
    ),
    'nmBegin' => _t(
      '下月初',
      '下月初',
      'Next month start',
      '来月の初め',
      'Inicio del próximo mes',
    ),
    'nmEnd' => _t(
      '下月末',
      '下月末',
      'Next month end',
      '来月の終わり',
      'Fin del próximo mes',
    ),
    _ => key,
  };
}

TimestampStrings get timeS => TimestampStrings.of(appLanguage);
