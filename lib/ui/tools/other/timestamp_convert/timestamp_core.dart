// 时间戳转换纯逻辑层：日期解析 / 格式化、月历边界、GPS / 北斗 / 伽利略 / 格洛纳斯 / 儒略日。

/// 卫星导航周内秒的周秒拆分结果。
class WeekTow {
  const WeekTow({required this.week, required this.tow, required this.total});

  final int week;
  final int tow;
  final int total;
}

/// 儒略日与简化儒略日。
class JulianDay {
  const JulianDay({required this.jd, required this.mjd});

  final double jd;
  final double mjd;
}

/// 时间戳转换的全部计算结果。
class TimestampDetails {
  const TimestampDetails({
    required this.ts10,
    required this.ts13,
    required this.iso8601,
    required this.locale,
    required this.utc,
    required this.custom,
    required this.dateOnly,
    required this.gps,
    required this.bdt,
    required this.gst,
    required this.glonass,
    required this.julian,
  });

  final String ts10;
  final String ts13;
  final String iso8601;
  final String locale;
  final String utc;
  final String custom;
  final String dateOnly;
  final WeekTow gps;
  final WeekTow bdt;
  final WeekTow gst;
  final String glonass;
  final JulianDay julian;
}

/// 与 JS `Math.round` 一致（0.5 向 +∞ 取整）。
int jsRound(num value) => (value + 0.5).floor();

/// 补零到两位。
String paddingZero(int n) => (n >= 0 && n <= 9) ? '0$n' : '$n';

String _pad4(int n) => n.toString().padLeft(4, '0');

/// 格式化为 `YYYY-MM-DD HH:mm:ss`（按本机时区）。
String formatDateTime(DateTime date) {
  final d = date.isUtc ? date.toLocal() : date;
  return '${_pad4(d.year)}-${paddingZero(d.month)}-${paddingZero(d.day)} '
      '${paddingZero(d.hour)}:${paddingZero(d.minute)}:${paddingZero(d.second)}';
}

/// JS `Date#toISOString`：UTC 且固定 3 位毫秒。
String formatIso8601(DateTime date) {
  final u = date.toUtc();
  return '${_pad4(u.year)}-${paddingZero(u.month)}-${paddingZero(u.day)}'
      'T${paddingZero(u.hour)}:${paddingZero(u.minute)}:${paddingZero(u.second)}'
      '.${u.millisecond.toString().padLeft(3, '0')}Z';
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// JS `Date#toUTCString`，例如 `Sun, 05 Jan 2020 03:04:05 GMT`。
String formatUtcString(DateTime date) {
  final u = date.toUtc();
  final weekday = _weekdays[u.weekday - 1];
  final month = _months[u.month - 1];
  return '$weekday, ${paddingZero(u.day)} $month ${_pad4(u.year)} '
      '${paddingZero(u.hour)}:${paddingZero(u.minute)}:${paddingZero(u.second)} GMT';
}

/// 本地化日期时间字符串，尽量贴近浏览器 `toLocaleString` 的常见格式。
String formatLocaleDateTime(DateTime date, String locale) {
  final d = date.isUtc ? date.toLocal() : date;
  final y = d.year;
  final m = d.month;
  final day = d.day;
  final h = d.hour;
  final minute = paddingZero(d.minute);
  final second = paddingZero(d.second);
  final h12 = h % 12 == 0 ? 12 : h % 12;
  final am = h < 12;
  switch (locale) {
    case 'zh-Hant':
      return '$y/$m/$day ${am ? '上午' : '下午'}$h12:$minute:$second';
    case 'en':
      return '$m/$day/$y, $h12:$minute:$second ${am ? 'AM' : 'PM'}';
    case 'ja':
      return '$y/$m/$day $h:$minute:$second';
    case 'es':
      return '$day/$m/$y, ${paddingZero(h)}:$minute:$second';
    case 'zh-Hans':
    default:
      return '$y/$m/$day ${paddingZero(h)}:$minute:$second';
  }
}

DateTime _local(DateTime date) => date.isUtc ? date.toLocal() : date;

/// 指定年月的天数（month 为 0-11）。
int daysInMonth(int year, int month) => DateTime.utc(year, month + 2, 0).day;

/// 上周（精确减去 7×24 小时）。
DateTime getLastWeek(DateTime now) =>
    _local(now).subtract(const Duration(days: 7));

/// 下周（精确加上 7×24 小时）。
DateTime getNextWeek(DateTime now) => _local(now).add(const Duration(days: 7));

/// 上个月的同一天同一时刻；上月没有该日时取上月最后一天。
DateTime getLastMonth(DateTime now) {
  final n = _local(now);
  final year = n.year;
  final month = n.month;
  final targetYear = month == 1 ? year - 1 : year;
  final targetMonth = month == 1 ? 11 : month - 2;
  final day = n.day <= daysInMonth(targetYear, targetMonth)
      ? n.day
      : daysInMonth(targetYear, targetMonth);
  return DateTime(targetYear, targetMonth + 1, day, n.hour, n.minute, n.second);
}

/// 下个月的同一天同一时刻；下月没有该日时取下月最后一天。
DateTime getNextMonth(DateTime now) {
  final n = _local(now);
  final year = n.year;
  final month = n.month;
  final targetYear = month == 12 ? year + 1 : year;
  final targetMonth = month == 12 ? 0 : month;
  final day = n.day <= daysInMonth(targetYear, targetMonth)
      ? n.day
      : daysInMonth(targetYear, targetMonth);
  return DateTime(targetYear, targetMonth + 1, day, n.hour, n.minute, n.second);
}

DateTime getMonthBegin(DateTime now) {
  final n = _local(now);
  return DateTime(n.year, n.month, 1);
}

DateTime getMonthEnd(DateTime now) {
  final n = _local(now);
  return DateTime(
    n.year,
    n.month,
    daysInMonth(n.year, n.month - 1),
    23,
    59,
    59,
  );
}

DateTime getLastMonthBegin(DateTime now) {
  final n = _local(now);
  return DateTime(n.year, n.month - 1, 1);
}

DateTime getLastMonthEnd(DateTime now) {
  final n = _local(now);
  return DateTime(n.year, n.month, 0, 23, 59, 59);
}

DateTime getNextMonthBegin(DateTime now) {
  final n = _local(now);
  return DateTime(n.year, n.month + 1, 1);
}

DateTime getNextMonthEnd(DateTime now) {
  final n = _local(now);
  return DateTime(n.year, n.month + 2, 0, 23, 59, 59);
}

// ==================== 导航 / 天文时间系统 ====================

// TAI-UTC 闰秒表：[生效的 UTC 毫秒, 差值秒]
final List<(int, int)> _leapTaiUtc = <(int, int)>[
  (DateTime.utc(1972, 1, 1).millisecondsSinceEpoch, 10),
  (DateTime.utc(1972, 7, 1).millisecondsSinceEpoch, 11),
  (DateTime.utc(1973, 1, 1).millisecondsSinceEpoch, 12),
  (DateTime.utc(1974, 1, 1).millisecondsSinceEpoch, 13),
  (DateTime.utc(1975, 1, 1).millisecondsSinceEpoch, 14),
  (DateTime.utc(1976, 1, 1).millisecondsSinceEpoch, 15),
  (DateTime.utc(1977, 1, 1).millisecondsSinceEpoch, 16),
  (DateTime.utc(1978, 1, 1).millisecondsSinceEpoch, 17),
  (DateTime.utc(1979, 1, 1).millisecondsSinceEpoch, 18),
  (DateTime.utc(1980, 1, 1).millisecondsSinceEpoch, 19),
  (DateTime.utc(1981, 7, 1).millisecondsSinceEpoch, 20),
  (DateTime.utc(1982, 7, 1).millisecondsSinceEpoch, 21),
  (DateTime.utc(1983, 7, 1).millisecondsSinceEpoch, 22),
  (DateTime.utc(1985, 7, 1).millisecondsSinceEpoch, 23),
  (DateTime.utc(1988, 1, 1).millisecondsSinceEpoch, 24),
  (DateTime.utc(1990, 1, 1).millisecondsSinceEpoch, 25),
  (DateTime.utc(1991, 1, 1).millisecondsSinceEpoch, 26),
  (DateTime.utc(1992, 7, 1).millisecondsSinceEpoch, 27),
  (DateTime.utc(1993, 7, 1).millisecondsSinceEpoch, 28),
  (DateTime.utc(1994, 7, 1).millisecondsSinceEpoch, 29),
  (DateTime.utc(1996, 1, 1).millisecondsSinceEpoch, 30),
  (DateTime.utc(1997, 7, 1).millisecondsSinceEpoch, 31),
  (DateTime.utc(1999, 1, 1).millisecondsSinceEpoch, 32),
  (DateTime.utc(2006, 1, 1).millisecondsSinceEpoch, 33),
  (DateTime.utc(2009, 1, 1).millisecondsSinceEpoch, 34),
  (DateTime.utc(2012, 7, 1).millisecondsSinceEpoch, 35),
  (DateTime.utc(2015, 7, 1).millisecondsSinceEpoch, 36),
  (DateTime.utc(2017, 1, 1).millisecondsSinceEpoch, 37),
];

/// 某 UTC 时刻的 TAI-UTC 差值（秒）；1972 年前近似 10。
int taiMinusUtc(int utcMs) {
  var value = 10;
  for (final (ms, diff) in _leapTaiUtc) {
    if (utcMs >= ms) {
      value = diff;
    } else {
      break;
    }
  }
  return value;
}

const int _weekSec = 604800;

WeekTow _splitWeek(int total) => WeekTow(
  week: (total / _weekSec).floor(),
  tow: ((total % _weekSec) + _weekSec) % _weekSec,
  total: total,
);

/// GPS 时间（历元 1980-01-06 00:00:00 UTC）。
WeekTow gpsTimeOf(int utcMs) {
  final sec = (utcMs / 1000).floor();
  return _splitWeek(sec - 315964800 + (taiMinusUtc(utcMs) - 19));
}

/// 北斗时间（历元 2006-01-01 00:00:00 UTC）。
WeekTow bdtTimeOf(int utcMs) {
  final sec = (utcMs / 1000).floor();
  return _splitWeek(sec - 1136073600 + (taiMinusUtc(utcMs) - 33));
}

/// 伽利略时间（与 GPS 同步，历元为 GPS 第 1024 周起点）。
WeekTow gstTimeOf(int utcMs) {
  final g = gpsTimeOf(utcMs);
  return _splitWeek(g.total - 1024 * _weekSec);
}

/// 格洛纳斯时间：UTC+3 的墙上时间。
String glonassTimeText(int utcMs) {
  final d = DateTime.fromMillisecondsSinceEpoch(
    utcMs + 3 * 3600 * 1000,
    isUtc: true,
  );
  return '${_pad4(d.year)}-${paddingZero(d.month)}-${paddingZero(d.day)} '
      '${paddingZero(d.hour)}:${paddingZero(d.minute)}:${paddingZero(d.second)}';
}

/// 儒略日 JD 与简化儒略日 MJD。
JulianDay julianDayOf(int utcMs) {
  final jd = utcMs / 86400000 + 2440587.5;
  return JulianDay(jd: jd, mjd: jd - 2400000.5);
}

/// 由本地 / UTC 日期计算全部展示结果。
TimestampDetails computeTimestampDetails(
  DateTime date, {
  String locale = 'zh-Hans',
}) {
  final local = _local(date);
  final ms = local.millisecondsSinceEpoch;
  final custom = formatDateTime(local);
  return TimestampDetails(
    ts10: jsRound(ms / 1000).toString(),
    ts13: ms.toString(),
    iso8601: formatIso8601(local),
    locale: formatLocaleDateTime(local, locale),
    utc: formatUtcString(local),
    custom: custom,
    dateOnly: custom.split(' ').first,
    gps: gpsTimeOf(ms),
    bdt: bdtTimeOf(ms),
    gst: gstTimeOf(ms),
    glonass: glonassTimeText(ms),
    julian: julianDayOf(ms),
  );
}

// ==================== 输入解析 ====================

const Map<String, int> _monthIndex = {
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

DateTime? _parseStrictIso(String text) {
  text = text.trim();
  final match = RegExp(
    r'^(\d{4})-(\d{1,2})-(\d{1,2})'
    r'(?:[T ](\d{1,2}):(\d{1,2})(?::(\d{1,2})(?:\.(\d{1,9}))?)?)?'
    r'(Z|[+-]\d{2}:?\d{2})?$',
    caseSensitive: false,
  ).firstMatch(text);
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  if (month < 1 || month > 12) return null;
  if (day < 1 || day > daysInMonth(year, month - 1)) return null;
  if (match[4] != null) {
    final hour = int.parse(match[4]!);
    final minute = int.parse(match[5]!);
    final second = match[6] == null ? 0 : int.parse(match[6]!);
    if (hour > 23 || minute > 59 || second > 59) return null;
  }
  if (match[4] == null && match[8] != null) return null;
  final normalized = match[4] == null
      ? text
      : text.replaceFirst(RegExp(r'^(\d{4}-\d{1,2}-\d{1,2})\s+'), r'$1T');
  final parsed = DateTime.tryParse(normalized);
  if (parsed == null) return null;
  return parsed.isUtc ? parsed.toLocal() : parsed;
}

DateTime? _parseUtcText(String text) {
  // ISO 形式（YYYY-MM-DD HH:mm:ss / YYYY-MM-DDTHH:mm:ss）按 UTC 解释。
  final normalized = text.replaceFirstMapped(
    RegExp(r'^(\d{4}-\d{1,2}-\d{1,2})\s+'),
    (m) => '${m[1]}T',
  );
  return _parseStrictIso('${normalized}Z');
}

/// 解析输入：10/13 位（或其他位）纯数字时间戳、ISO / UTC 字符串、
/// `YYYY-MM-DD HH:mm:ss` 与常见日期格式。无法解析时返回 null。
DateTime? parseTimestampInput(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return null;

  if (RegExp(r'^\d+$').hasMatch(value)) {
    final digits = value.length == 10 ? '${value}000' : value;
    final ms = int.tryParse(digits);
    if (ms == null) return null;
    try {
      return DateTime.fromMillisecondsSinceEpoch(ms);
    } on Object {
      return null;
    }
  }

  // RFC 1123 / GMT 文本：Sun, 05 Jan 2020 03:04:05 GMT
  final rfc = RegExp(
    r'^(?:[A-Za-z]{3},\s*)?(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+'
    r'(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(?:GMT|UTC)$',
  ).firstMatch(value);
  if (rfc != null) {
    final month = _monthIndex[rfc[2]!.toLowerCase()];
    if (month != null) {
      final d = DateTime.utc(
        int.parse(rfc[3]!),
        month,
        int.parse(rfc[1]!),
        int.parse(rfc[4]!),
        int.parse(rfc[5]!),
        int.parse(rfc[6] ?? '0'),
      );
      return d.toLocal();
    }
  }

  // 末尾带 UTC / GMT 的字符串
  final utcSuffix = RegExp(r'^(.*?\d)\s+(?:UTC|GMT)$').firstMatch(value);
  if (utcSuffix != null) {
    final parsed = _parseUtcText(utcSuffix[1]!);
    if (parsed != null) return parsed;
  }

  // ISO 日期（仅日期）按 UTC 零点解释，与 JS Date 一致。
  final dateOnlyIso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  if (dateOnlyIso != null) {
    final y = int.parse(dateOnlyIso[1]!);
    final m = int.parse(dateOnlyIso[2]!);
    final d = int.parse(dateOnlyIso[3]!);
    if (m >= 1 && m <= 12 && d >= 1 && d <= daysInMonth(y, m - 1)) {
      return DateTime.utc(y, m, d).toLocal();
    }
    return null;
  }

  // 直接按 ISO 8601 / RFC 3339 解析（严格校验越界日期与时间）。
  final direct = _parseStrictIso(value);
  if (direct != null) return direct;

  // 本地日期格式：YYYY-MM-DD / YYYY/MM/DD [HH:mm[:ss[.SSS]]]
  final localMatch = RegExp(
    r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})'
    r'(?:[ T](\d{1,2}):(\d{1,2})(?::(\d{1,2})(?:\.(\d{1,6}))?)?)?$',
  ).firstMatch(value);
  if (localMatch != null) {
    final y = int.parse(localMatch[1]!);
    final m = int.parse(localMatch[2]!);
    final d = int.parse(localMatch[3]!);
    if (m < 1 || m > 12 || d < 1 || d > daysInMonth(y, m - 1)) {
      return null;
    }
    final h = localMatch[4] == null ? 0 : int.parse(localMatch[4]!);
    final mi = localMatch[5] == null ? 0 : int.parse(localMatch[5]!);
    final sec = localMatch[6] == null ? 0 : int.parse(localMatch[6]!);
    var ms = 0;
    final frac = localMatch[7];
    if (frac != null && frac.isNotEmpty) {
      ms = int.parse(frac.padRight(3, '0').substring(0, 3));
    }
    if (h > 23 || mi > 59 || sec > 59) return null;
    return DateTime(y, m, d, h, mi, sec, ms);
  }

  return null;
}

/// 快捷时间项的顺序与 key。
const List<String> kTimePresetKeys = <String>[
  'nowTs',
  'now',
  'lastW',
  'nextW',
  'lastM',
  'nextM',
  'mBegin',
  'mEnd',
  'lmBegin',
  'lmEnd',
  'nmBegin',
  'nmEnd',
];

/// 按 key 与「现在」计算快捷时间项的值。
String timePresetValue(String key, DateTime now) {
  switch (key) {
    case 'nowTs':
      return _local(now).millisecondsSinceEpoch.toString();
    case 'now':
      return formatDateTime(now);
    case 'lastW':
      return formatDateTime(getLastWeek(now));
    case 'nextW':
      return formatDateTime(getNextWeek(now));
    case 'lastM':
      return formatDateTime(getLastMonth(now));
    case 'nextM':
      return formatDateTime(getNextMonth(now));
    case 'mBegin':
      return formatDateTime(getMonthBegin(now));
    case 'mEnd':
      return formatDateTime(getMonthEnd(now));
    case 'lmBegin':
      return formatDateTime(getLastMonthBegin(now));
    case 'lmEnd':
      return formatDateTime(getLastMonthEnd(now));
    case 'nmBegin':
      return formatDateTime(getNextMonthBegin(now));
    case 'nmEnd':
      return formatDateTime(getNextMonthEnd(now));
  }
  return '';
}
