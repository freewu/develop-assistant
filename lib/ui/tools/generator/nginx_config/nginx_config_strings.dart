import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import 'nginx_config.dart';

class NginxConfigStrings {
  const NginxConfigStrings(this.language);

  final AppLanguage language;

  static NginxConfigStrings of(AppLanguage language) =>
      NginxConfigStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '按站点类型配置监听、缓存、HTTPS、反向代理与安全项，实时生成可直接使用的 nginx 站点配置。',
    '依站點類型設定監聽、快取、HTTPS、反向代理與安全項，即時產生可直接使用的 nginx 站點設定。',
    'Configure listener, cache, HTTPS, reverse proxy and security options for your site type and build a ready-to-use nginx site config live.',
    'サイト種別ごとにリスナー・キャッシュ・HTTPS・リバースプロキシ・セキュリティを設定し、そのまま使える nginx サイト設定をリアルタイム生成します。',
    'Configura escucha, caché, HTTPS, proxy inverso y seguridad según el tipo de sitio y genera al instante una configuración nginx lista para usar.',
  );

  String get presets => _t('场景模板', '場景範本', 'Templates', 'テンプレート', 'Plantillas');
  String get reset => _t('重置默认', '重設預設', 'Reset', 'リセット', 'Restablecer');
  String get siteTitle =>
      _t('站点与监听', '站點與監聽', 'Site & listener', 'サイトとリスナー', 'Sitio y escucha');
  String get modeTitle =>
      _t('站点类型', '站點類型', 'Site type', 'サイト種別', 'Tipo de sitio');
  String get proxyTitle =>
      _t('反向代理', '反向代理', 'Reverse proxy', 'リバースプロキシ', 'Proxy inverso');
  String get phpTitle => _t(
    'PHP / FastCGI',
    'PHP / FastCGI',
    'PHP / FastCGI',
    'PHP / FastCGI',
    'PHP / FastCGI',
  );
  String get perfTitle => _t(
    '性能与缓存',
    '效能與快取',
    'Performance & cache',
    '性能とキャッシュ',
    'Rendimiento y caché',
  );
  String get secTitle => _t(
    '安全与访问控制',
    '安全與存取控制',
    'Security & access',
    'セキュリティとアクセス制御',
    'Seguridad y acceso',
  );
  String get outputTitle =>
      _t('生成结果', '產生結果', 'Generated output', '生成結果', 'Resultado generado');
  String get siteName =>
      _t('站点标识', '站點標識', 'Site name', 'サイト識別子', 'Nombre del sitio');
  String get serverName => _t(
    '域名 (空格分隔)',
    '域名 (空格分隔)',
    'Server names (space separated)',
    'ドメイン (空白区切り)',
    'Dominios (separados por espacio)',
  );
  String get listenPort =>
      _t('监听端口', '監聽埠', 'Listen port', '待ち受けポート', 'Puerto de escucha');
  String get https =>
      _t('开启 HTTPS', '開啟 HTTPS', 'Enable HTTPS', 'HTTPS を有効化', 'Activar HTTPS');
  String get certFile =>
      _t('证书路径', '憑證路徑', 'Certificate path', '証明書パス', 'Ruta del certificado');
  String get keyFile => _t(
    '私钥路径',
    '私鑰路徑',
    'Private key path',
    '秘密鍵パス',
    'Ruta de la clave privada',
  );
  String get redirectHttps => _t(
    '80 跳转 443',
    '80 轉向 443',
    'Redirect 80 to 443',
    '80 を 443 へリダイレクト',
    'Redirigir 80 a 443',
  );
  String get http2 => _t(
    '开启 HTTP/2',
    '開啟 HTTP/2',
    'Enable HTTP/2',
    'HTTP/2 を有効化',
    'Activar HTTP/2',
  );
  String modeName(NginxMode mode) => switch (mode) {
    NginxMode.staticSite => _t(
      '静态网站',
      '靜態網站',
      'Static site',
      '静的サイト',
      'Sitio estático',
    ),
    NginxMode.spa => _t('SPA 单页应用', 'SPA 單頁應用', 'SPA', 'SPA シングルページ', 'SPA'),
    NginxMode.php => _t('PHP 网站', 'PHP 網站', 'PHP site', 'PHP サイト', 'Sitio PHP'),
    NginxMode.proxy => _t(
      '反向代理',
      '反向代理',
      'Reverse proxy',
      'リバースプロキシ',
      'Proxy inverso',
    ),
  };
  String modeHint(NginxMode mode) => switch (mode) {
    NginxMode.staticSite => _t(
      'try_files 找不到返回 404',
      'try_files 找不到回傳 404',
      'try_files falls back to 404',
      'try_files が見つからなければ 404',
      'try_files devuelve 404 si no existe',
    ),
    NginxMode.spa => _t(
      '找不到的路径回退到入口文件',
      '找不到的路徑回退到入口檔案',
      'Missing paths fall back to the entry file',
      '見つからないパスは入口ファイルへ',
      'Las rutas inexistentes vuelven al archivo de entrada',
    ),
    NginxMode.php => _t(
      '通过 fastcgi_pass 转发到 PHP-FPM',
      '透過 fastcgi_pass 轉發到 PHP-FPM',
      'Forward to PHP-FPM via fastcgi_pass',
      'fastcgi_pass で PHP-FPM へ転送',
      'Reenvía a PHP-FPM mediante fastcgi_pass',
    ),
    NginxMode.proxy => _t(
      '转发到后端服务，支持 WebSocket',
      '轉發到後端服務，支援 WebSocket',
      'Forward to a backend, with WebSocket support',
      'バックエンドへ転送し WebSocket に対応',
      'Reenvía a un backend con soporte WebSocket',
    ),
  };
  String get root =>
      _t('网站根目录', '網站根目錄', 'Document root', 'ドキュメントルート', 'Raíz del sitio');
  String get index =>
      _t('默认首页', '預設首頁', 'Index files', 'インデックスファイル', 'Archivos índice');
  String get charset =>
      _t('字符集', '字元集', 'Charset', '文字コード', 'Juego de caracteres');
  String get clientMaxBody => _t(
    '上传体积上限',
    '上傳體積上限',
    'Client max body size',
    'アップロード上限',
    'Tamaño máximo de subida',
  );
  String get redirectTo => _t(
    '整站 301 跳转 (留空关闭)',
    '整站 301 轉向 (留空關閉)',
    'Whole-site 301 redirect (blank = off)',
    'サイト全体 301 リダイレクト (空欄で無効)',
    'Redirección 301 global (vacío = desactivada)',
  );
  String get errorPage => _t(
    '404 页面路径 (留空关闭)',
    '404 頁面路徑 (留空關閉)',
    '404 page path (blank = off)',
    '404 ページパス (空欄で無効)',
    'Ruta de página 404 (vacío = desactivada)',
  );
  String get accessLog =>
      _t('记录访问日志', '記錄存取日誌', 'Access log', 'アクセスログ', 'Registro de acceso');
  String get errorLog =>
      _t('记录错误日志', '記錄錯誤日誌', 'Error log', 'エラーログ', 'Registro de errores');
  String get upstream => _t(
    '后端地址 (每行一个)',
    '後端位址 (每行一個)',
    'Backend addresses (one per line)',
    'バックエンド (1 行に 1 つ)',
    'Backends (uno por línea)',
  );
  String get keepHost => _t(
    '透传 Host 头',
    '透傳 Host 標頭',
    'Pass Host header',
    'Host ヘッダーを転送',
    'Pasar cabecera Host',
  );
  String get websocket => _t(
    'WebSocket 支持',
    'WebSocket 支援',
    'WebSocket support',
    'WebSocket サポート',
    'Soporte WebSocket',
  );
  String get realIp => _t(
    '透传真实 IP 头',
    '透傳真實 IP 標頭',
    'Forward real IP headers',
    'クライアント IP ヘッダーを転送',
    'Reenviar cabeceras de IP real',
  );
  String get proxyTimeout => _t(
    '代理超时',
    '代理逾時',
    'Proxy timeout',
    'プロキシタイムアウト',
    'Tiempo de espera del proxy',
  );
  String get upstreamKeepalive => _t(
    'upstream 长连接池',
    'upstream 長連線池',
    'Upstream keepalive pool',
    'upstream keepalive プール',
    'Pool keepalive del upstream',
  );
  String get proxyCache => _t(
    '开启代理缓存',
    '開啟代理快取',
    'Enable proxy cache',
    'プロキシキャッシュを有効化',
    'Activar caché del proxy',
  );
  String get proxyCacheTime => _t(
    '代理缓存时间',
    '代理快取時間',
    'Proxy cache time',
    'プロキシキャッシュ時間',
    'Tiempo de caché del proxy',
  );
  String get fastcgi => _t(
    'FastCGI 地址',
    'FastCGI 位址',
    'FastCGI address',
    'FastCGI アドレス',
    'Dirección FastCGI',
  );
  String get phpRoot =>
      _t('PHP 根目录', 'PHP 根目錄', 'PHP root', 'PHP ルート', 'Raíz PHP');
  String get fastcgiCache => _t(
    'PHP 页面缓存',
    'PHP 頁面快取',
    'FastCGI cache',
    'FastCGI キャッシュ',
    'Caché FastCGI',
  );
  String get fastcgiCacheTime => _t(
    'PHP 缓存时间',
    'PHP 快取時間',
    'FastCGI cache time',
    'FastCGI キャッシュ時間',
    'Tiempo de caché FastCGI',
  );
  String get gzip => _t(
    '开启 gzip 压缩',
    '開啟 gzip 壓縮',
    'Enable gzip',
    'gzip を有効化',
    'Activar gzip',
  );
  String get gzipLevel =>
      _t('压缩级别', '壓縮級別', 'Gzip level', '圧縮レベル', 'Nivel gzip');
  String get gzipTypes => _t(
    '追加常见压缩类型',
    '追加常見壓縮類型',
    'Add common gzip types',
    '一般的な MIME を追加',
    'Añadir tipos gzip comunes',
  );
  String get expires => _t(
    '静态资源缓存时间',
    '靜態資源快取時間',
    'Static expires',
    '静的ファイルの有効期限',
    'Caducidad de estáticos',
  );
  String get expiresOff => _t('不设置', '不設定', 'Off', '設定しない', 'Desactivado');
  String get cacheImmutable => _t(
    'Cache-Control immutable',
    'Cache-Control immutable',
    'Cache-Control immutable',
    'Cache-Control immutable',
    'Cache-Control immutable',
  );
  String get gzipStatic => _t(
    '优先使用 .gz 预压缩文件',
    '優先使用 .gz 預壓縮檔案',
    'Serve precompressed .gz files',
    '事前圧縮 .gz を優先',
    'Usar archivos .gz precomprimidos',
  );
  String get sendfile => _t(
    'sendfile / tcp_nopush',
    'sendfile / tcp_nopush',
    'sendfile / tcp_nopush',
    'sendfile / tcp_nopush',
    'sendfile / tcp_nopush',
  );
  String get keepaliveTimeout => _t(
    '长连接超时',
    '長連線逾時',
    'Keepalive timeout',
    'Keepalive タイムアウト',
    'Tiempo keepalive',
  );
  String get openFileCache => _t(
    '打开文件缓存',
    '開啟檔案快取',
    'Open file cache',
    'ファイルキャッシュ',
    'Caché de archivos abiertos',
  );
  String get serverTokensOff => _t(
    '隐藏版本号',
    '隱藏版本號',
    'Hide server tokens',
    'バージョン情報を隠す',
    'Ocultar versión del servidor',
  );
  String get securityHeaders => _t(
    '安全响应头',
    '安全回應標頭',
    'Security headers',
    'セキュリティヘッダー',
    'Cabeceras de seguridad',
  );
  String get denyHidden => _t(
    '禁止访问隐藏文件',
    '禁止存取隱藏檔案',
    'Deny hidden files',
    '隠しファイルを拒否',
    'Denegar archivos ocultos',
  );
  String get denyBackup => _t(
    '禁止访问备份/敏感后缀',
    '禁止存取備份/敏感副檔名',
    'Deny backup/sensitive extensions',
    'バックアップ/機密拡張子を拒否',
    'Denegar respaldos y extensiones sensibles',
  );
  String get hsts =>
      _t('开启 HSTS', '開啟 HSTS', 'Enable HSTS', 'HSTS を有効化', 'Activar HSTS');
  String get hstsMaxAge => _t(
    'HSTS max-age (秒)',
    'HSTS max-age (秒)',
    'HSTS max-age (seconds)',
    'HSTS max-age (秒)',
    'HSTS max-age (segundos)',
  );
  String get basicAuth =>
      _t('基础认证', '基礎認證', 'Basic auth', 'ベーシック認証', 'Autenticación básica');
  String get authFile => _t(
    'htpasswd 文件路径',
    'htpasswd 檔案路徑',
    'htpasswd file path',
    'htpasswd ファイルパス',
    'Ruta del archivo htpasswd',
  );
  String get ipMode => _t(
    'IP 访问控制',
    'IP 存取控制',
    'IP access control',
    'IP アクセス制御',
    'Control de acceso por IP',
  );
  String ipModeName(NginxIpMode mode) => switch (mode) {
    NginxIpMode.off => _t('不限制', '不限制', 'Off', '制限なし', 'Sin límite'),
    NginxIpMode.allow => _t(
      '白名单 (只允许列表内 IP)',
      '白名單 (只允許清單內 IP)',
      'Allowlist',
      'ホワイトリスト',
      'Lista blanca',
    ),
    NginxIpMode.deny => _t(
      '黑名单 (拒绝列表内 IP)',
      '黑名單 (拒絕清單內 IP)',
      'Denylist',
      'ブラックリスト',
      'Lista negra',
    ),
  };
  String get ipList => _t(
    'IP 列表 (每行一个)',
    'IP 清單 (每行一個)',
    'IP list (one per line)',
    'IP リスト (1 行に 1 つ)',
    'Lista de IP (una por línea)',
  );
  String get antiLeech => _t(
    '图片/视频防盗链',
    '圖片/影片防盜鏈',
    'Media hotlink protection',
    '画像/動画の直リンク防止',
    'Protección de hotlink de medios',
  );
  String get antiLeechDomains => _t(
    '允许的来源域名',
    '允許的來源域名',
    'Allowed referrer domains',
    '許可する参照元ドメイン',
    'Dominios de referencia permitidos',
  );
  String get cors =>
      _t('开启 CORS', '開啟 CORS', 'Enable CORS', 'CORS を有効化', 'Activar CORS');
  String get corsOrigin => _t(
    '允许的来源 (如 https://a.com 或 *)',
    '允許的來源 (如 https://a.com 或 *)',
    'Allowed origin (e.g. https://a.com or *)',
    '許可するオリジン (例: https://a.com または *)',
    'Origen permitido (p. ej. https://a.com o *)',
  );
  String get limitMethods => _t(
    '只放行 GET/POST/HEAD',
    '只放行 GET/POST/HEAD',
    'Allow only GET/POST/HEAD',
    'GET/POST/HEAD のみ許可',
    'Permitir solo GET/POST/HEAD',
  );
  String get denyUa => _t(
    '拦截采集/爬虫 UA',
    '攔截採集/爬蟲 UA',
    'Block scraper/crawler UAs',
    '収集/クローラー UA を拒否',
    'Bloquear UA de scrapers',
  );
  String get limitReq => _t(
    '请求限流',
    '請求限流',
    'Request rate limit',
    'リクエスト制限',
    'Límite de peticiones',
  );
  String get limitRate => _t(
    '限流速率 (如 10r/s)',
    '限流速率 (如 10r/s)',
    'Rate (e.g. 10r/s)',
    'レート (例: 10r/s)',
    'Tasa (p. ej. 10r/s)',
  );
  String get limitBurst => _t('突发请求数', '突發請求數', 'Burst', 'バースト', 'Ráfaga');
  String get limitNoDelay =>
      _t('nodelay', 'nodelay', 'nodelay', 'nodelay', 'nodelay');
  String get limitConn =>
      _t('连接数限制', '連線數限制', 'Connection limit', '接続数制限', 'Límite de conexiones');
  String get limitConnNum => _t(
    '单 IP 连接数',
    '單 IP 連線數',
    'Connections per IP',
    'IP あたり接続数',
    'Conexiones por IP',
  );
  String get confLabel => _t(
    '站点配置 (.conf)',
    '站點設定 (.conf)',
    'Site config (.conf)',
    'サイト設定 (.conf)',
    'Configuración del sitio (.conf)',
  );
  String get deployLabel => _t(
    '部署命令',
    '部署命令',
    'Deploy commands',
    'デプロイコマンド',
    'Comandos de despliegue',
  );
  String get copy => _t('复制', '複製', 'Copy', 'コピー', 'Copiar');
  String get copied => _t(
    '已复制到剪贴板',
    '已複製到剪貼簿',
    'Copied to clipboard',
    'クリップボードにコピーしました',
    'Copiado al portapapeles',
  );
  String get optional => _t('可选', '可選', 'Optional', '任意', 'Opcional');

  String presetName(NginxPresetId id) => switch (id) {
    NginxPresetId.staticOptimized => _t(
      '静态网站 (通用优化)',
      '靜態網站 (通用最佳化)',
      'Static site (optimized)',
      '静的サイト (最適化)',
      'Sitio estático (optimizado)',
    ),
    NginxPresetId.spaRoute => _t(
      'SPA 单页应用 (前端路由)',
      'SPA 單頁應用 (前端路由)',
      'SPA (frontend routing)',
      'SPA (フロントルーティング)',
      'SPA (enrutado frontend)',
    ),
    NginxPresetId.phpWordPress => _t(
      'PHP 建站 (WordPress)',
      'PHP 建站 (WordPress)',
      'PHP site (WordPress)',
      'PHP サイト (WordPress)',
      'Sitio PHP (WordPress)',
    ),
    NginxPresetId.proxyWebsocket => _t(
      '反向代理 (含 WebSocket)',
      '反向代理 (含 WebSocket)',
      'Reverse proxy (WebSocket)',
      'リバースプロキシ (WebSocket)',
      'Proxy inverso (WebSocket)',
    ),
    NginxPresetId.httpsOptimized => _t(
      'HTTPS 全站优化',
      'HTTPS 全站最佳化',
      'HTTPS optimized',
      'HTTPS 最適化',
      'HTTPS optimizado',
    ),
    NginxPresetId.antiLeechImage => _t(
      '图片站防盗链',
      '圖片站防盜鏈',
      'Image hotlink protection',
      '画像サイト直リンク防止',
      'Protección de imágenes',
    ),
    NginxPresetId.apiCors => _t(
      '接口转发 + CORS',
      '介面轉發 + CORS',
      'API proxy + CORS',
      'API 転送 + CORS',
      'Proxy API + CORS',
    ),
  };

  String presetDesc(NginxPresetId id) => switch (id) {
    NginxPresetId.staticOptimized => _t(
      '静态目录 + gzip + 静态资源长缓存 + 安全响应头',
      '靜態目錄 + gzip + 靜態資源長快取 + 安全回應標頭',
      'Static root + gzip + long cache + security headers',
      '静的ルート + gzip + 長期キャッシュ + セキュリティヘッダー',
      'Raíz estática + gzip + caché larga + cabeceras de seguridad',
    ),
    NginxPresetId.spaRoute => _t(
      'try_files 回退到 index.html',
      'try_files 回退到 index.html',
      'try_files fallback to index.html',
      'try_files で index.html にフォールバック',
      'try_files recurre a index.html',
    ),
    NginxPresetId.phpWordPress => _t(
      'PHP-FPM + fastcgi 缓存 + 上传体积放大',
      'PHP-FPM + fastcgi 快取 + 上傳體積放大',
      'PHP-FPM + fastcgi cache + larger uploads',
      'PHP-FPM + fastcgi キャッシュ + アップロード拡大',
      'PHP-FPM + caché fastcgi + subidas mayores',
    ),
    NginxPresetId.proxyWebsocket => _t(
      'upstream + keepalive + 真实 IP 头 + WebSocket 升级',
      'upstream + keepalive + 真實 IP 標頭 + WebSocket 升級',
      'Upstream + keepalive + real IP headers + WebSocket upgrade',
      'upstream + keepalive + 実 IP ヘッダー + WebSocket アップグレード',
      'Upstream + keepalive + cabeceras IP real + WebSocket',
    ),
    NginxPresetId.httpsOptimized => _t(
      '80 跳转 443 + TLS1.2/1.3 + HSTS + HTTP/2',
      '80 轉向 443 + TLS1.2/1.3 + HSTS + HTTP/2',
      '80→443 redirect + TLS1.2/1.3 + HSTS + HTTP/2',
      '80→443 リダイレクト + TLS1.2/1.3 + HSTS + HTTP/2',
      'Redirección 80→443 + TLS1.2/1.3 + HSTS + HTTP/2',
    ),
    NginxPresetId.antiLeechImage => _t(
      'valid_referers 校验 + 长缓存',
      'valid_referers 校驗 + 長快取',
      'valid_referers check + long cache',
      'valid_referers 検証 + 長期キャッシュ',
      'Verificación valid_referers + caché larga',
    ),
    NginxPresetId.apiCors => _t(
      '反向代理 API，允许跨域与 OPTIONS 预检',
      '反向代理 API，允許跨域與 OPTIONS 預檢',
      'Proxy API with CORS and OPTIONS preflight',
      'API プロキシ + CORS + OPTIONS プリフライト',
      'Proxy API con CORS y preflight OPTIONS',
    ),
  };
}

extension NginxConfigStringsMessages on NginxConfigStrings {
  static const Map<String, String> _zhErrors = <String, String>{
    'site-name': '请填写站点标识',
    'server-name': '请填写域名',
    'server-name-format': '域名格式不正确 (支持 example.com / *.example.com / _)',
    'listen-port': '监听端口必须是 1-65535',
    'https-cert': '开启 HTTPS 需要填写证书路径',
    'https-cert-path': '证书路径必须是绝对路径',
    'https-key': '开启 HTTPS 需要填写私钥路径',
    'https-key-path': '私钥路径必须是绝对路径',
    'redirect-to': '整站跳转地址格式不正确 (如 https://new.example.com)',
    'root': '请填写网站根目录',
    'root-path': '网站根目录必须是绝对路径',
    'upstream': '请填写后端地址 (每行一个)',
    'upstream-format': '后端地址格式不正确 (如 http://127.0.0.1:8080)',
    'proxy-timeout': '代理超时格式不正确 (如 60s)',
    'proxy-cache-time': '代理缓存时间必须带单位 (如 10m / 1h)',
    'fastcgi': '请填写 FastCGI 地址',
    'fastcgi-format': 'FastCGI 地址格式不正确 (unix:/path 或 127.0.0.1:9000)',
    'php-root': '请填写 PHP 根目录',
    'php-root-path': 'PHP 根目录必须是绝对路径',
    'fastcgi-cache-time': 'PHP 缓存时间必须带单位 (如 15m)',
    'gzip-level': 'gzip 压缩级别必须是 1-9',
    'expires-format': '静态缓存时间必须带单位 (如 30d)',
    'charset-format': '字符集格式不正确 (如 utf-8)',
    'index-format': '默认首页只能包含文件名, 空格分隔',
    'keepalive-timeout': '长连接超时格式不正确 (如 65)',
    'client-max-body': '上传体积上限格式不正确 (如 20m / 2g)',
    'hsts-needs-https': 'HSTS 需要先开启 HTTPS',
    'hsts-max-age': 'HSTS max-age 必须是数字 (单位秒)',
    'anti-leech-domains': '防盗链需要填写允许的来源域名',
    'cors-origin': '跨域需要填写允许的来源 (如 https://a.com 或 *)',
    'auth-file': '请填写 htpasswd 文件路径',
    'auth-file-path': 'htpasswd 文件路径必须是绝对路径',
    'ip-list': '请填写 IP 列表 (每行一个)',
    'ip-list-format': 'IP 列表存在格式不正确的条目',
    'limit-rate': '限流速率格式不正确 (如 10r/s 或 30r/m)',
    'limit-burst': '突发请求数必须是数字',
    'limit-conn': '单 IP 连接数必须是数字',
    'error-page-path': '404 页面路径必须是绝对路径 (如 /404.html)',
  };

  static const Map<String, String> _enErrors = <String, String>{
    'site-name': 'Site name is required',
    'server-name': 'Server name is required',
    'server-name-format':
        'Invalid server name (use example.com / *.example.com / _)',
    'listen-port': 'Listen port must be 1-65535',
    'https-cert': 'Certificate path is required for HTTPS',
    'https-cert-path': 'Certificate path must be absolute',
    'https-key': 'Private key path is required for HTTPS',
    'https-key-path': 'Private key path must be absolute',
    'redirect-to':
        'Invalid whole-site redirect URL (e.g. https://new.example.com)',
    'root': 'Document root is required',
    'root-path': 'Document root must be absolute',
    'upstream': 'Backend addresses are required (one per line)',
    'upstream-format': 'Invalid backend address (e.g. http://127.0.0.1:8080)',
    'proxy-timeout': 'Invalid proxy timeout (e.g. 60s)',
    'proxy-cache-time': 'Proxy cache time needs a unit (e.g. 10m / 1h)',
    'fastcgi': 'FastCGI address is required',
    'fastcgi-format': 'Invalid FastCGI address (unix:/path or 127.0.0.1:9000)',
    'php-root': 'PHP root is required',
    'php-root-path': 'PHP root must be absolute',
    'fastcgi-cache-time': 'FastCGI cache time needs a unit (e.g. 15m)',
    'gzip-level': 'Gzip level must be 1-9',
    'expires-format': 'Static expires needs a unit (e.g. 30d)',
    'charset-format': 'Invalid charset (e.g. utf-8)',
    'index-format': 'Index files may only contain names separated by spaces',
    'keepalive-timeout': 'Invalid keepalive timeout (e.g. 65)',
    'client-max-body': 'Invalid max body size (e.g. 20m / 2g)',
    'hsts-needs-https': 'HSTS requires HTTPS to be enabled',
    'hsts-max-age': 'HSTS max-age must be a number in seconds',
    'anti-leech-domains':
        'Allowed referrer domains are required for hotlink protection',
    'cors-origin':
        'Allowed origin is required for CORS (e.g. https://a.com or *)',
    'auth-file': 'htpasswd file path is required',
    'auth-file-path': 'htpasswd file path must be absolute',
    'ip-list': 'IP list is required (one per line)',
    'ip-list-format': 'IP list contains invalid entries',
    'limit-rate': 'Invalid rate (e.g. 10r/s or 30r/m)',
    'limit-burst': 'Burst must be a number',
    'limit-conn': 'Connections per IP must be a number',
    'error-page-path': '404 page path must be absolute (e.g. /404.html)',
  };

  static const Map<String, String> _jaErrors = <String, String>{
    'site-name': 'サイト識別子を入力してください',
    'server-name': 'ドメインを入力してください',
    'server-name-format': 'ドメイン形式が正しくありません (example.com / *.example.com / _)',
    'listen-port': '待ち受けポートは 1〜65535 で入力してください',
    'https-cert': 'HTTPS には証明書パスが必要です',
    'https-cert-path': '証明書パスは絶対パスにしてください',
    'https-key': 'HTTPS には秘密鍵パスが必要です',
    'https-key-path': '秘密鍵パスは絶対パスにしてください',
    'redirect-to': 'リダイレクト先 URL が正しくありません (例: https://new.example.com)',
    'root': 'ドキュメントルートを入力してください',
    'root-path': 'ドキュメントルートは絶対パスにしてください',
    'upstream': 'バックエンドアドレスを入力してください (1 行に 1 つ)',
    'upstream-format': 'バックエンド形式が正しくありません (例: http://127.0.0.1:8080)',
    'proxy-timeout': 'プロキシタイムアウト形式が正しくありません (例: 60s)',
    'proxy-cache-time': 'プロキシキャッシュ時間には単位が必要です (例: 10m / 1h)',
    'fastcgi': 'FastCGI アドレスを入力してください',
    'fastcgi-format': 'FastCGI 形式が正しくありません (unix:/path または 127.0.0.1:9000)',
    'php-root': 'PHP ルートを入力してください',
    'php-root-path': 'PHP ルートは絶対パスにしてください',
    'fastcgi-cache-time': 'FastCGI キャッシュ時間には単位が必要です (例: 15m)',
    'gzip-level': 'gzip レベルは 1〜9 で指定してください',
    'expires-format': '静的キャッシュ時間には単位が必要です (例: 30d)',
    'charset-format': '文字コード形式が正しくありません (例: utf-8)',
    'index-format': 'インデックスファイルは空白区切りのファイル名のみ指定できます',
    'keepalive-timeout': 'Keepalive タイムアウト形式が正しくありません (例: 65)',
    'client-max-body': 'アップロード上限形式が正しくありません (例: 20m / 2g)',
    'hsts-needs-https': 'HSTS には先に HTTPS の有効化が必要です',
    'hsts-max-age': 'HSTS max-age は秒単位の数値にしてください',
    'anti-leech-domains': '直リンク防止には許可する参照元ドメインが必要です',
    'cors-origin': 'CORS には許可するオリジンが必要です (例: https://a.com または *)',
    'auth-file': 'htpasswd ファイルパスを入力してください',
    'auth-file-path': 'htpasswd ファイルパスは絶対パスにしてください',
    'ip-list': 'IP リストを入力してください (1 行に 1 つ)',
    'ip-list-format': 'IP リストに不正な項目があります',
    'limit-rate': 'レート形式が正しくありません (例: 10r/s または 30r/m)',
    'limit-burst': 'バースト数は数値にしてください',
    'limit-conn': 'IP あたり接続数は数値にしてください',
    'error-page-path': '404 ページパスは絶対パスにしてください (例: /404.html)',
  };

  static const Map<String, String> _esErrors = <String, String>{
    'site-name': 'El nombre del sitio es obligatorio',
    'server-name': 'El dominio es obligatorio',
    'server-name-format':
        'Dominio no válido (usa example.com / *.example.com / _)',
    'listen-port': 'El puerto debe estar entre 1 y 65535',
    'https-cert': 'La ruta del certificado es obligatoria para HTTPS',
    'https-cert-path': 'La ruta del certificado debe ser absoluta',
    'https-key': 'La ruta de la clave privada es obligatoria para HTTPS',
    'https-key-path': 'La ruta de la clave privada debe ser absoluta',
    'redirect-to':
        'URL de redirección no válida (p. ej. https://new.example.com)',
    'root': 'La raíz del sitio es obligatoria',
    'root-path': 'La raíz del sitio debe ser absoluta',
    'upstream': 'Indica los backends (uno por línea)',
    'upstream-format': 'Backend no válido (p. ej. http://127.0.0.1:8080)',
    'proxy-timeout': 'Tiempo de espera no válido (p. ej. 60s)',
    'proxy-cache-time': 'El tiempo de caché necesita unidad (p. ej. 10m / 1h)',
    'fastcgi': 'La dirección FastCGI es obligatoria',
    'fastcgi-format':
        'Dirección FastCGI no válida (unix:/path o 127.0.0.1:9000)',
    'php-root': 'La raíz PHP es obligatoria',
    'php-root-path': 'La raíz PHP debe ser absoluta',
    'fastcgi-cache-time':
        'El tiempo de caché FastCGI necesita unidad (p. ej. 15m)',
    'gzip-level': 'El nivel gzip debe ser de 1 a 9',
    'expires-format': 'La caducidad estática necesita unidad (p. ej. 30d)',
    'charset-format': 'Juego de caracteres no válido (p. ej. utf-8)',
    'index-format':
        'Los archivos índice solo pueden ser nombres separados por espacios',
    'keepalive-timeout': 'Tiempo keepalive no válido (p. ej. 65)',
    'client-max-body': 'Tamaño máximo no válido (p. ej. 20m / 2g)',
    'hsts-needs-https': 'HSTS requiere activar HTTPS',
    'hsts-max-age': 'HSTS max-age debe ser un número en segundos',
    'anti-leech-domains': 'Indica los dominios de referencia permitidos',
    'cors-origin': 'Indica el origen permitido (p. ej. https://a.com o *)',
    'auth-file': 'La ruta del archivo htpasswd es obligatoria',
    'auth-file-path': 'La ruta de htpasswd debe ser absoluta',
    'ip-list': 'Indica la lista de IP (una por línea)',
    'ip-list-format': 'La lista de IP contiene entradas no válidas',
    'limit-rate': 'Tasa no válida (p. ej. 10r/s o 30r/m)',
    'limit-burst': 'La ráfaga debe ser un número',
    'limit-conn': 'Las conexiones por IP deben ser un número',
    'error-page-path':
        'La ruta de la página 404 debe ser absoluta (p. ej. /404.html)',
  };

  static const Map<String, String> _zhWarnings = <String, String>{
    'need-include': '需确认主配置 nginx.conf 的 http 块中已 include 本文件所在目录',
    'need-reload': '修改后需执行 nginx -t 校验, 再 nginx -s reload 平滑生效',
    'site-name-sanitized': '站点标识含特殊字符, 已按清洗后的名称生成文件名与缓存 zone',
    'http-context': '文件开头的 upstream / limit_req_zone / 缓存路径属于 http 上下文, 必须由 http 块 include 才生效',
    'cache-dir': '缓存目录需要 nginx 运行用户可写, 建议挂载到数据盘并定期清理',
    'reset-headers': 'location 内的 add_header 会覆盖 server 级安全响应头 (nginx 行为), 如需同时生效请在 location 内重复添加',
    'hsts-once': 'HSTS 只需在一个站点开启, 重复下发会让回退 HTTP 变得困难',
    'spa-fallback': 'SPA 回退会把不存在的路径都交给入口文件, 接口路径请确保由后端或代理处理',
    'proxy-real-ip': '后端需信任 X-Forwarded-* 头, 否则日志与限流会拿到代理 IP',
    'php-socket': 'FastCGI 地址需与 PHP-FPM 监听配置一致 (socket 路径或 127.0.0.1:9000)',
    'ip-allow-order': 'allow / deny 按顺序匹配, 白名单最后需要 deny all (已自动添加)',
    'anti-leech-none': 'valid_referers 的 none 允许直接访问 (空 Referer), 如需严格防盗链可去掉',
    'anti-leech-no-expires': '防盗链已开启但未设置缓存时间, 图片不会带缓存响应头',
    'gzip-static-need-files': 'gzip_static 需要目录内已有同名 .gz 文件, 否则需要提前压缩',
    'http-not-redirect': '已开启 HTTPS 但未开启 HTTP 跳转, 80 端口将不再提供服务',
  };

  static const Map<String, String> _enWarnings = <String, String>{
    'need-include':
        'Ensure nginx.conf includes this vhost directory inside the http block',
    'need-reload': 'After editing run nginx -t and then nginx -s reload',
    'site-name-sanitized': 'Site name had special characters; the sanitized name is used for file and cache zones',
    'http-context': 'upstream / limit_req_zone / cache paths at the top are http-context and only work when included by http {}',
    'cache-dir': 'The cache directory must be writable by the nginx user; mount it on a data disk and clean regularly',
    'reset-headers': 'add_header inside a location overrides server-level security headers (nginx behavior); repeat them in the location if needed',
    'hsts-once': 'Enable HSTS on only one site; repeated headers make falling back to HTTP harder',
    'spa-fallback': 'SPA fallback sends missing paths to the entry file; make sure API routes are handled by the backend or proxy',
    'proxy-real-ip': 'The backend must trust X-Forwarded-* headers or logs and rate limits will see the proxy IP',
    'php-socket': 'FastCGI address must match the PHP-FPM listener (socket path or 127.0.0.1:9000)',
    'ip-allow-order': 'allow/deny are evaluated in order; allowlists need a final deny all (added automatically)',
    'anti-leech-none': "valid_referers 'none' allows direct requests (empty Referer); remove it for strict protection",
    'anti-leech-no-expires': 'Hotlink protection is on but no expires is set, so images get no cache headers',
    'gzip-static-need-files': 'gzip_static needs matching precompressed .gz files next to the originals',
    'http-not-redirect': 'HTTPS is enabled without HTTP redirect, so port 80 will not serve requests',
  };

  static const Map<String, String> _jaWarnings = <String, String>{
    'need-include':
        'nginx.conf の http ブロックでこの vhost ディレクトリが include されているか確認してください',
    'need-reload': '変更後は nginx -t で検証し、nginx -s reload で反映してください',
    'site-name-sanitized': 'サイト識別子に特殊文字があり、洗浄後の名前をファイル名とキャッシュ zone に使用します',
    'http-context': '先頭の upstream / limit_req_zone / キャッシュパスは http コンテキストであり、http ブロックからの include が必要です',
    'cache-dir':
        'キャッシュディレクトリは nginx 実行ユーザーが書き込める必要があります。データディスクに置き定期的に削除してください',
    'reset-headers': 'location 内の add_header は server レベルのセキュリティヘッダーを上書きします。必要なら location 内にも追記してください',
    'hsts-once': 'HSTS は 1 サイトのみで有効化してください。重複すると HTTP への切り戻しが難しくなります',
    'spa-fallback':
        'SPA フォールバックは存在しないパスを入口ファイルへ渡します。API パスがバックエンドやプロキシで処理されることを確認してください',
    'proxy-real-ip': 'バックエンドが X-Forwarded-* ヘッダーを信頼しないと、ログや制限がプロキシ IP になります',
    'php-socket':
        'FastCGI アドレスは PHP-FPM の待ち受け設定 (ソケットパスまたは 127.0.0.1:9000) と一致させてください',
    'ip-allow-order':
        'allow / deny は順番に評価されます。ホワイトリストでは最後に deny all が必要です（自動追加済み）',
    'anti-leech-none':
        "valid_referers の none は直接アクセス（空 Referer）を許可します。厳格にするには外してください",
    'anti-leech-no-expires': '直リンク防止は有効ですがキャッシュ時間が未設定のため、画像にキャッシュヘッダーが付きません',
    'gzip-static-need-files': 'gzip_static には同名の .gz 事前圧縮ファイルが必要です',
    'http-not-redirect': 'HTTPS は有効ですが HTTP リダイレクトが無効なため、80 ポートでは応答しません',
  };

  static const Map<String, String> _esWarnings = <String, String>{
    'need-include': 'Asegúrate de que nginx.conf incluye este directorio vhost dentro del bloque http',
    'need-reload': 'Tras editar ejecuta nginx -t y luego nginx -s reload',
    'site-name-sanitized': 'El nombre del sitio tenía caracteres especiales; se usa el nombre saneado para archivos y zonas de caché',
    'http-context': 'upstream / limit_req_zone / rutas de caché al inicio son de contexto http y solo funcionan si http {} los incluye',
    'cache-dir': 'El directorio de caché debe ser escribible por el usuario nginx; móntalo en un disco de datos y límpialo periódicamente',
    'reset-headers': 'add_header dentro de un location anula las cabeceras de seguridad del server (comportamiento de nginx); repítelas si hace falta',
    'hsts-once': 'Activa HSTS en un solo sitio; enviarlo repetido dificulta volver a HTTP',
    'spa-fallback': 'El fallback SPA envía rutas inexistentes al archivo de entrada; asegúrate de que la API la maneje el backend o proxy',
    'proxy-real-ip': 'El backend debe confiar en las cabeceras X-Forwarded-* o los registros y límites verán la IP del proxy',
    'php-socket': 'La dirección FastCGI debe coincidir con la escucha de PHP-FPM (ruta de socket o 127.0.0.1:9000)',
    'ip-allow-order': 'allow/deny se evalúan en orden; las listas blancas necesitan deny all al final (añadido automáticamente)',
    'anti-leech-none': "valid_referers 'none' permite acceso directo (Referer vacío); quítalo para protección estricta",
    'anti-leech-no-expires': 'La protección está activa pero no hay expires, así que las imágenes no reciben cabeceras de caché',
    'gzip-static-need-files': 'gzip_static necesita archivos .gz precomprimidos junto a los originales',
    'http-not-redirect': 'HTTPS está activo sin redirección HTTP, así que el puerto 80 no servirá peticiones',
  };

  String _code(
    Map<String, String> zh,
    Map<String, String> en,
    Map<String, String> ja,
    Map<String, String> es,
    String code,
  ) => switch (language) {
    AppLanguage.zhHans => zh[code] ?? code,
    AppLanguage.zhHant => zh[code] ?? code,
    AppLanguage.en => en[code] ?? code,
    AppLanguage.ja => ja[code] ?? code,
    AppLanguage.es => es[code] ?? code,
  };

  String error(String code) =>
      _code(_zhErrors, _enErrors, _jaErrors, _esErrors, code);

  String warning(String code) =>
      _code(_zhWarnings, _enWarnings, _jaWarnings, _esWarnings, code);

  String warningText(String code) => warning(code);
}

NginxConfigStrings get ngs => NginxConfigStrings.of(appLanguage);
