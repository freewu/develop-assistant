// 正则表达式测试纯逻辑层（Dart RegExp 实现，支持 i / g / m / s 标志）。

class RegexPreset {
  const RegexPreset({
    required this.id,
    required this.nameKey,
    required this.pattern,
    this.flags = '',
  });

  final int id;
  final String nameKey;
  final String pattern;
  final String flags;
}

const kRegexFlags = <String>['i', 'g', 'm', 's'];

const kDefaultRegexPresets = <RegexPreset>[
  RegexPreset(
    id: 1,
    nameKey: 'email',
    pattern: r'^[\w.%+-]+@[\w.-]+\.[A-Za-z]{2,}$',
  ),
  RegexPreset(
    id: 2,
    nameKey: 'url',
    pattern: r'^(https?://)?([\w-]+\.)+[\w-]+(/[\w\-./?%&=]*)?$',
  ),
  RegexPreset(
    id: 3,
    nameKey: 'ipv4',
    pattern: r'^((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$',
  ),
  RegexPreset(id: 4, nameKey: 'phone', pattern: r'^1[3-9]\d{9}$'),
  RegexPreset(id: 5, nameKey: 'idcard', pattern: r'^\d{17}[\dXx]$'),
  RegexPreset(id: 6, nameKey: 'date', pattern: r'^\d{4}-\d{2}-\d{2}$'),
  RegexPreset(id: 7, nameKey: 'time', pattern: r'^([01]\d|2[0-3]):[0-5]\d$'),
  RegexPreset(id: 8, nameKey: 'chinese', pattern: r'^[\u4e00-\u9fa5]+$'),
  RegexPreset(id: 9, nameKey: 'latin', pattern: r'^[A-Za-z]+$'),
  RegexPreset(id: 10, nameKey: 'digits', pattern: r'^\d+$'),
  RegexPreset(id: 11, nameKey: 'amount', pattern: r'^\d+(\.\d{1,2})?$'),
  RegexPreset(id: 12, nameKey: 'blank', pattern: r'^\s*$'),
  RegexPreset(id: 13, nameKey: 'cnchar', pattern: r'[\u4e00-\u9fa5]'),
  RegexPreset(id: 14, nameKey: 'doublebyte', pattern: r'[^\x00-\xff]'),
  RegexPreset(
    id: 15,
    nameKey: 'website',
    pattern: r'^((https|http|ftp|rtsp|mms)?://)[^\s]+',
  ),
  RegexPreset(id: 16, nameKey: 'postcode', pattern: r'^\d{6}$'),
  RegexPreset(id: 17, nameKey: 'qq', pattern: r'^[1-9][0-9]{4,10}$'),
];

class RegexCompile {
  const RegexCompile({this.regExp, this.error, this.empty = false});
  final RegExp? regExp;
  final String? error;
  final bool empty;
  bool get valid => regExp != null;
}

String normalizeRegexFlags(Iterable<String> flags) {
  final set = flags.where(kRegexFlags.contains).toSet();
  return kRegexFlags.where(set.contains).join();
}

RegexCompile compileRegex(String pattern, Iterable<String> flags) {
  if (pattern.isEmpty) return const RegexCompile(empty: true);
  final set = flags.where(kRegexFlags.contains).toSet();
  try {
    return RegexCompile(
      regExp: RegExp(
        pattern,
        caseSensitive: !set.contains('i'),
        multiLine: set.contains('m'),
        dotAll: set.contains('s'),
      ),
    );
  } on FormatException catch (e) {
    return RegexCompile(error: e.message);
  }
}

/// 单行匹配判定：true 匹配 / false 不匹配 / null 正则无效或为空。
bool? lineMatches(RegExp? re, String line) {
  if (re == null) return null;
  return re.hasMatch(line);
}

List<String> splitRegexLines(String content) {
  final raw = content.replaceAll('\r\n', '\n');
  if (raw.isEmpty) return const [];
  return raw.split('\n');
}

/// 全文匹配次数统计（自动按全局匹配计数，安全上限 100000）。
int matchAllCount(RegExp? re, String text) {
  if (re == null || text.isEmpty) return 0;
  var count = 0;
  for (final _ in re.allMatches(text)) {
    count++;
    if (count > 100000) break;
  }
  return count;
}

const kRegexSampleText = '''
zhangsan@example.com
lisi@test.org.cn
not-an-email
https://www.baidu.com
ftp://files.server.com/pub?x=1
192.168.1.1
999.1.1.1
13800138000
12345
abc123
小明
Hello World
2024-01-15
14:30''';
