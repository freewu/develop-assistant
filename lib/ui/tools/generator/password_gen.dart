/// 密码生成与强度检测（纯 Dart，不依赖 Flutter）。
///
/// - [genPassword]：使用 [Random.secure] 安全随机生成；
/// - [passwordStrength]：字符集熵 + 常见弱口令库 + 连续重复惩罚的启发式评估。
library;

import 'dart:math' as math;

/// 密码生成选项。
class PwOptions {
  const PwOptions({
    this.length = 16,
    this.upper = true,
    this.lower = true,
    this.digit = true,
    this.symbol = true,
    this.excludeAmbiguous = true,
  });

  /// 长度（自动收敛到 4~128）。
  final int length;
  final bool upper;
  final bool lower;
  final bool digit;
  final bool symbol;

  /// 排除易混淆字符（IOlo01 等）。
  final bool excludeAmbiguous;
}

const int pwLengthMin = 4;
const int pwLengthMax = 128;

const Set<String> _ambiguous = <String>{'I', 'O', 'l', 'o', '0', '1'};

const Map<String, String> _charsets = <String, String>{
  'upper': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
  'lower': 'abcdefghijklmnopqrstuvwxyz',
  'digit': '0123456789',
  'symbol': '!@#\$%^&*()-_=+[]{}:,.?/|~',
};

int _clamp(int v, int min, int max) => math.min(math.max(v, min), max);

final math.Random _random = math.Random.secure();

int _randInt(int max) => _random.nextInt(max);

List<T> _shuffle<T>(List<T> arr) {
  for (var i = arr.length - 1; i > 0; i--) {
    final j = _randInt(i + 1);
    final t = arr[i];
    arr[i] = arr[j];
    arr[j] = t;
  }
  return arr;
}

String _pick(String key, bool excludeAmbiguous) {
  var s = _charsets[key]!;
  if (excludeAmbiguous) {
    s = s.split('').where((c) => !_ambiguous.contains(c)).join();
  }
  return s;
}

/// 生成随机密码。
///
/// 选中的字符集至少各出现一次；全部关闭或池为空时回退为小写 + 数字。
String genPassword([PwOptions options = const PwOptions()]) {
  final length = _clamp(options.length.round(), pwLengthMin, pwLengthMax);
  var upper = options.upper;
  var lower = options.lower;
  var digit = options.digit;
  var symbol = options.symbol;
  final excludeAmbiguous = options.excludeAmbiguous;

  var pool = '';
  if (upper) pool += _pick('upper', excludeAmbiguous);
  if (lower) pool += _pick('lower', excludeAmbiguous);
  if (digit) pool += _pick('digit', excludeAmbiguous);
  if (symbol) pool += _pick('symbol', excludeAmbiguous);

  if (pool.isEmpty) {
    upper = false;
    lower = true;
    digit = true;
    symbol = false;
    pool = _pick('lower', excludeAmbiguous) + _pick('digit', excludeAmbiguous);
  }

  final parts = <String>[];
  void each(String key, bool on) {
    if (!on) return;
    final s = _pick(key, excludeAmbiguous);
    if (s.isNotEmpty) {
      parts.add(s[_randInt(s.length)]);
    }
  }

  each('upper', upper);
  each('lower', lower);
  each('digit', digit);
  each('symbol', symbol);

  while (parts.length < length) {
    parts.add(pool[_randInt(pool.length)]);
  }

  final pw = _shuffle(parts).join();
  return pw.length > length ? pw.substring(0, length) : pw;
}

// ---------------- 强度检测 ----------------

/// 强度等级标识。
enum StrengthKey { veryWeak, weak, medium, strong, veryStrong }

/// 强度等级。
class StrengthLevel {
  const StrengthLevel({
    required this.score,
    required this.key,
    required this.label,
    required this.color,
    required this.desc,
  });

  final int score;
  final StrengthKey key;
  final String label;
  final String color;
  final String desc;
}

const List<StrengthLevel> kStrengthLevels = <StrengthLevel>[
  StrengthLevel(
    score: 0,
    key: StrengthKey.veryWeak,
    label: '极弱',
    color: '#ff4d4f',
    desc: '极易被暴力/字典破解, 请勿使用',
  ),
  StrengthLevel(
    score: 1,
    key: StrengthKey.weak,
    label: '弱',
    color: '#fa8c16',
    desc: '容易被破解, 建议增加长度与字符类型',
  ),
  StrengthLevel(
    score: 2,
    key: StrengthKey.medium,
    label: '一般',
    color: '#fadb14',
    desc: '对普通场景可用, 敏感账户建议加强',
  ),
  StrengthLevel(
    score: 3,
    key: StrengthKey.strong,
    label: '强',
    color: '#52c41a',
    desc: '当前配置较难被暴力破解',
  ),
  StrengthLevel(
    score: 4,
    key: StrengthKey.veryStrong,
    label: '极强',
    color: '#1677ff',
    desc: '按现有算力需极长时间, 安全性很高',
  ),
];

const List<String> _blacklist = <String>[
  'password',
  'passw0rd',
  'password1',
  'password123',
  'pass1234',
  '123456',
  '1234567',
  '12345678',
  '123456789',
  '1234567890',
  '12345',
  '1234',
  '123',
  '123123',
  '123321',
  '112233',
  '121212',
  '111111',
  '11111111',
  '000000',
  '666666',
  '888888',
  '999999',
  '123456a',
  'a123456',
  'qwerty',
  'qwertyuiop',
  'qwerty123',
  '1q2w3e4r',
  '1qaz2wsx',
  'zaq12wsx',
  'zxcvbnm',
  'asdfghjkl',
  'asdf',
  'abc',
  'abcd',
  'abc123',
  'abc123456',
  'abcdef',
  'abcdefg',
  'abcdefgh',
  'abcdefghij',
  'aaaaaa',
  'admin',
  'administrator',
  'root',
  'toor',
  'guest',
  'test',
  'testing',
  'default',
  'welcome',
  'welcome1',
  'iloveyou',
  'iloveu',
  'letmein',
  'fuckyou',
  'monkey',
  'dragon',
  'master',
  'superman',
  'football',
  'baseball',
  'shadow',
  'princess',
  'sunshine',
  'trustno1',
  'mustang',
  'batman',
  'samsung',
  'naruto',
  'photoshop',
  'qazwsx',
  'hello',
  'hello123',
  'love',
  'lovely',
  'jesus',
  'whatever',
  'woaini',
  'woshishui',
  'aini1314',
  '5201314',
  '1314520',
  '7758521',
  'taobao',
  'qq123456',
  'woyaojia',
  'wang123',
  'zhang123',
  'li123456',
  'chen123',
  'yang123',
  'zhao123',
  'liu123',
  'china123',
  'chinese',
  'beijing2008',
  '520520',
  'woaini520',
  '19931013',
  '19891230',
  '520131',
  'apple',
  'google',
  'microsoft',
  'qq123',
  'woaini1314',
  'gaia',
  'daniel',
];

const List<String> _sequences = <String>[
  'qwertyuiop',
  'asdfghjkl',
  'zxcvbnm',
  'abcdefghijklmnopqrstuvwxyz',
  'abcdefghijklmnop',
  '1234567890',
  '0987654321',
  '87654321',
];

bool _isLowerLetter(String? c) => c != null && RegExp(r'^[a-z]').hasMatch(c);

String _leetDecode(String pw) {
  final lower = pw.toLowerCase();
  const map = <String, String>{
    '@': 'a',
    '\$': 's',
    '!': 'i',
    '0': 'o',
    '1': 'i',
    '3': 'e',
  };
  final out = StringBuffer();
  for (var i = 0; i < lower.length; i++) {
    final ch = lower[i];
    final mapped = map[ch];
    if (mapped != null) {
      final isDigitLike = ch == '0' || ch == '1' || ch == '3';
      final prev = i > 0 ? lower[i - 1] : null;
      final next = i + 1 < lower.length ? lower[i + 1] : null;
      final insideWord = _isLowerLetter(prev) && _isLowerLetter(next);
      if (!isDigitLike || insideWord) {
        out.write(mapped);
        continue;
      }
    }
    out.write(ch);
  }
  return out.toString();
}

bool _hasSequence(String s) {
  for (final seq in _sequences) {
    for (var i = 0; i + 5 <= seq.length; i++) {
      if (s.contains(seq.substring(i, i + 5))) return true;
    }
  }
  return false;
}

bool _matchWeakList(String pw) {
  final raw = pw.toLowerCase();
  final decoded = _leetDecode(pw);
  final stem = decoded.replaceFirst(RegExp(r'[^a-z]+$'), '');
  return _blacklist.contains(raw) ||
      _blacklist.contains(decoded) ||
      (stem.length >= 3 && _blacklist.contains(stem));
}

/// 强度检查项的类型（界面按类型本地化）。
enum PwCheckKind {
  length,
  mixedCase,
  digit,
  symbol,
  notInWeakList,
  noRepeatRun,
  noSequence,
}

/// 单条强度检查。
class PwCheck {
  const PwCheck({
    required this.ok,
    required this.label,
    required this.kind,
    this.value,
  });

  final bool ok;
  final String label;
  final PwCheckKind kind;
  final int? value;
}

/// 密码强度评估结果。
class StrengthResult {
  const StrengthResult({
    required this.score,
    required this.level,
    required this.entropy,
    required this.crackedList,
    required this.maxRun,
    required this.foundSequence,
    required this.checks,
    required this.onlineSec,
    required this.offlineSec,
  });

  /// 0~4。
  final int score;
  final StrengthLevel level;

  /// 估算熵（bit）。
  final double entropy;
  final bool crackedList;
  final int maxRun;
  final bool foundSequence;
  final List<PwCheck> checks;

  /// 按每秒 1000 次在线猜测的预计破解秒数。
  final double onlineSec;

  /// 按每秒 1e12 次离线猜测的预计破解秒数。
  final double offlineSec;
}

const StrengthResult _emptyStrength = StrengthResult(
  score: 0,
  level: StrengthLevel(
    score: 0,
    key: StrengthKey.veryWeak,
    label: '极弱',
    color: '#ff4d4f',
    desc: '极易被暴力/字典破解, 请勿使用',
  ),
  entropy: 0,
  crackedList: false,
  maxRun: 0,
  foundSequence: false,
  checks: <PwCheck>[],
  onlineSec: 0,
  offlineSec: 0,
);

/// 评估密码强度。
StrengthResult passwordStrength(String pw) {
  if (pw.isEmpty) return _emptyStrength;

  final len = pw.length;
  final hasLower = RegExp(r'[a-z]').hasMatch(pw);
  final hasUpper = RegExp(r'[A-Z]').hasMatch(pw);
  final hasDigit = RegExp(r'\d').hasMatch(pw);
  final hasCjk = RegExp(r'[\u4e00-\u9fff]').hasMatch(pw);
  final hasSymbol = RegExp(r'[^a-zA-Z0-9\u4e00-\u9fff]').hasMatch(pw);

  var pool = 0;
  if (hasLower) pool += 26;
  if (hasUpper) pool += 26;
  if (hasDigit) pool += 10;
  if (hasSymbol) pool += 33;
  if (hasCjk) pool += 2000;
  if (pool == 0) pool = 1;
  final entropy = len * (math.log(pool) / math.ln2);

  var maxRun = 0;
  var run = 1;
  for (var i = 1; i < len; i++) {
    if (pw[i] == pw[i - 1]) {
      run += 1;
    } else {
      if (run > maxRun) maxRun = run;
      run = 1;
    }
  }
  if (run > maxRun) maxRun = run;

  final crackedList = _matchWeakList(pw);
  final foundSequence =
      _hasSequence(pw.toLowerCase()) || _hasSequence(_leetDecode(pw));

  int score;
  if (len < 4) {
    score = 0;
  } else if (crackedList) {
    score = 0;
  } else if (entropy >= 90) {
    score = 4;
  } else if (entropy >= 60) {
    score = 3;
  } else if (entropy >= 42) {
    score = 2;
  } else if (entropy >= 26) {
    score = 1;
  } else {
    score = 0;
  }

  if (foundSequence) score = math.min(score, 1);
  if (maxRun >= 3) score = math.max(0, score - 1);
  if (len < 8) score = math.min(score, 1);

  final level = kStrengthLevels[_clamp(score, 0, 4)];

  double pow2(double bits) =>
      bits >= 120 ? double.infinity : math.pow(2, bits).toDouble();
  final onlineSec = pow2(entropy) / 1000;
  final offlineSec = pow2(entropy) / 1e12;

  final checks = <PwCheck>[
    PwCheck(
      ok: len >= 12,
      kind: PwCheckKind.length,
      value: len,
      label: '长度 $len (推荐 ≥12)',
    ),
    PwCheck(
      ok: hasLower && hasUpper,
      kind: PwCheckKind.mixedCase,
      label: hasLower && hasUpper ? '大小写混合' : '建议混合大小写',
    ),
    PwCheck(
      ok: hasDigit,
      kind: PwCheckKind.digit,
      label: hasDigit ? '包含数字' : '建议包含数字',
    ),
    PwCheck(
      ok: hasSymbol || hasCjk,
      kind: PwCheckKind.symbol,
      label: hasSymbol
          ? '包含符号'
          : hasCjk
          ? '包含中文/符号'
          : '建议包含符号或中文',
    ),
    PwCheck(
      ok: !crackedList,
      kind: PwCheckKind.notInWeakList,
      label: crackedList ? '命中常见弱口令库' : '未命中常见弱口令库',
    ),
    PwCheck(
      ok: maxRun < 3,
      kind: PwCheckKind.noRepeatRun,
      value: maxRun,
      label: maxRun >= 3 ? '存在连续 $maxRun 个相同字符' : '无连续重复字符',
    ),
    PwCheck(
      ok: !foundSequence,
      kind: PwCheckKind.noSequence,
      label: foundSequence ? '存在键盘/字母/数字连续序列' : '无连续序列',
    ),
  ];

  return StrengthResult(
    score: level.score,
    level: level,
    entropy: entropy,
    crackedList: crackedList,
    maxRun: maxRun,
    foundSequence: foundSequence,
    checks: checks,
    onlineSec: onlineSec,
    offlineSec: offlineSec,
  );
}

/// 时长单位文案，便于界面按当前语言格式化。
class DurationLabels {
  const DurationLabels({
    required this.year,
    required this.month,
    required this.day,
    required this.hour,
    required this.minute,
    required this.second,
    required this.lessThanSecond,
    required this.overBillionYears,
  });

  const DurationLabels.zh()
    : year = '年',
      month = '个月',
      day = '天',
      hour = '小时',
      minute = '分钟',
      second = '秒',
      lessThanSecond = '不足 1 秒',
      overBillionYears = '超过 10 亿年';

  const DurationLabels.zhHant()
    : year = '年',
      month = '個月',
      day = '天',
      hour = '小時',
      minute = '分鐘',
      second = '秒',
      lessThanSecond = '不足 1 秒',
      overBillionYears = '超過 10 億年';

  final String year;
  final String month;
  final String day;
  final String hour;
  final String minute;
  final String second;
  final String lessThanSecond;
  final String overBillionYears;
}

String _groupThousands(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// 秒数 → 人类可读时长。
String humanSeconds(
  double sec, {
  DurationLabels labels = const DurationLabels.zh(),
}) {
  if (sec.isNaN || sec.isInfinite || sec >= 3.156e16) {
    return labels.overBillionYears;
  }
  final units = <(double, String)>[
    (3.156e7, labels.year),
    (2592000, labels.month),
    (86400, labels.day),
    (3600, labels.hour),
    (60, labels.minute),
    (1, labels.second),
  ];
  for (final (span, name) in units) {
    if (sec >= span) {
      final v = sec / span;
      if (v >= 100) return '${_groupThousands(v.round())} $name';
      return '${v.toStringAsFixed(1)} $name';
    }
  }
  return labels.lessThanSecond;
}
