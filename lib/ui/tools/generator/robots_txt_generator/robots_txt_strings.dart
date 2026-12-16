import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import 'robots_txt_gen.dart';

abstract class RobotsTxtStrings {
  const RobotsTxtStrings();

  static RobotsTxtStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  String get banner;
  String get userAgent;
  String get userAgentHint;
  String userAgentLabel(String value);
  String get rules;
  String get addDisallow;
  String get addAllow;
  String get clearRules;
  String get noRules;
  String get allow;
  String get disallow;
  String get pathHint;
  String get crawlDelay;
  String get crawlDelayHint;
  String get seconds;
  String get sitemap;
  String get sitemapHint;
  String get presets;
  String presetName(RobotsPresetId id);
  String get preview;
  String get copy;
  String get copied;

  String error(RobotsGenException error);
}

RobotsTxtStrings get rts => RobotsTxtStrings.of(appLanguage);

class _ZhHans extends RobotsTxtStrings {
  const _ZhHans();
  @override
  String get banner => '填写爬虫、抓取规则与 Sitemap，实时生成 robots.txt；不同爬虫需要分别生成多组后合并。';
  @override
  String get userAgent => '爬虫 User-agent';
  @override
  String get userAgentHint => '为不同爬虫分组时，请按此页生成多次再合并';
  @override
  String userAgentLabel(String value) => switch (value) {
    '*' => '* (所有爬虫)',
    'Googlebot' => 'Googlebot (谷歌)',
    'Baiduspider' => 'Baiduspider (百度)',
    'Bingbot' => 'Bingbot (必应)',
    'Sogou web spider' => 'Sogou (搜狗)',
    '360Spider' => '360Spider (360)',
    'Bytespider' => 'Bytespider (字节跳动)',
    'YandexBot' => 'YandexBot (Yandex)',
    'PetalBot' => 'PetalBot (华为)',
    _ => value,
  };
  @override
  String get rules => '抓取规则';
  @override
  String get addDisallow => '禁止 (Disallow)';
  @override
  String get addAllow => '允许 (Allow)';
  @override
  String get clearRules => '清空规则';
  @override
  String get noRules => '当前无规则 = 允许爬虫抓取全部页面（等效放行）';
  @override
  String get allow => '允许';
  @override
  String get disallow => '禁止';
  @override
  String get pathHint => '路径，如 /admin/';
  @override
  String get crawlDelay => 'Crawl-delay';
  @override
  String get crawlDelayHint => '抓取间隔秒数（留空不输出；部分爬虫不支持）';
  @override
  String get seconds => '秒';
  @override
  String get sitemap => 'Sitemap';
  @override
  String get sitemapHint => '每行一个 Sitemap 地址，如 https://example.com/sitemap.xml';
  @override
  String get presets => '快捷模板';
  @override
  String presetName(RobotsPresetId id) => switch (id) {
    RobotsPresetId.blockAdmin => '示例：禁止后台目录',
    RobotsPresetId.allowAll => '允许全部抓取',
    RobotsPresetId.blockAll => '禁止全站抓取',
  };
  @override
  String get preview => '预览';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制到剪贴板';
  @override
  String error(RobotsGenException error) {
    final detail = error.detail;
    return switch (error.kind) {
      RobotsErrorKind.uaEmpty => 'User-agent 不能为空',
      RobotsErrorKind.uaNewline => 'User-agent 不能包含换行符',
      RobotsErrorKind.pathEmpty => '$detail 路径不能为空',
      RobotsErrorKind.pathNewline => '规则路径不能包含换行符',
      RobotsErrorKind.pathPrefix => '规则路径必须以 "/" 开头，如 /admin/ 或 /public/',
      RobotsErrorKind.sitemapScheme => 'Sitemap 地址需以 http(s):// 开头：$detail',
    };
  }
}

class _ZhHant extends RobotsTxtStrings {
  const _ZhHant();
  @override
  String get banner => '填寫爬蟲、抓取規則與 Sitemap，即時產生 robots.txt；不同爬蟲需要分別產生多組後合併。';
  @override
  String get userAgent => '爬蟲 User-agent';
  @override
  String get userAgentHint => '為不同爬蟲分組時，請依此頁產生多次再合併';
  @override
  String userAgentLabel(String value) => switch (value) {
    '*' => '* (所有爬蟲)',
    'Googlebot' => 'Googlebot (谷歌)',
    'Baiduspider' => 'Baiduspider (百度)',
    'Bingbot' => 'Bingbot (必應)',
    'Sogou web spider' => 'Sogou (搜狗)',
    '360Spider' => '360Spider (360)',
    'Bytespider' => 'Bytespider (位元組跳動)',
    'YandexBot' => 'YandexBot (Yandex)',
    'PetalBot' => 'PetalBot (華為)',
    _ => value,
  };
  @override
  String get rules => '抓取規則';
  @override
  String get addDisallow => '禁止 (Disallow)';
  @override
  String get addAllow => '允許 (Allow)';
  @override
  String get clearRules => '清空規則';
  @override
  String get noRules => '目前無規則 = 允許爬蟲抓取全部頁面（等同放行）';
  @override
  String get allow => '允許';
  @override
  String get disallow => '禁止';
  @override
  String get pathHint => '路徑，如 /admin/';
  @override
  String get crawlDelay => 'Crawl-delay';
  @override
  String get crawlDelayHint => '抓取間隔秒數（留空不輸出；部分爬蟲不支援）';
  @override
  String get seconds => '秒';
  @override
  String get sitemap => 'Sitemap';
  @override
  String get sitemapHint => '每行一個 Sitemap 位址，如 https://example.com/sitemap.xml';
  @override
  String get presets => '快捷範本';
  @override
  String presetName(RobotsPresetId id) => switch (id) {
    RobotsPresetId.blockAdmin => '範例：禁止後台目錄',
    RobotsPresetId.allowAll => '允許全部抓取',
    RobotsPresetId.blockAll => '禁止全站抓取',
  };
  @override
  String get preview => '預覽';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製到剪貼簿';
  @override
  String error(RobotsGenException error) {
    final detail = error.detail;
    return switch (error.kind) {
      RobotsErrorKind.uaEmpty => 'User-agent 不能為空',
      RobotsErrorKind.uaNewline => 'User-agent 不能包含換行符',
      RobotsErrorKind.pathEmpty => '$detail 路徑不能為空',
      RobotsErrorKind.pathNewline => '規則路徑不能包含換行符',
      RobotsErrorKind.pathPrefix => '規則路徑必須以 "/" 開頭，如 /admin/ 或 /public/',
      RobotsErrorKind.sitemapScheme => 'Sitemap 位址需以 http(s):// 開頭：$detail',
    };
  }
}

class _En extends RobotsTxtStrings {
  const _En();
  @override
  String get banner =>
      'Set the crawler, rules and sitemaps to build robots.txt live. For different crawlers, generate one block per group and merge them.';
  @override
  String get userAgent => 'User-agent';
  @override
  String get userAgentHint =>
      'Generate once per crawler group and merge the results';
  @override
  String userAgentLabel(String value) => switch (value) {
    '*' => '* (all crawlers)',
    'Googlebot' => 'Googlebot (Google)',
    'Baiduspider' => 'Baiduspider (Baidu)',
    'Bingbot' => 'Bingbot (Bing)',
    'Sogou web spider' => 'Sogou',
    '360Spider' => '360Spider (360)',
    'Bytespider' => 'Bytespider (ByteDance)',
    'YandexBot' => 'YandexBot (Yandex)',
    'PetalBot' => 'PetalBot (Huawei)',
    _ => value,
  };
  @override
  String get rules => 'Crawl rules';
  @override
  String get addDisallow => 'Disallow';
  @override
  String get addAllow => 'Allow';
  @override
  String get clearRules => 'Clear rules';
  @override
  String get noRules =>
      'No rules means crawlers may fetch every page (allow all)';
  @override
  String get allow => 'Allow';
  @override
  String get disallow => 'Disallow';
  @override
  String get pathHint => 'Path, e.g. /admin/';
  @override
  String get crawlDelay => 'Crawl-delay';
  @override
  String get crawlDelayHint =>
      'Seconds between fetches (omitted if blank; not supported by every crawler)';
  @override
  String get seconds => 'seconds';
  @override
  String get sitemap => 'Sitemap';
  @override
  String get sitemapHint =>
      'One Sitemap URL per line, e.g. https://example.com/sitemap.xml';
  @override
  String get presets => 'Templates';
  @override
  String presetName(RobotsPresetId id) => switch (id) {
    RobotsPresetId.blockAdmin => 'Block admin paths',
    RobotsPresetId.allowAll => 'Allow all crawlers',
    RobotsPresetId.blockAll => 'Block the whole site',
  };
  @override
  String get preview => 'Preview';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied to clipboard';
  @override
  String error(RobotsGenException error) {
    final detail = error.detail;
    return switch (error.kind) {
      RobotsErrorKind.uaEmpty => 'User-agent is required',
      RobotsErrorKind.uaNewline => 'User-agent cannot contain line breaks',
      RobotsErrorKind.pathEmpty => '$detail path is required',
      RobotsErrorKind.pathNewline => 'Rule path cannot contain line breaks',
      RobotsErrorKind.pathPrefix =>
        'Rule path must start with "/", e.g. /admin/ or /public/',
      RobotsErrorKind.sitemapScheme =>
        'Sitemap URL must start with http(s)://: $detail',
    };
  }
}

class _Ja extends RobotsTxtStrings {
  const _Ja();
  @override
  String get banner =>
      'クローラー・ルール・サイトマップを入力して robots.txt をリアルタイム生成します。異なるクローラーはグループごとに生成して結合してください。';
  @override
  String get userAgent => 'クローラー User-agent';
  @override
  String get userAgentHint => 'クローラーごとに分ける場合はグループ単位で生成して結合します';
  @override
  String userAgentLabel(String value) => switch (value) {
    '*' => '* (すべてのクローラー)',
    'Googlebot' => 'Googlebot (Google)',
    'Baiduspider' => 'Baiduspider (Baidu)',
    'Bingbot' => 'Bingbot (Bing)',
    'Sogou web spider' => 'Sogou',
    '360Spider' => '360Spider (360)',
    'Bytespider' => 'Bytespider (ByteDance)',
    'YandexBot' => 'YandexBot (Yandex)',
    'PetalBot' => 'PetalBot (Huawei)',
    _ => value,
  };
  @override
  String get rules => 'クロールルール';
  @override
  String get addDisallow => '禁止 (Disallow)';
  @override
  String get addAllow => '許可 (Allow)';
  @override
  String get clearRules => 'ルールをクリア';
  @override
  String get noRules => 'ルールなし = すべてのページのクロールを許可';
  @override
  String get allow => '許可';
  @override
  String get disallow => '禁止';
  @override
  String get pathHint => 'パス（例: /admin/）';
  @override
  String get crawlDelay => 'Crawl-delay';
  @override
  String get crawlDelayHint => 'クロール間隔（秒、空欄なら出力なし。未対応クローラーあり）';
  @override
  String get seconds => '秒';
  @override
  String get sitemap => 'Sitemap';
  @override
  String get sitemapHint =>
      '1 行に 1 つの Sitemap URL（例: https://example.com/sitemap.xml）';
  @override
  String get presets => 'クイックテンプレート';
  @override
  String presetName(RobotsPresetId id) => switch (id) {
    RobotsPresetId.blockAdmin => '例: 管理画面を禁止',
    RobotsPresetId.allowAll => 'すべてのクロールを許可',
    RobotsPresetId.blockAll => 'サイト全体を禁止',
  };
  @override
  String get preview => 'プレビュー';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'クリップボードにコピーしました';
  @override
  String error(RobotsGenException error) {
    final detail = error.detail;
    return switch (error.kind) {
      RobotsErrorKind.uaEmpty => 'User-agent は必須です',
      RobotsErrorKind.uaNewline => 'User-agent に改行は使用できません',
      RobotsErrorKind.pathEmpty => '$detail パスは必須です',
      RobotsErrorKind.pathNewline => 'ルールパスに改行は使用できません',
      RobotsErrorKind.pathPrefix =>
        'ルールパスは "/" で始めてください（例: /admin/ や /public/）',
      RobotsErrorKind.sitemapScheme =>
        'Sitemap URL は http(s):// で始めてください: $detail',
    };
  }
}

class _Es extends RobotsTxtStrings {
  const _Es();
  @override
  String get banner =>
      'Configura el rastreador, las reglas y los sitemaps para generar robots.txt al instante. Para distintos rastreadores genera un bloque por grupo y únelos.';
  @override
  String get userAgent => 'User-agent';
  @override
  String get userAgentHint =>
      'Genera una vez por grupo de rastreadores y combina los resultados';
  @override
  String userAgentLabel(String value) => switch (value) {
    '*' => '* (todos los rastreadores)',
    'Googlebot' => 'Googlebot (Google)',
    'Baiduspider' => 'Baiduspider (Baidu)',
    'Bingbot' => 'Bingbot (Bing)',
    'Sogou web spider' => 'Sogou',
    '360Spider' => '360Spider (360)',
    'Bytespider' => 'Bytespider (ByteDance)',
    'YandexBot' => 'YandexBot (Yandex)',
    'PetalBot' => 'PetalBot (Huawei)',
    _ => value,
  };
  @override
  String get rules => 'Reglas de rastreo';
  @override
  String get addDisallow => 'Disallow';
  @override
  String get addAllow => 'Allow';
  @override
  String get clearRules => 'Limpiar reglas';
  @override
  String get noRules => 'Sin reglas = se permite rastrear todas las páginas';
  @override
  String get allow => 'Allow';
  @override
  String get disallow => 'Disallow';
  @override
  String get pathHint => 'Ruta, p. ej. /admin/';
  @override
  String get crawlDelay => 'Crawl-delay';
  @override
  String get crawlDelayHint =>
      'Segundos entre rastreos (vacío = no se muestra; no todos lo admiten)';
  @override
  String get seconds => 'segundos';
  @override
  String get sitemap => 'Sitemap';
  @override
  String get sitemapHint =>
      'Una URL de Sitemap por línea, p. ej. https://example.com/sitemap.xml';
  @override
  String get presets => 'Plantillas';
  @override
  String presetName(RobotsPresetId id) => switch (id) {
    RobotsPresetId.blockAdmin => 'Ejemplo: bloquear administración',
    RobotsPresetId.allowAll => 'Permitir todo',
    RobotsPresetId.blockAll => 'Bloquear todo el sitio',
  };
  @override
  String get preview => 'Vista previa';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado al portapapeles';
  @override
  String error(RobotsGenException error) {
    final detail = error.detail;
    return switch (error.kind) {
      RobotsErrorKind.uaEmpty => 'User-agent es obligatorio',
      RobotsErrorKind.uaNewline =>
        'User-agent no puede contener saltos de línea',
      RobotsErrorKind.pathEmpty => 'La ruta de $detail es obligatoria',
      RobotsErrorKind.pathNewline =>
        'La ruta no puede contener saltos de línea',
      RobotsErrorKind.pathPrefix =>
        'La ruta debe empezar por "/", p. ej. /admin/ o /public/',
      RobotsErrorKind.sitemapScheme =>
        'La URL del Sitemap debe empezar por http(s)://: $detail',
    };
  }
}
