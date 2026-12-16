/// 数据生成：依据 Mock.js 语法的模板批量生成 JSON / JSONL / CSV / SQL 数据。
///
/// 模板语法兼容 Mock.js 的常用部分：
/// - `'字段名|规则': 值`：规则支持 `min-max` / `count` / `+step` /
///   `min-max.dmin-dmax`
/// - 值中的 `@占位符`，例如 `@cname` / `@integer(1,100)` / `@date("yyyy-MM-dd")`
/// - 不支持函数值与正则值（模板以 JSON5 解析）
library;

import 'dart:convert';
import 'dart:math' as math;

import '../formatter/json5_codec.dart';

/// 输出格式。
enum MockFormat { json, jsonl, csv, sql }

/// 格式定义。
class MockFormatDef {
  const MockFormatDef({
    required this.value,
    required this.label,
    required this.ext,
  });

  final MockFormat value;
  final String label;
  final String ext;
}

const List<MockFormatDef> kFormatList = <MockFormatDef>[
  MockFormatDef(value: MockFormat.json, label: 'JSON', ext: 'json'),
  MockFormatDef(value: MockFormat.jsonl, label: 'JSONL', ext: 'jsonl'),
  MockFormatDef(value: MockFormat.csv, label: 'CSV', ext: 'csv'),
  MockFormatDef(value: MockFormat.sql, label: 'SQL', ext: 'sql'),
];

/// 生成数量范围（默认 100，不超过 1000）。
const int kCountMin = 1;
const int kCountMax = 1000;
const int kDefaultCount = 100;

/// 默认表名（SQL 输出）。
const String kDefaultTable = 'mock_data';

/// 默认输出格式。
const MockFormat kDefaultFormat = MockFormat.json;

/// 示例模板（根节点 = 一条记录）。
const String kSampleTemplate = '''{
  // 根节点表示"一条记录"; 生成数量由页面上的条数决定
  'id|+1': 1,
  'name': '@cname',
  'email': '@email',
  'age|18-60': 1,
  'score|60-100.1-2': 1,
  'city': '@city',
  'active|1': true,
  'tags|1-3': ['@word'],
  'createdAt': '@datetime',
}''';

// ---------------- 设置存取（内存态，页面可另接持久化） ----------------
const String _keyFormat = 'mock-data.format';
const String _keyTable = 'mock-data.table';
const String _keyCount = 'mock-data.count';
final Map<String, String> _mockSettings = <String, String>{};

String? _rawGet(String k) => _mockSettings[k];
void _rawSet(String k, String v) => _mockSettings[k] = v;

bool _isFiniteNum(num v) => !v.isNaN && !v.isInfinite;

/// 生成数量钳制到 [1, 1000]（非法值回退默认 100）。
int clampCount(num v) {
  if (!_isFiniteNum(v)) return kDefaultCount;
  return math.min(kCountMax, math.max(kCountMin, v.round()));
}

int getDefaultCount() {
  final v = _rawGet(_keyCount);
  if (v == null || v.trim().isEmpty) return kDefaultCount;
  final n = num.tryParse(v.trim());
  return n != null && _isFiniteNum(n) ? clampCount(n) : kDefaultCount;
}

void setDefaultCount(num v) => _rawSet(_keyCount, '${clampCount(v)}');

/// 输出格式白名单校验（读回设置 / 兼容旧值）。
bool isMockFormat(Object? v) {
  if (v is! String) return false;
  for (final f in kFormatList) {
    if (f.value.name == v) return true;
  }
  return false;
}

MockFormat getDefaultFormat() {
  final v = _rawGet(_keyFormat);
  if (v == null) return kDefaultFormat;
  for (final f in kFormatList) {
    if (f.value.name == v) return f.value;
  }
  return kDefaultFormat;
}

void setDefaultFormat(Object? v) {
  final valid = isMockFormat(v);
  _rawSet(_keyFormat, valid ? v as String : kDefaultFormat.name);
}

/// 表名规整：只保留字母/数字/下划线/`$`，数字开头补下划线，
/// 空值回退默认表名。
String normalizeTable(String? v) {
  var s = (v ?? '').trim().replaceAll(RegExp(r'[^0-9A-Za-z_$]'), '_');
  if (s.isNotEmpty && RegExp(r'^[0-9]').hasMatch(s)) {
    s = '_$s';
  }
  if (s.length > 64) s = s.substring(0, 64);
  return s.isEmpty ? kDefaultTable : s;
}

String getDefaultTable() => normalizeTable(_rawGet(_keyTable) ?? kDefaultTable);

void setDefaultTable(String v) => _rawSet(_keyTable, normalizeTable(v));

// ---------------- 随机工具 ----------------
final math.Random _rng = math.Random();

int _rand(num min, num max) {
  final a = math.min(min, max).ceil();
  final b = math.max(min, max).floor();
  return a + (_rng.nextDouble() * (b - a + 1)).floor();
}

T _pickOne<T>(List<T> arr) => arr[_rand(0, arr.length - 1)];

List<T> _shuffle<T>(List<T> arr) {
  final out = List<T>.of(arr);
  for (var i = out.length - 1; i > 0; i--) {
    final j = _rand(0, i);
    final t = out[i];
    out[i] = out[j];
    out[j] = t;
  }
  return out;
}

String _pad(int n, [int len = 2]) => n.toString().padLeft(len, '0');

num _normalizeNum(num v) {
  if (v is double && v.isFinite && v == v.roundToDouble()) return v.toInt();
  return v;
}

String _jsString(Object? v) {
  if (v == null) return 'null';
  if (v is num) return _normalizeNum(v).toString();
  if (v is bool) return v ? 'true' : 'false';
  if (v is List) return v.map(_jsString).join(',');
  if (v is Map) return '{...}';
  return v.toString();
}

// ---------------- 数据池 ----------------
const List<String> _firstEn = <String>[
  'James',
  'John',
  'Robert',
  'Michael',
  'William',
  'David',
  'Richard',
  'Joseph',
  'Thomas',
  'Charles',
  'Mary',
  'Patricia',
  'Jennifer',
  'Linda',
  'Elizabeth',
  'Barbara',
  'Susan',
  'Jessica',
  'Sarah',
  'Karen',
];
const List<String> _lastEn = <String>[
  'Smith',
  'Johnson',
  'Williams',
  'Brown',
  'Jones',
  'Garcia',
  'Miller',
  'Davis',
  'Rodriguez',
  'Martinez',
  'Hernandez',
  'Lopez',
  'Gonzalez',
  'Wilson',
  'Anderson',
  'Thomas',
  'Taylor',
  'Moore',
  'Jackson',
  'Martin',
];
const List<String> _wordEn = <String>[
  'alpha',
  'bravo',
  'charlie',
  'delta',
  'echo',
  'foxtrot',
  'golf',
  'hotel',
  'india',
  'juliet',
  'kilo',
  'lima',
  'mike',
  'november',
  'oscar',
  'papa',
  'quebec',
  'romeo',
  'sierra',
  'tango',
  'uniform',
  'victor',
  'whiskey',
  'xray',
  'yankee',
  'zulu',
  'apple',
  'banana',
  'cherry',
  'dragon',
  'eagle',
  'falcon',
  'grape',
  'harbor',
  'island',
  'jungle',
  'knight',
  'lemon',
  'magnet',
  'nectar',
  'ocean',
  'puzzle',
  'quartz',
  'rocket',
  'silver',
  'tiger',
  'umbrella',
  'violet',
  'walnut',
  'yellow',
];
const List<String> _surnameCn = <String>[
  '王',
  '李',
  '张',
  '刘',
  '陈',
  '杨',
  '黄',
  '赵',
  '周',
  '吴',
  '徐',
  '孙',
  '马',
  '朱',
  '胡',
  '郭',
  '何',
  '林',
  '高',
  '罗',
  '郑',
  '梁',
  '谢',
  '宋',
  '唐',
  '许',
  '邓',
  '冯',
  '韩',
  '曹',
  '曾',
  '彭',
  '蔡',
  '潘',
  '田',
  '董',
];
const List<String> _givenCn = <String>[
  '伟',
  '芳',
  '娜',
  '秀英',
  '敏',
  '静',
  '丽',
  '强',
  '磊',
  '军',
  '洋',
  '勇',
  '艳',
  '杰',
  '娟',
  '涛',
  '明',
  '超',
  '秀兰',
  '霞',
  '平',
  '刚',
  '桂英',
  '燕',
  '辉',
  '鹏',
  '浩',
  '宇',
  '晨',
  '忻',
  '雨',
  '泽',
  '鑫',
  '琳',
  '文',
  '志',
];
const String _cjkChars =
    '的一是在不了有和人这中大为上个国我以要他时来用们生到作地于出就分对成会可主发年动同工也能下过子说产种面而方后多定行学法所民得经十三之进着等部度家电力里如水化高自二理起小物现实加量都两体制机当使点从业本去把性好应开它合还因由其些然前外天政四日那社义事平形相全表间样与关各重新线内数正心反你明看原又么利比或但质气第向道命此变条只没结解问意建月公无系军很情者最立代想已通并提直题党程展五果料象员革位入常文总次品式活设及管特件长求老头基资边流路级少图山统接知较将组见计别她手角期根论运农指几九区强放决西被干做必战先回则任取据处队南给色光门即保治北造百规热领七海口东导器压志世金增争济阶油思术极交受联什认六共权收证改清己美再采转更单风切打白教速花带安场身车例真务具万每目至达走积示议声报斗完类八离华名确才科张信马节话米整空元况今集温传土许步群广石记需段研界拉林律叫且究观越织装影算低持音众书布复容儿须际商非验连断深难近矿千周委素技备半办青省列习响约支般史感劳便团往酸历市克何除消构府称太准精值号率族维划选标写存候毛亲快效斯院查江型眼王按格养易置派层片始却专状育厂京识适属圆包火住调满县局照参红细引听该铁价严首底液官德随病苏失尔死讲配女黄推显谈罪神艺呢席含企望密批营项防举球英氧势告李台落木帮轮破亚师围注远字材排供河态封另施减树溶怎止案言士均武固叶鱼波视仅费紧爱左章早朝害续轻服试食充兵源判护司足某练差致板田降黑犯负击范继兴似余坚曲输修故城夫够送笑船占右财吃富春职觉汉画功巴跟虽杂飞检吸助升阳互初创抗考投坏策古径换未跑留钢曾端责站简述钱副尽帝射草冲承独令限阿宣环双请超微让控州良轴找否纪益依优顶础载倒房突坐粉敌略客袁冷胜绝析块剂测丝协重诉求机怎类';

class _Province {
  const _Province(this.name, this.cities);
  final String name;
  final List<String> cities;
}

const List<_Province> _provinces = <_Province>[
  _Province('北京市', <String>['北京市']),
  _Province('天津市', <String>['天津市']),
  _Province('上海市', <String>['上海市']),
  _Province('重庆市', <String>['重庆市']),
  _Province('河北省', <String>['石家庄市', '唐山市', '保定市', '邯郸市']),
  _Province('山西省', <String>['太原市', '大同市', '临汾市']),
  _Province('辽宁省', <String>['沈阳市', '大连市', '鞍山市']),
  _Province('吉林省', <String>['长春市', '吉林市', '延边州']),
  _Province('黑龙江省', <String>['哈尔滨市', '齐齐哈尔市', '大庆市']),
  _Province('江苏省', <String>['南京市', '苏州市', '无锡市', '徐州市']),
  _Province('浙江省', <String>['杭州市', '宁波市', '温州市', '金华市']),
  _Province('安徽省', <String>['合肥市', '芜湖市', '蚌埠市']),
  _Province('福建省', <String>['福州市', '厦门市', '泉州市']),
  _Province('江西省', <String>['南昌市', '赣州市', '九江市']),
  _Province('山东省', <String>['济南市', '青岛市', '烟台市', '潍坊市']),
  _Province('河南省', <String>['郑州市', '洛阳市', '南阳市']),
  _Province('湖北省', <String>['武汉市', '宜昌市', '襄阳市']),
  _Province('湖南省', <String>['长沙市', '株洲市', '衡阳市']),
  _Province('广东省', <String>['广州市', '深圳市', '珠海市', '东莞市', '佛山市']),
  _Province('海南省', <String>['海口市', '三亚市']),
  _Province('四川省', <String>['成都市', '绵阳市', '宜宾市']),
  _Province('贵州省', <String>['贵阳市', '遵义市', '安顺市']),
  _Province('云南省', <String>['昆明市', '大理州', '曲靖市']),
  _Province('陕西省', <String>['西安市', '宝鸡市', '咸阳市']),
  _Province('甘肃省', <String>['兰州市', '天水市', '酒泉市']),
  _Province('青海省', <String>['西宁市', '海东市']),
  _Province('内蒙古自治区', <String>['呼和浩特市', '包头市', '鄂尔多斯市']),
  _Province('广西壮族自治区', <String>['南宁市', '桂林市', '柳州市']),
  _Province('西藏自治区', <String>['拉萨市', '日喀则市']),
  _Province('宁夏回族自治区', <String>['银川市', '石嘴山市']),
  _Province('新疆维吾尔自治区', <String>['乌鲁木齐市', '喀什地区', '伊犁州']),
  _Province('台湾省', <String>['台北市', '高雄市', '台中市']),
  _Province('香港特别行政区', <String>['香港岛', '九龙', '新界']),
  _Province('澳门特别行政区', <String>['澳门半岛', '氹仔', '路环']),
];
const List<String> _counties = <String>[
  '东城区',
  '西城区',
  '朝阳区',
  '海淀区',
  '开发区',
  '高新区',
  '新城区',
  '城关区',
  '长安区',
  '锦绣区',
];
const List<String> _regionsCn = <String>[
  '华北',
  '华东',
  '华南',
  '华中',
  '西南',
  '西北',
  '东北',
];
const List<String> _tlds = <String>[
  'com',
  'cn',
  'net',
  'org',
  'io',
  'dev',
  'info',
  'biz',
  'me',
];
const String _poolLower = 'abcdefghijklmnopqrstuvwxyz';
const String _poolUpper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const String _poolNumber = '0123456789';
const String _poolSymbol = '!@#\$%^&*()[]{}<>?/~';

// ---------------- 日期格式化 ----------------
String _formatDate(DateTime d, String fmt) {
  final map = <String, String>{
    'yyyy': '${d.year}',
    'yy': _pad(d.year % 100),
    'MM': _pad(d.month),
    'M': '${d.month}',
    'dd': _pad(d.day),
    'd': '${d.day}',
    'HH': _pad(d.hour),
    'H': '${d.hour}',
    'mm': _pad(d.minute),
    'm': '${d.minute}',
    'ss': _pad(d.second),
    's': '${d.second}',
    'SSS': _pad(d.millisecond, 3),
  };
  return fmt.replaceAllMapped(
    RegExp(r'yyyy|SSS|yy|MM|dd|HH|mm|ss|M|d|H|m|s'),
    (m) => map[m.group(0)!] ?? m.group(0)!,
  );
}

DateTime _randomPastDate() => DateTime.now().subtract(
  Duration(milliseconds: _rand(0, 365 * 24 * 3600 * 1000)),
);

// ---------------- 键规则 ('name|rule') ----------------
/// 解析后的字段键规则。
class KeyRule {
  const KeyRule({
    required this.name,
    this.min,
    this.max,
    this.dmin,
    this.dmax,
    this.plus,
  });

  /// 真实字段名（去掉 `|规则`）。
  final String name;

  /// 数量 / 数值范围下限。
  final int? min;
  final int? max;

  /// 小数位下限 / 上限。
  final int? dmin;
  final int? dmax;

  /// 自增步长（`|+1`）。
  final int? plus;

  @override
  String toString() =>
      'KeyRule(name: $name, min: $min, max: $max, dmin: $dmin, dmax: $dmax, plus: $plus)';
}

/// 解析 `字段名|规则`；规则支持 count / min-max / min-max.dmin-dmax / +step。
KeyRule parseKey(String key) {
  final i = key.indexOf('|');
  if (i < 0) return KeyRule(name: key);
  final name = key.substring(0, i);
  final rule = key.substring(i + 1).trim();
  if (rule.isEmpty) return KeyRule(name: name);
  final plus = RegExp(r'^\+(\d+)$').firstMatch(rule);
  if (plus != null) {
    return KeyRule(name: name, plus: int.parse(plus.group(1)!));
  }
  final m = RegExp(r'^(\d+)(?:-(\d+))?(?:\.(\d+)(?:-(\d+))?)?$')
      .firstMatch(rule);
  if (m == null) return KeyRule(name: name);
  final min = int.parse(m.group(1)!);
  final max = m.group(2) == null ? min : math.max(min, int.parse(m.group(2)!));
  int? dmin;
  int? dmax;
  if (m.group(3) != null) {
    dmin = int.parse(m.group(3)!);
    dmax = m.group(4) == null ? dmin : math.max(dmin, int.parse(m.group(4)!));
  }
  return KeyRule(name: name, min: min, max: max, dmin: dmin, dmax: dmax);
}

// ---------------- 生成上下文 ----------------
/// 生成上下文（自增计数器按路径区分）。
class GenCtx {
  final Map<String, num> inc = <String, num>{};
}

GenCtx newGenCtx() => GenCtx();

num _nextInc(GenCtx ctx, String key, num start, num step) {
  final cur = ctx.inc[key];
  if (cur == null) {
    ctx.inc[key] = start;
    return start;
  }
  final next = cur + step;
  ctx.inc[key] = next;
  return next;
}

String _cellText(Object? v) {
  if (v == null) return '';
  if (v is Map || v is List) return jsonEncode(v);
  return _jsString(v);
}

// ---------------- 占位符 (@xxx) ----------------
int _numArg(List<Object?> args, int i, int dflt) {
  final v = i < args.length ? args[i] : null;
  return v is num && _isFiniteNum(v) ? v.toInt() : dflt;
}

String _strArg(List<Object?> args, int i, String dflt) {
  final v = i < args.length ? args[i] : null;
  return v is String ? v : dflt;
}

/// 按顶级逗号切分参数（忽略引号/括号内的逗号）。
List<String> splitArgs(String s) {
  final out = <String>[];
  var depth = 0;
  var quote = '';
  var cur = '';
  for (var idx = 0; idx < s.length; idx++) {
    final ch = s[idx];
    if (quote.isNotEmpty) {
      cur += ch;
      if (ch == quote) quote = '';
      continue;
    }
    if (ch == '"' || ch == "'") {
      quote = ch;
      cur += ch;
      continue;
    }
    if (ch == '(' || ch == '[' || ch == '{') depth += 1;
    if (ch == ')' || ch == ']' || ch == '}') depth -= 1;
    if (ch == ',' && depth == 0) {
      out.add(cur.trim());
      cur = '';
      continue;
    }
    cur += ch;
  }
  if (cur.trim().isNotEmpty || out.isNotEmpty) out.add(cur.trim());
  return out;
}

Object? _parseArg(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return '';
  try {
    return j5Parse(s);
  } on Object {
    return s;
  }
}

String _poolByName(String name) {
  switch (name) {
    case 'lower':
      return _poolLower;
    case 'upper':
      return _poolUpper;
    case 'number':
      return _poolNumber;
    case 'symbol':
      return _poolSymbol;
    case 'alpha':
      return _poolLower + _poolUpper;
    default:
      return name.isEmpty ? _poolLower + _poolUpper + _poolNumber : name;
  }
}

String _randStr(String pool, int len) {
  final out = StringBuffer();
  for (var i = 0; i < len; i++) {
    out.write(pool.isEmpty ? '' : pool[_rand(0, pool.length - 1)]);
  }
  return out.toString();
}

String _wordOf([int min = 3, int max = 8]) {
  final cand = _wordEn
      .where((w) => w.length >= min && w.length <= max)
      .toList();
  return _pickOne(cand.isNotEmpty ? cand : _wordEn);
}

String _cwordOf(String pool, [int min = 1, int max = 4]) =>
    _randStr(pool.isEmpty ? _cjkChars : pool, _rand(min, max));

String _hexOf(int len) => _randStr('0123456789abcdef', len);

String _idCard() {
  final prefix = _pickOne(<String>[
    '110101',
    '310101',
    '440103',
    '440301',
    '330106',
    '510107',
    '420106',
    '320105',
  ]);
  final d = _randomPastDate();
  final birth = '${d.year}${_pad(d.month)}${_pad(d.day)}';
  final seq = _pad(_rand(1, 999), 3);
  final body = '$prefix$birth$seq';
  const weights = <int>[7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
  var sum = 0;
  for (var i = 0; i < 17; i++) {
    sum += int.parse(body[i]) * weights[i];
  }
  final check = '10X98765432'[sum % 11];
  return '$body$check';
}

double _toFixed(num value, int digits) {
  final d = digits.clamp(0, 20);
  return double.parse(value.toStringAsFixed(d));
}

class _Undefined {
  const _Undefined();
}

const _Undefined _undefined = _Undefined();

typedef _Resolver = Object? Function(List<Object?> args, GenCtx ctx);

final Map<String, _Resolver> _placeholders = <String, _Resolver>{
  'boolean': (a, ctx) => _rng.nextDouble() < 0.5,
  'natural': (a, ctx) => _rand(0, _numArg(a, 0, 10000)),
  'integer': (a, ctx) => _rand(_numArg(a, 0, -10000), _numArg(a, 1, 10000)),
  'float': (a, ctx) {
    final min = _numArg(a, 0, -10000);
    final max = _numArg(a, 1, 10000);
    final dmin = _numArg(a, 2, 0);
    final dmax = math.max(dmin, _numArg(a, 3, dmin));
    final dec = _rand(dmin, dmax);
    return _normalizeNum(_toFixed(min + _rng.nextDouble() * (max - min), dec));
  },
  'character': (a, ctx) {
    final pool = _poolByName(_strArg(a, 0, 'lower'));
    return pool[_rand(0, pool.length - 1)];
  },
  'string': (a, ctx) {
    final first = a.isNotEmpty ? a[0] : null;
    if (first is num) return _randStr(_poolByName('alpha'), first.toInt());
    final pool = _poolByName(_strArg(a, 0, 'alpha'));
    return _randStr(pool, _numArg(a, 1, _rand(3, 10)));
  },
  'range': (a, ctx) {
    final start = _numArg(a, 0, 0);
    final stop = _numArg(a, 1, 10);
    final rawStep = _numArg(a, 2, 1);
    final step = rawStep == 0 ? 1 : rawStep;
    final out = <num>[];
    var v = start;
    while (step > 0 ? v < stop : v > stop) {
      out.add(_normalizeNum(v));
      v += step;
    }
    return out;
  },
  'date': (a, ctx) =>
      _formatDate(_randomPastDate(), _strArg(a, 0, 'yyyy-MM-dd')),
  'time': (a, ctx) => _formatDate(_randomPastDate(), _strArg(a, 0, 'HH:mm:ss')),
  'datetime': (a, ctx) =>
      _formatDate(_randomPastDate(), _strArg(a, 0, 'yyyy-MM-dd HH:mm:ss')),
  'now': (a, ctx) {
    var d = DateTime.now();
    final unit = _strArg(a, 0, '');
    if (unit == 'year') {
      d = DateTime(
        d.year + 1,
        d.month,
        d.day,
        d.hour,
        d.minute,
        d.second,
        d.millisecond,
      );
    } else if (unit == 'month') {
      d = DateTime(
        d.year,
        d.month + 1,
        d.day,
        d.hour,
        d.minute,
        d.second,
        d.millisecond,
      );
    } else if (unit == 'week') {
      d = d.add(const Duration(days: 7));
    } else if (unit == 'day') {
      d = d.add(const Duration(days: 1));
    } else if (unit == 'hour') {
      d = d.add(const Duration(hours: 1));
    } else if (unit == 'minute') {
      d = d.add(const Duration(minutes: 1));
    } else if (unit == 'second') {
      d = d.add(const Duration(seconds: 1));
    }
    return _formatDate(d, _strArg(a, 1, 'yyyy-MM-dd HH:mm:ss'));
  },
  'word': (a, ctx) => _wordOf(_numArg(a, 0, 3), _numArg(a, 1, 8)),
  'sentence': (a, ctx) {
    final n = _rand(_numArg(a, 0, 3), _numArg(a, 1, 8));
    final words = <String>[for (var i = 0; i < n; i++) _wordOf()];
    final s = words.join(' ');
    return s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}.';
  },
  'title': (a, ctx) {
    final n = _rand(_numArg(a, 0, 3), _numArg(a, 1, 8));
    final words = <String>[
      for (var i = 0; i < n; i++)
        _wordOf().let(
          (w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}',
        ),
    ];
    return words.join(' ');
  },
  'paragraph': (a, ctx) {
    final n = _rand(_numArg(a, 0, 3), _numArg(a, 1, 7));
    final out = <String>[];
    for (var i = 0; i < n; i++) {
      final m = _rand(3, 8);
      final words = <String>[for (var j = 0; j < m; j++) _wordOf()];
      final s = words.join(' ');
      out.add(s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}.');
    }
    return out.join(' ');
  },
  'cword': (a, ctx) =>
      _cwordOf(_strArg(a, 0, ''), _numArg(a, 1, 1), _numArg(a, 2, 4)),
  'csentence': (a, ctx) =>
      '${_cwordOf('', _numArg(a, 0, 5), _numArg(a, 1, 20))}。',
  'ctitle': (a, ctx) => _cwordOf('', _numArg(a, 0, 3), _numArg(a, 1, 10)),
  'cparagraph': (a, ctx) {
    final n = _rand(_numArg(a, 0, 3), _numArg(a, 1, 7));
    final out = <String>[];
    for (var i = 0; i < n; i++) {
      out.add('${_cwordOf('', 8, 20)}。');
    }
    return out.join('');
  },
  'capitalize': (a, ctx) {
    final s = _strArg(a, 0, _wordOf());
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  },
  'upper': (a, ctx) => _strArg(a, 0, _wordOf()).toUpperCase(),
  'lower': (a, ctx) => _strArg(a, 0, _wordOf()).toLowerCase(),
  'first': (a, ctx) => _pickOne(_firstEn),
  'last': (a, ctx) => _pickOne(_lastEn),
  'name': (a, ctx) => '${_pickOne(_firstEn)} ${_pickOne(_lastEn)}',
  'cfirst': (a, ctx) => _pickOne(_surnameCn),
  'clast': (a, ctx) => _pickOne(_givenCn),
  'cname': (a, ctx) => _pickOne(_surnameCn) + _pickOne(_givenCn),
  'protocol': (a, ctx) => _pickOne(<String>['http', 'https']),
  'tld': (a, ctx) => _pickOne(_tlds),
  'domain': (a, ctx) => '${_wordOf(3, 8)}.${_pickOne(_tlds)}',
  'url': (a, ctx) =>
      '${_pickOne(<String>['http', 'https'])}://${_wordOf(3, 8)}.${_pickOne(_tlds)}/${_wordOf(3, 10)}',
  'email': (a, ctx) =>
      '${_wordOf(3, 8)}${_rand(1, 99)}@${_wordOf(3, 8)}.${_pickOne(_tlds)}',
  'ip': (a, ctx) =>
      '${_rand(1, 254)}.${_rand(0, 255)}.${_rand(0, 255)}.${_rand(1, 254)}',
  'color': (a, ctx) => '#${_hexOf(6)}',
  'hex': (a, ctx) => _hexOf(6),
  'rgb': (a, ctx) =>
      'rgb(${_rand(0, 255)}, ${_rand(0, 255)}, ${_rand(0, 255)})',
  'rgba': (a, ctx) =>
      'rgba(${_rand(0, 255)}, ${_rand(0, 255)}, ${_rand(0, 255)}, ${_rng.nextDouble().toStringAsFixed(2)})',
  'hsl': (a, ctx) =>
      'hsl(${_rand(0, 360)}, ${_rand(0, 100)}%, ${_rand(0, 100)}%)',
  'region': (a, ctx) => _pickOne(_regionsCn),
  'province': (a, ctx) => _pickOne(_provinces).name,
  'city': (a, ctx) => _pickOne(_pickOne(_provinces).cities),
  'county': (a, ctx) => _pickOne(_counties),
  'zip': (a, ctx) => _randStr('0123456789', 6),
  'id': (a, ctx) => _idCard(),
  'guid': (a, ctx) {
    String h(int n) => _randStr('0123456789abcdef', n);
    return '${h(8)}-${h(4)}-4${h(3)}-${_pickOne(<String>['8', '9', 'a', 'b'])}${h(3)}-${h(12)}';
  },
  'increment': (a, ctx) => _nextInc(ctx, 'ph:increment', 1, _numArg(a, 0, 1)),
  'pick': (a, ctx) {
    final first = a.isNotEmpty ? a[0] : null;
    return first is List && first.isNotEmpty ? _pickOne(first) : '';
  },
  'shuffle': (a, ctx) {
    final first = a.isNotEmpty ? a[0] : null;
    return first is List ? _shuffle(first) : <Object?>[];
  },
};

Object? _resolveOne(String name, List<Object?> args, GenCtx ctx) {
  final fn = _placeholders[name];
  return fn == null ? _undefined : fn(args, ctx);
}

final RegExp _fullPlaceholder = RegExp(r'^@([A-Za-z_]\w*)(?:\(([\s\S]*)\))?$');
final RegExp _mixPlaceholder = RegExp(r'^@([A-Za-z_]\w*)(?:\(([^()]*)\))?');

/// 解析字符串中的 `@占位符`。
///
/// - 整串就是一个占位符时返回原生值（数字/布尔/数组），否则按字符串拼接
/// - `\@` 转义为字面量 `@`；未知占位符原样保留
Object? resolvePlaceholders(String text, GenCtx ctx) {
  final t = text.trim();
  final full = _fullPlaceholder.firstMatch(t);
  if (full != null) {
    final args = full.group(2) == null
        ? const <Object?>[]
        : splitArgs(full.group(2)!).map(_parseArg).toList();
    final v = _resolveOne(full.group(1)!, args, ctx);
    return identical(v, _undefined) ? text : v;
  }
  final out = StringBuffer();
  var i = 0;
  while (i < text.length) {
    final ch = text[i];
    if (ch == '\\' && i + 1 < text.length && text[i + 1] == '@') {
      out.write('@');
      i += 2;
      continue;
    }
    if (ch != '@') {
      out.write(ch);
      i += 1;
      continue;
    }
    final m = _mixPlaceholder.firstMatch(text.substring(i));
    if (m == null) {
      out.write(ch);
      i += 1;
      continue;
    }
    final args = m.group(2) == null
        ? const <Object?>[]
        : splitArgs(m.group(2)!).map(_parseArg).toList();
    final v = _resolveOne(m.group(1)!, args, ctx);
    out.write(identical(v, _undefined) ? m.group(0)! : _jsString(v));
    i += m.group(0)!.length;
  }
  return out.toString();
}

// ---------------- 模板生成 ----------------
int _randRange(KeyRule kr) => _rand(kr.min ?? 1, kr.max ?? kr.min ?? 1);

/// 生成一个值（按 Mock.js 规则）。
Object? genValue(Object? tpl, String key, String path, GenCtx ctx) {
  final kr = parseKey(key);
  final p = path.isEmpty ? kr.name : '$path.${kr.name}';

  if (tpl is String) {
    if (kr.min != null) {
      final n = _randRange(kr);
      final out = StringBuffer();
      for (var i = 0; i < n; i++) {
        out.write(_jsString(resolvePlaceholders(tpl, ctx)));
      }
      return out.toString();
    }
    return resolvePlaceholders(tpl, ctx);
  }

  if (tpl is num) {
    if (kr.plus != null) return _nextInc(ctx, p, tpl, kr.plus!);
    if (kr.min != null) {
      if (kr.dmin != null) {
        final dec = _rand(kr.dmin!, kr.dmax ?? kr.dmin!);
        return _normalizeNum(_toFixed(_randRange(kr) + _rng.nextDouble(), dec));
      }
      return _randRange(kr);
    }
    return tpl;
  }

  if (tpl is bool) {
    if (kr.min != null) {
      final prob = kr.max == null || kr.max == kr.min
          ? 1 / (kr.min! + 1)
          : kr.min! / (kr.min! + kr.max!);
      return _rng.nextDouble() < prob;
    }
    return tpl;
  }

  if (tpl is List) {
    if (tpl.isEmpty) return <Object?>[];
    if (kr.plus != null) {
      final idx = ctx.inc['seq:$p']?.toInt() ?? 0;
      ctx.inc['seq:$p'] = idx + 1;
      final i = idx % tpl.length;
      return genValue(tpl[i], '', '$p[$i]', ctx);
    }
    if (kr.min != null) {
      if (kr.min == 1 && kr.max == 1 && tpl.length > 1) {
        return genValue(_pickOne(tpl), '', '$p[pick]', ctx);
      }
      final n = _randRange(kr);
      final out = <Object?>[];
      for (var i = 0; i < n; i++) {
        out.add(genValue(_pickOne(tpl), '', '$p[$i]', ctx));
      }
      return out;
    }
    return <Object?>[
      for (var i = 0; i < tpl.length; i++) genValue(tpl[i], '', '$p[$i]', ctx),
    ];
  }

  if (tpl is Map) {
    final map = <String, Object?>{
      for (final entry in tpl.entries) entry.key.toString(): entry.value,
    };
    final keys = map.keys.toList(growable: false);
    final use = kr.min == null
        ? keys
        : _shuffle(keys).take(math.min(_randRange(kr), keys.length)).toList();
    final out = <String, Object?>{};
    for (final k in use) {
      out[parseKey(k).name] = genValue(map[k], k, p, ctx);
    }
    return out;
  }

  return tpl;
}

/// 模板解析结果。
class TemplateResult {
  const TemplateResult.ok(this.tpl) : ok = true, code = null, detail = null;

  const TemplateResult.error(this.code, [this.detail]) : ok = false, tpl = null;

  final bool ok;
  final Map<String, Object?>? tpl;
  final String? code;
  final String? detail;
}

/// 解析模板（JSON5）：根节点必须是对象（表示一条记录）。
///
/// 便捷写法：根节点只有一个带数量规则的数组字段时，自动改用其元素模板
/// （兼容 Mock.js 的 list 写法）。
TemplateResult parseTemplate(String text) {
  Object? parsed;
  try {
    parsed = j5Parse(text);
  } on Object catch (e) {
    return TemplateResult.error('parse', e.toString());
  }
  if (parsed is! Map) return const TemplateResult.error('root');
  final map = <String, Object?>{
    for (final entry in parsed.entries) entry.key.toString(): entry.value,
  };
  final keys = map.keys.toList(growable: false);
  if (keys.length == 1) {
    final k = keys[0];
    final v = map[k];
    if (parseKey(k).min != null && v is List && v.length == 1 && v[0] is Map) {
      final first = v[0] as Map;
      return TemplateResult.ok(<String, Object?>{
        for (final entry in first.entries) entry.key.toString(): entry.value,
      });
    }
  }
  return TemplateResult.ok(map);
}

/// 按模板生成 [count] 条记录（自增规则跨记录连续）。
List<Map<String, Object?>> generateRows(Map<String, Object?> tpl, num count) {
  final ctx = newGenCtx();
  final n = clampCount(count);
  final out = <Map<String, Object?>>[];
  for (var i = 0; i < n; i++) {
    final row = genValue(tpl, '', '#', ctx);
    if (row is Map) {
      out.add(<String, Object?>{
        for (final entry in row.entries) entry.key.toString(): entry.value,
      });
    } else {
      out.add(<String, Object?>{'value': row});
    }
  }
  return out;
}

// ---------------- 序列化 ----------------
List<String> _columnsOf(List<Map<String, Object?>> rows) {
  final cols = <String>[];
  for (final r in rows) {
    for (final k in r.keys) {
      if (!cols.contains(k)) cols.add(k);
    }
  }
  return cols;
}

String _csvCell(Object? v) {
  final s = _cellText(v);
  return RegExp(r'[",\n\r]').hasMatch(s) ? '"${s.replaceAll('"', '""')}"' : s;
}

/// CSV（嵌套对象/数组按 JSON 字符串写入单元格）。
String toCsv(List<Map<String, Object?>> rows, [bool header = true]) {
  if (rows.isEmpty) return '';
  final cols = _columnsOf(rows);
  final lines = rows
      .map((r) => cols.map((c) => _csvCell(r[c])).join(','))
      .toList();
  return <String>[
    if (header) cols.map(_csvCell).join(','),
    ...lines,
  ].join('\n');
}

/// JSONL（JSON Lines / NDJSON）：每行一条记录的紧凑 JSON。
String toJsonl(List<Map<String, Object?>> rows) =>
    rows.map((r) => jsonEncode(r)).join('\n');

String _quoteSql(String s) =>
    "'${s.replaceAll(r'\', r'\\').replaceAll("'", "''")}'";

/// SQL 值字面量。
String sqlValue(Object? v) {
  if (v == null) return 'NULL';
  if (v is num) {
    if (!_isFiniteNum(v)) return 'NULL';
    return _normalizeNum(v).toString();
  }
  if (v is bool) return v ? '1' : '0';
  if (v is Map || v is List) return _quoteSql(jsonEncode(v));
  return _quoteSql(v.toString());
}

/// 由值推断列类型（建表语句用）。
String sqlTypeOf(Object? v) {
  if (v is num) return v is int || v == v.roundToDouble() ? 'INT' : 'DOUBLE';
  if (v is bool) return 'TINYINT(1)';
  if (v == null) return 'TEXT';
  if (v is Map || v is List) return 'TEXT';
  final s = v.toString();
  if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) return 'DATE';
  if (RegExp(r'^\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}:\d{2}$').hasMatch(s)) {
    return 'DATETIME';
  }
  return s.length > 255 ? 'TEXT' : 'VARCHAR(255)';
}

/// SQL：可选 CREATE TABLE + 每行一条 INSERT。
String toSql(List<Map<String, Object?>> rows, String table, bool createTable) {
  if (rows.isEmpty) return '';
  final t = normalizeTable(table);
  final cols = _columnsOf(rows);
  final parts = <String>[];
  if (createTable) {
    final defs = cols.map((c) {
      Object? sample;
      for (final r in rows) {
        if (r[c] != null) {
          sample = r[c];
          break;
        }
      }
      return '  `$c` ${sqlTypeOf(sample)}';
    });
    parts.add('CREATE TABLE `$t` (\n${defs.join(',\n')}\n);');
  }
  for (final r in rows) {
    final keys = r.keys.toList(growable: false);
    if (keys.isEmpty) continue;
    parts.add(
      'INSERT INTO `$t` (${keys.map((k) => '`$k`').join(', ')}) VALUES '
      '(${keys.map((k) => sqlValue(r[k])).join(', ')});',
    );
  }
  return parts.join('\n');
}

// ---------------- 对外入口 ----------------
/// 生成输入。
class GenInput {
  const GenInput({
    this.format = MockFormat.json,
    this.count = kDefaultCount,
    this.tableName = kDefaultTable,
    this.createTable = false,
    this.csvHeader = true,
  });

  final MockFormat format;
  final num count;
  final String tableName;
  final bool createTable;
  final bool csvHeader;
}

/// 生成结果。
class GenResult {
  const GenResult.ok(this.text, this.rows)
    : ok = true,
      code = null,
      detail = null;

  const GenResult.error(this.code, [this.detail])
    : ok = false,
      text = null,
      rows = null;

  final bool ok;
  final String? text;
  final List<Map<String, Object?>>? rows;
  final String? code;
  final String? detail;
}

/// 模板文本 -> 目标格式文本。
GenResult generateOutput(String text, GenInput input) {
  final parsed = parseTemplate(text);
  if (!parsed.ok) return GenResult.error(parsed.code!, parsed.detail);
  final rows = generateRows(parsed.tpl!, input.count);
  final String out;
  switch (input.format) {
    case MockFormat.csv:
      out = toCsv(rows, input.csvHeader);
    case MockFormat.sql:
      out = toSql(rows, input.tableName, input.createTable);
    case MockFormat.jsonl:
      out = toJsonl(rows);
    case MockFormat.json:
      out = const JsonEncoder.withIndent('  ').convert(rows);
  }
  return GenResult.ok(out, rows);
}

extension _Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
