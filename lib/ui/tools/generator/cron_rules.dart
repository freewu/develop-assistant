/// Cron 规则：字段定义 / 表达式构建 / 表达式解析 / 最近触发时间（纯 Dart）。
library;

import 'dart:math' as math;

/// 字段模式。
enum CronMode { any, range, step, list }

/// 字段标识（标准格式顺序：秒 分 时 日 月 周 年）。
enum CronFieldKey { second, minute, hour, day, month, week, year }

/// 表达式格式。
enum CronFormatValue { standard, linux }

/// 解析错误提示语言。
enum CronLocale { zhCN, zhTW, en }

/// 单个字段上限/下限与提示。
class CronFieldMeta {
  const CronFieldMeta({
    required this.key,
    required this.label,
    required this.min,
    required this.max,
    required this.tip,
    this.optionsLabel,
  });

  final CronFieldKey key;
  final String label;
  final int min;
  final int max;
  final String tip;

  /// 指定值时显示的文字（默认纯数字）。
  final String Function(int)? optionsLabel;
}

String _zhWeekOptionLabel(int v) => v == 0
    ? '周日 (0)'
    : v == 7
    ? '周日 (7)'
    : '周${<String>['', '一', '二', '三', '四', '五', '六'][v]} ($v)';

const Map<CronFieldKey, CronFieldMeta> kCronFieldMeta =
    <CronFieldKey, CronFieldMeta>{
      CronFieldKey.second: CronFieldMeta(
        key: CronFieldKey.second,
        label: '秒',
        min: 0,
        max: 59,
        tip: '0-59',
      ),
      CronFieldKey.minute: CronFieldMeta(
        key: CronFieldKey.minute,
        label: '分',
        min: 0,
        max: 59,
        tip: '0-59',
      ),
      CronFieldKey.hour: CronFieldMeta(
        key: CronFieldKey.hour,
        label: '时',
        min: 0,
        max: 23,
        tip: '0-23',
      ),
      CronFieldKey.day: CronFieldMeta(
        key: CronFieldKey.day,
        label: '日',
        min: 1,
        max: 31,
        tip: '1-31',
      ),
      CronFieldKey.month: CronFieldMeta(
        key: CronFieldKey.month,
        label: '月',
        min: 1,
        max: 12,
        tip: '1-12',
      ),
      CronFieldKey.week: CronFieldMeta(
        key: CronFieldKey.week,
        label: '周',
        min: 0,
        max: 7,
        tip: '0 与 7 均表示周日',
        optionsLabel: _zhWeekOptionLabel,
      ),
      CronFieldKey.year: CronFieldMeta(
        key: CronFieldKey.year,
        label: '年',
        min: 2024,
        max: 2099,
        tip: '仅标准格式 (可选)',
      ),
    };

/// 标准格式字段顺序：秒 分 时 日 月 周 年。
const List<CronFieldKey> kCronFieldOrder = <CronFieldKey>[
  CronFieldKey.second,
  CronFieldKey.minute,
  CronFieldKey.hour,
  CronFieldKey.day,
  CronFieldKey.month,
  CronFieldKey.week,
  CronFieldKey.year,
];

const List<CronFieldKey> kCronLinuxKeys = <CronFieldKey>[
  CronFieldKey.minute,
  CronFieldKey.hour,
  CronFieldKey.day,
  CronFieldKey.month,
  CronFieldKey.week,
];

/// 字段当前值（不可变）。
class CronFieldValue {
  const CronFieldValue({
    this.mode = CronMode.any,
    this.from,
    this.to,
    this.step,
    this.list,
  });

  final CronMode mode;
  final int? from;
  final int? to;
  final int? step;
  final List<int>? list;

  CronFieldValue copyWith({
    CronMode? mode,
    int? from,
    int? to,
    int? step,
    List<int>? list,
  }) => CronFieldValue(
    mode: mode ?? this.mode,
    from: from ?? this.from,
    to: to ?? this.to,
    step: step ?? this.step,
    list: list ?? this.list,
  );
}

const CronFieldValue kAnyFieldValue = CronFieldValue();

CronFieldValue newFieldValue() => const CronFieldValue();

/// 表达式格式定义。
class CronFormatDef {
  const CronFormatDef({
    required this.value,
    required this.label,
    required this.keys,
  });

  final CronFormatValue value;
  final String label;
  final List<CronFieldKey> keys;
}

const List<CronFormatDef> kCronFormatList = <CronFormatDef>[
  CronFormatDef(
    value: CronFormatValue.standard,
    label: '标准 (秒 分 时 日 月 周 年)',
    keys: kCronFieldOrder,
  ),
  CronFormatDef(
    value: CronFormatValue.linux,
    label: 'Linux (分 时 日 月 周, 无秒/年)',
    keys: kCronLinuxKeys,
  ),
];

Map<CronFieldKey, CronFieldValue> defaultCronValues() =>
    <CronFieldKey, CronFieldValue>{
      for (final k in kCronFieldOrder) k: newFieldValue(),
    };

int _clamp(int n, int min, int max) => math.min(max, math.max(min, n));

/// 渲染单个字段为 cron 片段。
String renderField(CronFieldValue fv, CronFieldMeta meta) {
  switch (fv.mode) {
    case CronMode.any:
      return '*';
    case CronMode.range:
      final lo = _clamp(
        math.min(fv.from ?? meta.min, fv.to ?? meta.max),
        meta.min,
        meta.max,
      );
      final hi = _clamp(
        math.max(fv.from ?? meta.min, fv.to ?? meta.max),
        meta.min,
        meta.max,
      );
      return '$lo-$hi';
    case CronMode.step:
      return '*/${math.max(1, (fv.step ?? 1))}';
    case CronMode.list:
      final arr =
          (fv.list ?? const <int>[])
              .map((n) => _clamp(n, meta.min, meta.max))
              .toSet()
              .toList()
            ..sort();
      return arr.isEmpty ? '*' : arr.join(',');
  }
}

/// 按格式构建完整 cron 表达式。
String buildCronExpr(
  CronFormatValue format,
  Map<CronFieldKey, CronFieldValue> values,
) {
  final def = kCronFormatList.firstWhere(
    (f) => f.value == format,
    orElse: () => kCronFormatList[1],
  );
  return def.keys
      .map((k) => renderField(values[k]!, kCronFieldMeta[k]!))
      .join(' ');
}

/// 预设。
class CronPreset {
  const CronPreset({
    required this.label,
    this.note,
    this.onlyStandard = false,
    required this.values,
  });

  final String label;
  final String? note;
  final bool onlyStandard;
  final Map<CronFieldKey, CronFieldValue> values;
}

const List<CronPreset> kCronPresets = <CronPreset>[
  CronPreset(
    label: '每 1 秒',
    note: '每秒执行',
    onlyStandard: true,
    values: <CronFieldKey, CronFieldValue>{
      CronFieldKey.second: CronFieldValue(mode: CronMode.step, step: 1),
    },
  ),
  CronPreset(
    label: '每 30 秒',
    onlyStandard: true,
    values: <CronFieldKey, CronFieldValue>{
      CronFieldKey.second: CronFieldValue(mode: CronMode.step, step: 30),
    },
  ),
  CronPreset(
    label: '每 1 分钟',
    values: <CronFieldKey, CronFieldValue>{
      CronFieldKey.second: CronFieldValue(mode: CronMode.list, list: <int>[0]),
    },
  ),
  CronPreset(
    label: '每 5 分钟',
    values: <CronFieldKey, CronFieldValue>{
      CronFieldKey.second: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.minute: CronFieldValue(mode: CronMode.step, step: 5),
    },
  ),
  CronPreset(
    label: '每小时整点',
    values: <CronFieldKey, CronFieldValue>{
      CronFieldKey.second: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.minute: CronFieldValue(mode: CronMode.list, list: <int>[0]),
    },
  ),
  CronPreset(
    label: '每天 00:00',
    values: <CronFieldKey, CronFieldValue>{
      CronFieldKey.second: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.minute: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.hour: CronFieldValue(mode: CronMode.list, list: <int>[0]),
    },
  ),
  CronPreset(
    label: '每周一 09:00',
    values: <CronFieldKey, CronFieldValue>{
      CronFieldKey.second: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.minute: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.hour: CronFieldValue(mode: CronMode.list, list: <int>[9]),
      CronFieldKey.week: CronFieldValue(mode: CronMode.list, list: <int>[1]),
    },
  ),
  CronPreset(
    label: '每月 1 日 00:00',
    values: <CronFieldKey, CronFieldValue>{
      CronFieldKey.second: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.minute: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.hour: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.day: CronFieldValue(mode: CronMode.list, list: <int>[1]),
    },
  ),
  CronPreset(
    label: '每年 1 月 1 日 00:00',
    values: <CronFieldKey, CronFieldValue>{
      CronFieldKey.second: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.minute: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.hour: CronFieldValue(mode: CronMode.list, list: <int>[0]),
      CronFieldKey.day: CronFieldValue(mode: CronMode.list, list: <int>[1]),
      CronFieldKey.month: CronFieldValue(mode: CronMode.list, list: <int>[1]),
    },
  ),
];

/// 应用预设：先全部重置为任意，再把预设覆盖到该格式可见的字段上。
Map<CronFieldKey, CronFieldValue> applyPreset(
  CronFormatValue format,
  CronPreset preset,
) {
  final def = kCronFormatList.firstWhere(
    (f) => f.value == format,
    orElse: () => kCronFormatList[1],
  );
  final next = defaultCronValues();
  for (final k in def.keys) {
    final pv = preset.values[k];
    if (pv != null) {
      next[k] = CronFieldValue(
        mode: pv.mode,
        from: pv.from,
        to: pv.to,
        step: pv.step,
        list: pv.list != null ? List<int>.of(pv.list!) : null,
      );
    }
  }
  return next;
}

/// 指定值下拉选项。
class CronOption {
  const CronOption(this.value, this.label);

  final int value;
  final String label;
}

/// 字段的全部候选数值。
List<CronOption> optionsFor(CronFieldMeta meta) => <CronOption>[
  for (var n = meta.min; n <= meta.max; n++)
    CronOption(n, meta.optionsLabel != null ? meta.optionsLabel!(n) : '$n'),
];

// ---------- 表达式解析 / 最近触发时间 ----------

/// 解析错误。
class CronParseException implements Exception {
  const CronParseException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ParsedCronField {
  const ParsedCronField({
    required this.key,
    required this.raw,
    required this.any,
    required this.allow,
    required this.desc,
  });

  final CronFieldKey key;
  final String raw;
  final bool any;
  final List<int> allow;
  final String desc;
}

class ParsedCronRule {
  const ParsedCronRule({
    required this.format,
    required this.keys,
    required this.fields,
  });

  final CronFormatValue format;
  final List<CronFieldKey> keys;
  final List<ParsedCronField> fields;
}

const Map<String, int> _monthNames = <String, int>{
  'JAN': 1,
  'FEB': 2,
  'MAR': 3,
  'APR': 4,
  'MAY': 5,
  'JUN': 6,
  'JUL': 7,
  'AUG': 8,
  'SEP': 9,
  'OCT': 10,
  'NOV': 11,
  'DEC': 12,
};

const Map<String, int> _weekNames = <String, int>{
  'SUN': 0,
  'MON': 1,
  'TUE': 2,
  'WED': 3,
  'THU': 4,
  'FRI': 5,
  'SAT': 6,
};

int? _nameValue(CronFieldMeta meta, String raw) {
  final up = raw.toUpperCase();
  if (meta.key == CronFieldKey.month) return _monthNames[up];
  if (meta.key == CronFieldKey.week) return _weekNames[up];
  return null;
}

const Map<CronLocale, Map<CronFieldKey, String>> _fieldName =
    <CronLocale, Map<CronFieldKey, String>>{
      CronLocale.zhCN: <CronFieldKey, String>{
        CronFieldKey.second: '秒',
        CronFieldKey.minute: '分',
        CronFieldKey.hour: '时',
        CronFieldKey.day: '日',
        CronFieldKey.month: '月',
        CronFieldKey.week: '周',
        CronFieldKey.year: '年',
      },
      CronLocale.zhTW: <CronFieldKey, String>{
        CronFieldKey.second: '秒',
        CronFieldKey.minute: '分',
        CronFieldKey.hour: '時',
        CronFieldKey.day: '日',
        CronFieldKey.month: '月',
        CronFieldKey.week: '週',
        CronFieldKey.year: '年',
      },
      CronLocale.en: <CronFieldKey, String>{
        CronFieldKey.second: 's',
        CronFieldKey.minute: 'm',
        CronFieldKey.hour: 'h',
        CronFieldKey.day: 'd',
        CronFieldKey.month: 'mo',
        CronFieldKey.week: 'w',
        CronFieldKey.year: 'y',
      },
    };

const Map<CronLocale, List<String>> _weekName = <CronLocale, List<String>>{
  CronLocale.zhCN: <String>['周日', '周一', '周二', '周三', '周四', '周五', '周六'],
  CronLocale.zhTW: <String>['週日', '週一', '週二', '週三', '週四', '週五', '週六'],
  CronLocale.en: <String>['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
};

/// 周选项标签（如 `周一 (1)`）。
String cronWeekOptionLabel(CronLocale loc, int v) => v == 0 || v == 7
    ? '${_weekName[loc]![0]} ($v)'
    : '${_weekName[loc]![v]} ($v)';

/// 周几名称。
String cronWeekName(CronLocale loc, int d) =>
    d >= 0 && d < 7 ? _weekName[loc]![d] : '';

const Map<CronLocale, Map<String, String>> _tpl =
    <CronLocale, Map<String, String>>{
      CronLocale.zhCN: <String, String>{
        'anyTag': '任意 (*)',
        'fragAny': '任意',
        'fragStep': '每 {n} 个',
        'fragRangeStep': '{a}-{b} 内每 {n}',
        'fragRange': '{a}-{b}',
        'join': '、',
        'errRange': '字段「{f}」取值 {v} 超出范围 {min}-{max}',
        'errEmpty': '字段「{f}」存在空项',
        'errStep': '字段「{f}」步长无效: {s}',
        'errRange2': '字段「{f}」范围无效: {p}',
        'errValue': '字段「{f}」无法识别的取值: {v}',
        'errNone': '字段「{f}」没有可取值',
        'errCount': '字段数量应为 {n} 个 ({list}), 实际输入 {got} 个',
      },
      CronLocale.zhTW: <String, String>{
        'anyTag': '任意 (*)',
        'fragAny': '任意',
        'fragStep': '每 {n} 個',
        'fragRangeStep': '{a}-{b} 內每 {n}',
        'fragRange': '{a}-{b}',
        'join': '、',
        'errRange': '欄位「{f}」取值 {v} 超出範圍 {min}-{max}',
        'errEmpty': '欄位「{f}」存在空白項目',
        'errStep': '欄位「{f}」步長無效: {s}',
        'errRange2': '欄位「{f}」範圍無效: {p}',
        'errValue': '欄位「{f}」無法辨識的取值: {v}',
        'errNone': '欄位「{f}」沒有可取值',
        'errCount': '欄位數量應為 {n} 個 ({list}), 實際輸入 {got} 個',
      },
      CronLocale.en: <String, String>{
        'anyTag': 'Any (*)',
        'fragAny': 'any',
        'fragStep': 'every {n}',
        'fragRangeStep': '{a}-{b} every {n}',
        'fragRange': '{a}-{b}',
        'join': ', ',
        'errRange': 'Field “{f}”: value {v} out of range {min}-{max}',
        'errEmpty': 'Field “{f}”: contains an empty item',
        'errStep': 'Field “{f}”: invalid step “{s}”',
        'errRange2': 'Field “{f}”: invalid range “{p}”',
        'errValue': 'Field “{f}”: unrecognized value “{v}”',
        'errNone': 'Field “{f}”: no usable value',
        'errCount': 'Expected {n} fields ({list}), got {got}',
      },
    };

String _fmt(String tpl, Map<String, Object> vars) =>
    tpl.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) {
      final key = m.group(1)!;
      return '${vars[key] ?? ''}';
    });

/// 模仿 JS `parseInt`: 取前导可选符号与数字，解析不到返回 null。
int? _parseIntPrefix(String raw) {
  final s = raw.trim();
  final m = RegExp(r'^[+-]?\d+').firstMatch(s);
  if (m == null) return null;
  return int.tryParse(m.group(0)!);
}

final RegExp _parseIntStrict = RegExp(r'^[+-]?\d+$');

ParsedCronField _parseFieldSegment(
  String expr,
  CronFieldMeta meta, [
  CronLocale loc = CronLocale.zhCN,
]) {
  final seg = expr.trim();
  final allow = <int>{};
  final frags = <String>[];
  final l = _tpl[loc]!;
  final field = _fieldName[loc]![meta.key]!;

  void pushRange(int a, int b, int step) {
    final lo = math.min(a, b);
    final hi = math.max(a, b);
    if (lo < meta.min || hi > meta.max) {
      final v = lo < meta.min ? lo : hi;
      throw CronParseException(
        _fmt(l['errRange']!, <String, Object>{
          'f': field,
          'v': v,
          'min': meta.min,
          'max': meta.max,
        }),
      );
    }
    for (var v = lo; v <= hi; v += step) {
      allow.add(v);
    }
  }

  if (seg == '*') {
    return ParsedCronField(
      key: meta.key,
      raw: seg,
      any: true,
      allow: const <int>[],
      desc: l['anyTag']!,
    );
  }

  for (final part in seg.split(',')) {
    final p = part.trim();
    if (p.isEmpty) {
      throw CronParseException(
        _fmt(l['errEmpty']!, <String, Object>{'f': field}),
      );
    }
    var body = p;
    var step = 1;
    final slashIdx = p.indexOf('/');
    if (slashIdx >= 0) {
      body = p.substring(0, slashIdx);
      final sRaw = p.substring(slashIdx + 1).trim();
      final parsed = _parseIntPrefix(sRaw);
      if (parsed == null || parsed < 1) {
        throw CronParseException(
          _fmt(l['errStep']!, <String, Object>{'f': field, 's': sRaw}),
        );
      }
      step = parsed;
    }
    if (body == '*') {
      pushRange(meta.min, meta.max, step);
      frags.add(
        step > 1
            ? _fmt(l['fragStep']!, <String, Object>{'n': step})
            : l['fragAny']!,
      );
    } else {
      final dashIdx = body.indexOf('-');
      if (dashIdx >= 0) {
        final aRaw = body.substring(0, dashIdx).trim();
        final bRaw = body.substring(dashIdx + 1).trim();
        var a = _parseIntStrict.hasMatch(aRaw) ? int.tryParse(aRaw) : null;
        var b = _parseIntStrict.hasMatch(bRaw) ? int.tryParse(bRaw) : null;
        a ??= _nameValue(meta, aRaw);
        b ??= _nameValue(meta, bRaw);
        if (a == null || b == null) {
          throw CronParseException(
            _fmt(l['errRange2']!, <String, Object>{'f': field, 'p': p}),
          );
        }
        pushRange(a, b, step);
        final lo = math.min(a, b);
        final hi = math.max(a, b);
        frags.add(
          step > 1
              ? _fmt(l['fragRangeStep']!, <String, Object>{
                  'a': lo,
                  'b': hi,
                  'n': step,
                })
              : _fmt(l['fragRange']!, <String, Object>{'a': lo, 'b': hi}),
        );
      } else {
        var v = _parseIntStrict.hasMatch(body) ? int.tryParse(body) : null;
        v ??= _nameValue(meta, body);
        if (v == null) {
          throw CronParseException(
            _fmt(l['errValue']!, <String, Object>{'f': field, 'v': body}),
          );
        }
        pushRange(v, v, 1);
        final label = meta.optionsLabel != null && meta.key == CronFieldKey.week
            ? cronWeekOptionLabel(loc, v)
            : '$v';
        frags.add(label);
      }
    }
  }

  final arr = allow.toList()..sort();
  if (arr.isEmpty) {
    throw CronParseException(_fmt(l['errNone']!, <String, Object>{'f': field}));
  }
  return ParsedCronField(
    key: meta.key,
    raw: seg,
    any: false,
    allow: arr,
    desc: frags.join(l['join']!),
  );
}

/// 解析完整 cron 表达式（字段数须与所选格式一致），非法时抛出
/// [CronParseException]。
ParsedCronRule parseCronExpr(
  String expr,
  CronFormatValue format, {
  CronLocale locale = CronLocale.zhCN,
}) {
  final def = kCronFormatList.firstWhere(
    (f) => f.value == format,
    orElse: () => kCronFormatList[0],
  );
  final segs = expr
      .trim()
      .split(RegExp(r'\s+'))
      .where((s) => s.isNotEmpty)
      .toList();
  final l = _tpl[locale]!;
  if (segs.length != def.keys.length) {
    final expect = def.keys.map((k) => _fieldName[locale]![k]!).join(' ');
    throw CronParseException(
      _fmt(l['errCount']!, <String, Object>{
        'n': def.keys.length,
        'list': expect,
        'got': segs.length,
      }),
    );
  }
  final fields = <ParsedCronField>[
    for (var i = 0; i < def.keys.length; i++)
      _parseFieldSegment(segs[i], kCronFieldMeta[def.keys[i]]!, locale),
  ];
  return ParsedCronRule(format: format, keys: def.keys, fields: fields);
}

List<int> _fullRange(int min, int max) => <int>[
  for (var n = min; n <= max; n++) n,
];

/// 计算未来 [count] 次触发时间（日与周同时受限时按「或」匹配，参照 Vixie cron）。
List<DateTime> nextCronTimes(
  ParsedCronRule rule, {
  DateTime? from,
  int count = 10,
}) {
  final start = from ?? DateTime.now();
  ParsedCronField? byKey(CronFieldKey k) {
    for (final f in rule.fields) {
      if (f.key == k) return f;
    }
    return null;
  }

  final hasSec = rule.keys.contains(CronFieldKey.second);
  final secField = byKey(CronFieldKey.second);
  final minField = byKey(CronFieldKey.minute);
  final hourField = byKey(CronFieldKey.hour);
  final dayField = byKey(CronFieldKey.day);
  final monthField = byKey(CronFieldKey.month);
  final weekField = byKey(CronFieldKey.week);
  final yearField = byKey(CronFieldKey.year);

  final secs = !hasSec
      ? <int>[0]
      : (secField?.any ?? true)
      ? _fullRange(0, 59)
      : (secField?.allow ?? <int>[0]);
  final mins = (minField?.any ?? true)
      ? _fullRange(0, 59)
      : (minField?.allow ?? _fullRange(0, 59));
  final hours = (hourField?.any ?? true)
      ? _fullRange(0, 23)
      : (hourField?.allow ?? _fullRange(0, 23));
  final months = (monthField?.any ?? true)
      ? _fullRange(1, 12)
      : (monthField?.allow ?? _fullRange(1, 12));
  final years = yearField != null && !yearField.any ? yearField.allow : null;
  final capYear = years != null && years.isNotEmpty
      ? years.reduce(math.max)
      : 2099;

  final domRes = dayField != null && !dayField.any;
  final dowRes = weekField != null && !weekField.any;
  final doms = dayField?.allow ?? const <int>[];
  final dows = weekField?.allow ?? const <int>[];

  final out = <DateTime>[];
  final fromMs = start.millisecondsSinceEpoch;
  final cursor = DateTime(start.year, start.month, start.day);
  var guard = 0;

  while (out.length < count && guard++ < 200000) {
    final y = cursor.year;
    if (y > capYear) break;
    if (y < start.year) {
      cursor.add(const Duration(days: 1));
      // 用日期构造避免夏令时偏移累积
      continue;
    }
    if (years != null && !years.contains(y)) {
      cursor.add(const Duration(days: 1));
      continue;
    }
    final mo = cursor.month;
    if (!months.contains(mo)) {
      cursor.add(const Duration(days: 1));
      continue;
    }
    final d = cursor.day;
    final dow = cursor.weekday % 7; // DateTime.weekday: 周一=1...周日=7 -> 周日=0

    final domOk = !domRes || doms.contains(d);
    final dowOk =
        !dowRes || dows.contains(dow) || (dow == 0 && dows.contains(7));
    final dayOk = (domRes && dowRes)
        ? (domOk || dowOk)
        : domRes
        ? domOk
        : dowRes
        ? dowOk
        : true;

    if (dayOk) {
      for (final h in hours) {
        for (final mi in mins) {
          for (final s in secs) {
            final t = DateTime(y, mo, d, h, mi, s);
            if (t.millisecondsSinceEpoch > fromMs) {
              out.add(t);
              if (out.length >= count) return out;
            }
          }
        }
      }
    }
    cursor.add(const Duration(days: 1));
  }
  return out;
}
