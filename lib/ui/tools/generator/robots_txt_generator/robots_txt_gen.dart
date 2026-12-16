/// robots.txt 生成核心：校验 User-agent / 路径 / Sitemap 并组装最终文本。
library;

enum RobotsRuleKind { allow, disallow }

/// 一条 Allow / Disallow 规则。
class RobotsRule {
  const RobotsRule({required this.kind, required this.path});

  final RobotsRuleKind kind;
  final String path;
}

/// 常用爬虫 User-agent（value 为写入 robots.txt 的标识）。
const List<String> kRobotsUserAgents = <String>[
  '*',
  'Googlebot',
  'Baiduspider',
  'Bingbot',
  'Sogou web spider',
  '360Spider',
  'Bytespider',
  'YandexBot',
  'DuckDuckBot',
  'PetalBot',
  'facebookexternalhit',
  'Twitterbot',
];

/// 校验/生成错误。
enum RobotsErrorKind {
  uaEmpty,
  uaNewline,
  pathEmpty,
  pathNewline,
  pathPrefix,
  sitemapScheme,
}

class RobotsGenException implements Exception {
  const RobotsGenException(this.kind, {this.detail = ''});

  final RobotsErrorKind kind;
  final String detail;

  @override
  String toString() => 'RobotsGenException(${kind.name}$detail)';
}

class RobotsBuildOptions {
  const RobotsBuildOptions({
    required this.userAgent,
    required this.rules,
    this.sitemaps = const <String>[],
    this.crawlDelay,
  });

  final String userAgent;
  final List<RobotsRule> rules;
  final List<String> sitemaps;

  /// 抓取间隔秒数；null 或 <= 0 不输出 Crawl-delay。
  final double? crawlDelay;
}

String _validateUserAgent(String value) {
  final ua = value.trim();
  if (ua.isEmpty) {
    throw const RobotsGenException(RobotsErrorKind.uaEmpty);
  }
  if (ua.contains('\n') || ua.contains('\r')) {
    throw const RobotsGenException(RobotsErrorKind.uaNewline);
  }
  return ua;
}

String _validatePath(RobotsRuleKind kind, String value) {
  final p = value.trim();
  if (p.isEmpty) {
    throw RobotsGenException(
      RobotsErrorKind.pathEmpty,
      detail: kind == RobotsRuleKind.disallow ? 'Disallow' : 'Allow',
    );
  }
  if (p.contains('\n') || p.contains('\r')) {
    throw const RobotsGenException(RobotsErrorKind.pathNewline);
  }
  if (!p.startsWith('/') && p != '*') {
    throw const RobotsGenException(RobotsErrorKind.pathPrefix);
  }
  return p;
}

String _validateSitemap(String value) {
  final u = value.trim();
  if (!RegExp(r'^https?://', caseSensitive: false).hasMatch(u)) {
    throw RobotsGenException(RobotsErrorKind.sitemapScheme, detail: u);
  }
  return u;
}

/// 组装 robots.txt 内容（结尾带换行）。
///
/// 结构：User-agent + 规则行 (+ Crawl-delay) + 空行 + Sitemap 行。
String buildRobotsTxt(RobotsBuildOptions opts) {
  final ua = _validateUserAgent(opts.userAgent);
  final lines = <String>['User-agent: $ua'];
  for (final rule in opts.rules) {
    final p = _validatePath(rule.kind, rule.path);
    final key = rule.kind == RobotsRuleKind.disallow ? 'Disallow' : 'Allow';
    lines.add('$key: $p');
  }
  final delay = opts.crawlDelay;
  if (delay != null && delay > 0) {
    lines.add('Crawl-delay: ${delay.round()}');
  }
  var text = lines.join('\n');
  if (opts.sitemaps.isNotEmpty) {
    final urls = opts.sitemaps.map((u) => 'Sitemap: ${_validateSitemap(u)}');
    text += '\n\n${urls.join('\n')}';
  }
  return '$text\n';
}

/// 内置预设标识（名称与说明由界面按语言翻译）。
enum RobotsPresetId { blockAdmin, allowAll, blockAll }

class RobotsPreset {
  const RobotsPreset({
    required this.id,
    required this.userAgent,
    required this.rules,
    this.crawlDelay,
  });

  final RobotsPresetId id;
  final String userAgent;
  final List<RobotsRule> rules;
  final double? crawlDelay;
}

const List<RobotsPreset> kRobotsPresets = <RobotsPreset>[
  RobotsPreset(
    id: RobotsPresetId.blockAdmin,
    userAgent: '*',
    rules: [
      RobotsRule(kind: RobotsRuleKind.disallow, path: '/admin/'),
      RobotsRule(kind: RobotsRuleKind.disallow, path: '/wp-admin/'),
      RobotsRule(kind: RobotsRuleKind.allow, path: '/public/'),
    ],
  ),
  RobotsPreset(id: RobotsPresetId.allowAll, userAgent: '*', rules: []),
  RobotsPreset(
    id: RobotsPresetId.blockAll,
    userAgent: '*',
    rules: [RobotsRule(kind: RobotsRuleKind.disallow, path: '/')],
  ),
];
