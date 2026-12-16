/// nginx 站点配置核心：校验、预设与配置文本生成。
library;

enum NginxMode { staticSite, spa, php, proxy }

enum NginxIpMode { off, allow, deny }

enum NginxPresetId {
  staticOptimized,
  spaRoute,
  phpWordPress,
  proxyWebsocket,
  httpsOptimized,
  antiLeechImage,
  apiCors,
}

const List<String> kExpiresOptions = <String>[
  '1h',
  '1d',
  '7d',
  '30d',
  '180d',
  '1y',
];

const List<String> kGzipLevels = <String>[
  '1',
  '2',
  '3',
  '4',
  '5',
  '6',
  '7',
  '8',
  '9',
];

class NginxConfig {
  NginxConfig({
    this.siteName = 'example',
    this.serverName = 'example.com www.example.com',
    this.listenPort = '80',
    this.https = false,
    this.certFile = '/etc/nginx/ssl/example.com.crt',
    this.keyFile = '/etc/nginx/ssl/example.com.key',
    this.redirectHttps = true,
    this.http2 = true,
    this.root = '/var/www/example',
    this.index = 'index.html index.htm',
    this.charset = 'utf-8',
    this.accessLog = true,
    this.errorLog = true,
    this.mode = NginxMode.staticSite,
    this.upstream = 'http://127.0.0.1:8080',
    this.keepHost = true,
    this.websocket = false,
    this.realIp = true,
    this.proxyTimeout = '60s',
    this.upstreamKeepalive = true,
    this.proxyCache = false,
    this.proxyCacheTime = '10m',
    this.fastcgi = 'unix:/run/php/php-fpm.sock',
    this.phpRoot = '/var/www/example',
    this.gzip = true,
    this.gzipLevel = '5',
    this.gzipTypes = true,
    this.expires = '30d',
    this.cacheImmutable = true,
    this.sendfile = true,
    this.keepaliveTimeout = '65',
    this.clientMaxBody = '20m',
    this.openFileCache = true,
    this.gzipStatic = false,
    this.fastcgiCache = false,
    this.fastcgiCacheTime = '15m',
    this.serverTokensOff = true,
    this.denyHidden = true,
    this.denyBackup = true,
    this.hsts = false,
    this.hstsMaxAge = '31536000',
    this.securityHeaders = true,
    this.antiLeech = false,
    this.antiLeechDomains = 'example.com',
    this.cors = false,
    this.corsOrigin = 'https://example.com',
    this.limitMethods = false,
    this.basicAuth = false,
    this.authFile = '/etc/nginx/.htpasswd',
    this.ipMode = NginxIpMode.off,
    this.ipList = '',
    this.limitReq = false,
    this.limitRate = '10r/s',
    this.limitBurst = '20',
    this.limitNoDelay = true,
    this.limitConn = false,
    this.limitConnNum = '20',
    this.redirectTo = '',
    this.errorPage = '/404.html',
    this.denyUa = false,
  });

  String siteName;
  String serverName;
  String listenPort;
  bool https;
  String certFile;
  String keyFile;
  bool redirectHttps;
  bool http2;
  String root;
  String index;
  String charset;
  bool accessLog;
  bool errorLog;
  NginxMode mode;

  String upstream;
  bool keepHost;
  bool websocket;
  bool realIp;
  String proxyTimeout;
  bool upstreamKeepalive;
  bool proxyCache;
  String proxyCacheTime;

  String fastcgi;
  String phpRoot;

  bool gzip;
  String gzipLevel;
  bool gzipTypes;
  String expires;
  bool cacheImmutable;
  bool sendfile;
  String keepaliveTimeout;
  String clientMaxBody;
  bool openFileCache;
  bool gzipStatic;
  bool fastcgiCache;
  String fastcgiCacheTime;

  bool serverTokensOff;
  bool denyHidden;
  bool denyBackup;
  bool hsts;
  String hstsMaxAge;
  bool securityHeaders;
  bool antiLeech;
  String antiLeechDomains;
  bool cors;
  String corsOrigin;
  bool limitMethods;
  bool basicAuth;
  String authFile;
  NginxIpMode ipMode;
  String ipList;

  bool limitReq;
  String limitRate;
  String limitBurst;
  bool limitNoDelay;
  bool limitConn;
  String limitConnNum;

  String redirectTo;
  String errorPage;
  bool denyUa;
}

bool _isPort(String v) {
  final s = v.trim();
  if (!RegExp(r'^\d{1,5}$').hasMatch(s)) return false;
  final n = int.parse(s);
  return n >= 1 && n <= 65535;
}

bool _isAbsPath(String v) => v.startsWith('/');
bool _isSize(String v) =>
    RegExp(r'^\d+[kmg]?$', caseSensitive: false).hasMatch(v.trim());
bool _isTime(String v) =>
    RegExp(r'^\d+(ms|s|m|h|d)?$', caseSensitive: false).hasMatch(v.trim());
bool _isDuration(String v) =>
    RegExp(r'^\d+(ms|s|m|h|d)$', caseSensitive: false).hasMatch(v.trim());
bool _isRate(String v) => RegExp(r'^\d+r\/[sm]$').hasMatch(v.trim());

bool _isIpv4(String v) {
  final m = RegExp(
    r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})(?:\/(\d{1,2}))?$',
  ).firstMatch(v);
  if (m == null) return false;
  for (var i = 1; i <= 4; i++) {
    if (int.parse(m.group(i)!) > 255) return false;
  }
  final p = m.group(5);
  return p == null || int.parse(p) <= 32;
}

/// IPv4 / CIDR / IPv6 / all / localhost。
bool isValidIpEntry(String v) {
  final s = v.trim();
  if (s == 'all' || s == 'localhost') return true;
  if (_isIpv4(s)) return true;
  return RegExp(r'^[0-9a-fA-F:]{2,45}(?:\/\d{1,3})?$').hasMatch(s) &&
      s.contains(':');
}

/// 站点标识：只允许字母数字下划线减号。
bool isValidSiteName(String v) =>
    RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(v.trim());

/// server_name：支持 example.com / *.example.com / _ / 正则 ~^... / 空格分隔多个。
bool isValidServerName(String v) {
  final list = v.trim().split(RegExp(r'\s+')).where((x) => x.isNotEmpty);
  if (list.isEmpty) return false;
  return list.every(
    (n) => n == '_' || RegExp(r'^~?\^?[\w.*:/-]+$').hasMatch(n),
  );
}

bool isValidUpstream(String v) =>
    RegExp(r'^(https?:\/\/[A-Za-z0-9_.-]+(:\d{1,5})?|unix:\/.+)$')
        .hasMatch(v.trim());

bool isValidFastcgi(String v) =>
    RegExp(r'^unix:\/.+$').hasMatch(v.trim()) ||
    RegExp(r'^[A-Za-z0-9_.-]+:\d{1,5}$').hasMatch(v.trim());

List<String> parseUpstreams(String v) => v
    .split('\n')
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty && !line.startsWith('#'))
    .toList(growable: false);

List<String> parseIpList(String v) => v
    .split('\n')
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty && !line.startsWith('#'))
    .toList(growable: false);

String safeName(NginxConfig c) {
  final n = c.siteName.trim().replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  return n.isEmpty ? 'site' : n;
}

String primaryDomain(NginxConfig c) {
  final list = c.serverName
      .trim()
      .split(RegExp(r'\s+'))
      .where((x) => x.isNotEmpty)
      .toList(growable: false);
  for (final item in list) {
    if (item != '_' && !item.startsWith('*') && !item.startsWith('~')) {
      return item;
    }
  }
  return list.isEmpty ? 'site' : list.first;
}

List<String> validateNginx(NginxConfig c) {
  final errs = <String>[];
  if (c.siteName.trim().isEmpty) errs.add('site-name');
  if (c.serverName.trim().isEmpty) {
    errs.add('server-name');
  } else if (!isValidServerName(c.serverName)) {
    errs.add('server-name-format');
  }
  if (!_isPort(c.listenPort)) errs.add('listen-port');
  if (c.https) {
    if (c.certFile.trim().isEmpty) {
      errs.add('https-cert');
    } else if (!_isAbsPath(c.certFile.trim())) {
      errs.add('https-cert-path');
    }
    if (c.keyFile.trim().isEmpty) {
      errs.add('https-key');
    } else if (!_isAbsPath(c.keyFile.trim())) {
      errs.add('https-key-path');
    }
  }
  if (c.redirectTo.trim() != '' &&
      !RegExp(r'^https?:\/\/[A-Za-z0-9_.:-]+(\/[A-Za-z0-9_\-./]*)?$')
          .hasMatch(c.redirectTo.trim())) {
    errs.add('redirect-to');
  }
  if (c.mode != NginxMode.proxy) {
    if (c.root.trim().isEmpty) {
      errs.add('root');
    } else if (!_isAbsPath(c.root.trim())) {
      errs.add('root-path');
    }
  }
  if (c.mode == NginxMode.proxy) {
    final ups = parseUpstreams(c.upstream);
    if (ups.isEmpty) {
      errs.add('upstream');
    } else if (ups.any((u) => !isValidUpstream(u))) {
      errs.add('upstream-format');
    }
    if (!_isTime(c.proxyTimeout)) errs.add('proxy-timeout');
    if (c.proxyCache && !_isDuration(c.proxyCacheTime)) {
      errs.add('proxy-cache-time');
    }
  }
  if (c.mode == NginxMode.php) {
    if (c.fastcgi.trim().isEmpty) {
      errs.add('fastcgi');
    } else if (!isValidFastcgi(c.fastcgi)) {
      errs.add('fastcgi-format');
    }
    if (c.phpRoot.trim().isEmpty) {
      errs.add('php-root');
    } else if (!_isAbsPath(c.phpRoot.trim())) {
      errs.add('php-root-path');
    }
    if (c.fastcgiCache && !_isDuration(c.fastcgiCacheTime)) {
      errs.add('fastcgi-cache-time');
    }
  }
  if (c.gzip) {
    final lv = int.tryParse(c.gzipLevel.trim());
    if (!RegExp(r'^[1-9]$').hasMatch(c.gzipLevel.trim()) ||
        lv == null ||
        lv < 1 ||
        lv > 9) {
      errs.add('gzip-level');
    }
  }
  if (c.expires != '' && !_isDuration(c.expires)) errs.add('expires-format');
  if (c.charset.trim() != '' &&
      !RegExp(r'^[\w-]+$').hasMatch(c.charset.trim())) {
    errs.add('charset-format');
  }
  if (c.index.trim() != '' &&
      !RegExp(r'^[\w.-]+(\s+[\w.-]+)*$').hasMatch(c.index.trim())) {
    errs.add('index-format');
  }
  if (c.keepaliveTimeout != '' && !_isTime(c.keepaliveTimeout)) {
    errs.add('keepalive-timeout');
  }
  if (c.clientMaxBody != '' && !_isSize(c.clientMaxBody)) {
    errs.add('client-max-body');
  }
  if (c.hsts) {
    if (!c.https) errs.add('hsts-needs-https');
    if (!RegExp(r'^\d+$').hasMatch(c.hstsMaxAge.trim())) {
      errs.add('hsts-max-age');
    }
  }
  if (c.antiLeech && c.antiLeechDomains.trim() == '') {
    errs.add('anti-leech-domains');
  }
  if (c.cors && c.corsOrigin.trim() == '') errs.add('cors-origin');
  if (c.basicAuth) {
    if (c.authFile.trim().isEmpty) {
      errs.add('auth-file');
    } else if (!_isAbsPath(c.authFile.trim())) {
      errs.add('auth-file-path');
    }
  }
  if (c.ipMode != NginxIpMode.off) {
    final list = parseIpList(c.ipList);
    if (list.isEmpty) {
      errs.add('ip-list');
    } else if (list.any((ip) => !isValidIpEntry(ip))) {
      errs.add('ip-list-format');
    }
  }
  if (c.limitReq) {
    if (!_isRate(c.limitRate)) errs.add('limit-rate');
    if (c.limitBurst != '' && !RegExp(r'^\d+$').hasMatch(c.limitBurst.trim())) {
      errs.add('limit-burst');
    }
  }
  if (c.limitConn && !RegExp(r'^\d+$').hasMatch(c.limitConnNum.trim())) {
    errs.add('limit-conn');
  }
  if (c.errorPage.trim() != '' && !_isAbsPath(c.errorPage.trim())) {
    errs.add('error-page-path');
  }
  if (c.siteName.trim().isNotEmpty && !isValidSiteName(c.siteName)) {
    // 源码只提示清洗，不阻断；这里保持与源码一致，不加入 errors。
  }
  return errs;
}

List<String> nginxWarnings(NginxConfig c, List<String> errors) {
  if (errors.isNotEmpty) return const <String>[];
  final ws = <String>['need-include', 'need-reload'];
  if (safeName(c) != c.siteName.trim()) ws.add('site-name-sanitized');
  if (c.limitReq ||
      c.limitConn ||
      c.proxyCache ||
      c.fastcgiCache ||
      c.mode == NginxMode.proxy) {
    ws.add('http-context');
  }
  if (c.proxyCache || c.fastcgiCache) ws.add('cache-dir');
  if (c.securityHeaders &&
      c.mode != NginxMode.proxy &&
      c.expires != '' &&
      c.cacheImmutable) {
    ws.add('reset-headers');
  }
  if (c.https && c.hsts) ws.add('hsts-once');
  if (c.mode == NginxMode.spa) ws.add('spa-fallback');
  if (c.mode == NginxMode.proxy && c.realIp) ws.add('proxy-real-ip');
  if (c.mode == NginxMode.php) ws.add('php-socket');
  if (c.ipMode == NginxIpMode.allow) ws.add('ip-allow-order');
  if (c.antiLeech) ws.add('anti-leech-none');
  if (c.antiLeech && c.expires == '') ws.add('anti-leech-no-expires');
  if (c.https && !c.redirectHttps) ws.add('http-not-redirect');
  if (c.gzipStatic) ws.add('gzip-static-need-files');
  return ws;
}

class NginxPlan {
  const NginxPlan({
    required this.errors,
    required this.warnings,
    required this.fileName,
    required this.conf,
    required this.deploy,
  });

  final List<String> errors;
  final List<String> warnings;
  final String fileName;
  final String conf;
  final List<String> deploy;
}

const String _imgExt = 'jpg|jpeg|png|gif|webp|avif|svg|ico|bmp';
const String _mediaExt = 'mp4|webm|flv|mp3|m4a';
const String _codeExt = 'css|js|mjs|map|woff|woff2|ttf|otf|eot';
const String _backupExt =
    'bak|old|sql|zip|tar|gz|tgz|log|ini|conf|swp|swo|orig|save';
const String _gzipTypes =
    'text/plain text/css text/xml text/javascript application/javascript application/json application/xml application/rss+xml image/svg+xml font/ttf font/otf application/vnd.ms-fontobject';
const String _tlsCiphers =
    'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305';

List<String> _cacheLocation(
  String ext,
  NginxConfig c, {
  String indent = '    ',
}) {
  return <String>[
    '$indent location ~* \\.($ext)\$ {',
    '$indent    expires ${c.expires};',
    if (c.cacheImmutable)
      '$indent    add_header Cache-Control "public, immutable";',
    if (c.gzipStatic) '$indent    gzip_static on;',
    '$indent    access_log off;',
    '$indent}',
  ];
}

List<String> _headerLines(String fileName) => <String>[
  '# ============================================================',
  '# $fileName — 由开发助手「nginx 配置」生成',
  '# 1. 保存为 $fileName, 放入 vhost 目录 (如 /etc/nginx/vhost/)',
  '# 2. 确认 nginx.conf 的 http {} 块中已包含: include /etc/nginx/vhost/*.conf;',
  '# 3. 校验并平滑重载: nginx -t && nginx -s reload',
  '# ============================================================',
];

List<String> _deployLines(String name, String fileName) => <String>[
  '# 1. 把 $fileName 放到 vhost 目录 (按实际环境调整路径)',
  'sudo cp $fileName /etc/nginx/vhost/$fileName',
  '# 2. 确认主配置 http {} 块内已 include:',
  '#    include /etc/nginx/vhost/*.conf;',
  '# 3. 校验并平滑重载 (校验失败时按提示修配置, 不要直接重载)',
  'sudo nginx -t',
  'sudo nginx -s reload',
  '# 4. 查看访问 / 错误日志',
  'sudo tail -f /var/log/nginx/$name.access.log',
  'sudo tail -f /var/log/nginx/$name.error.log',
];

List<String> _globalTips() => <String>[
  '# ============================================================',
  '# 以下为 nginx.conf 主配置的性能优化建议 (取消注释前请确认上下文)',
  '# ============================================================',
  '# worker_processes auto;                        # main: 一般等于 CPU 核数',
  '# worker_rlimit_nofile 65535;                   # main: 单进程文件描述符上限',
  '# worker_connections 10240;                     # events: 单 worker 最大连接数',
  '# multi_accept on;                              # events: 一次接受多个新连接',
  '# use epoll;                                    # events: Linux 高效事件模型',
  '# sendfile on; tcp_nopush on; tcp_nodelay on;   # http: 零拷贝与小包优化',
  '# keepalive_timeout 65; keepalive_requests 1000; # http: 长连接复用',
  '# client_body_buffer_size 128k;                 # http: 请求体缓冲区',
  '# client_header_buffer_size 4k;                 # http: 请求头缓冲区',
  '# server_tokens off;                            # http: 隐藏版本号',
  '# gzip on; gzip_vary on; gzip_comp_level 5;     # http: 全局压缩 (server 已配则二选一)',
  '# proxy_cache_path /var/cache/nginx levels=1:2 keys_zone=global:100m max_size=10g inactive=60m use_temp_path=off;  # http: 全局代理缓存',
  '# open_file_cache max=10000 inactive=30s;       # http: 全局文件句柄缓存',
];

NginxPlan buildNginxPlan(NginxConfig c) {
  final errors = validateNginx(c);
  final warnings = nginxWarnings(c, errors);
  final name = safeName(c);
  final fileName = '$name.conf';
  if (errors.isNotEmpty) {
    return NginxPlan(
      errors: errors,
      warnings: warnings,
      fileName: fileName,
      conf: '',
      deploy: const <String>[],
    );
  }
  final https = c.https;
  final port = c.listenPort.trim();
  final sslPort = port == '80' ? '443' : port;
  final httpPort = port;
  final serverNames = c.serverName
      .trim()
      .split(RegExp(r'\s+'))
      .where((x) => x.isNotEmpty)
      .join(' ');
  final indexParts = c.index
      .trim()
      .split(RegExp(r'\s+'))
      .where((x) => x.isNotEmpty)
      .toList(growable: false);
  final firstIndex = indexParts.isEmpty ? 'index.html' : indexParts.first;
  final ups = parseUpstreams(c.upstream);

  final http = <String>[];
  final servers = <String>[];

  if (c.limitReq) {
    http.add(
      'limit_req_zone \$binary_remote_addr zone=${name}_req:10m rate=${c.limitRate.trim()};',
    );
  }
  if (c.limitConn) {
    http.add('limit_conn_zone \$binary_remote_addr zone=${name}_conn:10m;');
  }
  if (c.proxyCache) {
    http.add(
      'proxy_cache_path /var/cache/nginx/$name levels=1:2 keys_zone=${name}_cache:10m max_size=1g inactive=60m use_temp_path=off;',
    );
  }
  if (c.fastcgiCache) {
    http.add(
      'fastcgi_cache_path /var/cache/nginx/${name}_fcgi levels=1:2 keys_zone=${name}_fcgi:10m max_size=512m inactive=60m use_temp_path=off;',
    );
  }
  if (c.mode == NginxMode.proxy) {
    http.add('upstream ${name}_backend {');
    for (final u in ups) {
      final addr = u.replaceFirst(RegExp(r'^https?:\/\/'), '');
      http.add('    server $addr;');
    }
    if (c.upstreamKeepalive) http.add('    keepalive 32;');
    http.add('}');
  }

  if (https && c.redirectHttps) {
    final tlsHost = sslPort == '443'
        ? 'https://\$host'
        : 'https://\$host:$sslPort';
    servers.add(
      <String>[
        'server {',
        '    # HTTP 跳转 HTTPS',
        '    listen 80;',
        '    listen [::]:80;',
        '    server_name $serverNames;',
        '    return 301 $tlsHost\$request_uri;',
        '}',
      ].join('\n'),
    );
  }

  final s = <String>[];
  if (https) {
    final flags = c.http2 ? ' ssl http2' : ' ssl';
    s.add('    listen $sslPort$flags;');
    s.add('    listen [::]:$sslPort$flags;');
  } else {
    s.add('    listen $httpPort;');
    s.add('    listen [::]:$httpPort;');
  }
  s.add('    server_name $serverNames;');

  String composeConf() {
    final parts = <String>[
      _headerLines(fileName).join('\n'),
      '',
      http.isEmpty
          ? ''
          : <String>[
              '# ---- http 上下文 (upstream / 限流 zone / 缓存路径) ----',
              ...http,
            ].join('\n'),
      '',
      servers.join('\n\n'),
      '',
      _globalTips().join('\n'),
    ].where((x) => x.isNotEmpty).toList();
    return parts.join('\n');
  }

  if (c.redirectTo.trim().isNotEmpty) {
    final target = c.redirectTo.trim().replaceFirst(RegExp(r'\/+$'), '');
    s.add('');
    s.add('    # 整站 301 跳转到 $target');
    s.add('    return 301 $target\$request_uri;');
    servers.add(<String>['server {', ...s, '}'].join('\n'));
    return NginxPlan(
      errors: errors,
      warnings: warnings,
      fileName: fileName,
      conf: composeConf(),
      deploy: _deployLines(name, fileName),
    );
  }

  if (c.charset.trim().isNotEmpty) {
    s.add('    charset ${c.charset.trim()};');
  }
  if (c.accessLog) s.add('    access_log /var/log/nginx/$name.access.log;');
  if (c.errorLog) {
    s.add('    error_log /var/log/nginx/$name.error.log warn;');
  }
  s.add('    root ${c.root.trim()};');
  if (c.index.trim().isNotEmpty) s.add('    index ${c.index.trim()};');
  if (c.clientMaxBody.trim().isNotEmpty) {
    s.add('    client_max_body_size ${c.clientMaxBody.trim()};');
  }

  if (https) {
    s.add('');
    s.add('    # ---- HTTPS / TLS ----');
    s.add('    ssl_certificate ${c.certFile.trim()};');
    s.add('    ssl_certificate_key ${c.keyFile.trim()};');
    s.add('    ssl_session_cache shared:${name}_ssl:10m;');
    s.add('    ssl_session_timeout 10m;');
    s.add('    ssl_session_tickets off;');
    s.add('    ssl_protocols TLSv1.2 TLSv1.3;');
    s.add('    ssl_ciphers $_tlsCiphers;');
    s.add('    ssl_prefer_server_ciphers off;');
  }

  final perf = <String>[];
  if (c.sendfile) {
    perf.addAll(<String>[
      '    sendfile on;',
      '    tcp_nopush on;',
      '    tcp_nodelay on;',
    ]);
  }
  if (c.keepaliveTimeout.trim().isNotEmpty) {
    perf.addAll(<String>[
      '    keepalive_timeout ${c.keepaliveTimeout.trim()};',
      '    keepalive_requests 1000;',
    ]);
  }
  if (c.openFileCache) {
    perf.addAll(<String>[
      '    open_file_cache max=10000 inactive=30s;',
      '    open_file_cache_valid 60s;',
      '    open_file_cache_min_uses 2;',
      '    open_file_cache_errors on;',
    ]);
  }
  if (c.gzip) {
    perf.addAll(<String>[
      '    gzip on;',
      '    gzip_vary on;',
      '    gzip_proxied any;',
      '    gzip_comp_level ${c.gzipLevel.trim()};',
      '    gzip_min_length 1k;',
      '    gzip_buffers 4 16k;',
      '    gzip_http_version 1.1;',
    ]);
    if (c.gzipTypes) perf.add('    gzip_types $_gzipTypes;');
  }
  s.add('');
  s.add('    # ---- 性能优化 (server 级) ----');
  s.addAll(perf);
  if (c.mode == NginxMode.proxy && c.proxyCache) {
    s.addAll(<String>[
      '    proxy_cache ${name}_cache;',
      '    proxy_cache_valid 200 302 ${c.proxyCacheTime.trim()};',
      '    proxy_cache_valid 404 1m;',
      '    proxy_cache_use_stale error timeout updating http_500 http_502 http_503 http_504;',
      '    add_header X-Cache-Status \$upstream_cache_status always;',
    ]);
  }

  final sec = <String>[];
  if (c.serverTokensOff) sec.add('    server_tokens off;');
  if (c.securityHeaders) {
    sec.addAll(<String>[
      '    add_header X-Frame-Options SAMEORIGIN always;',
      '    add_header X-Content-Type-Options nosniff always;',
      '    add_header Referrer-Policy strict-origin-when-cross-origin always;',
      '    add_header X-Permitted-Cross-Domain-Policies none always;',
    ]);
  }
  if (https && c.hsts) {
    sec.add(
      '    add_header Strict-Transport-Security "max-age=${c.hstsMaxAge.trim()}; includeSubDomains" always;',
    );
  }
  if (c.limitReq) {
    final burst = c.limitBurst.trim().isEmpty ? '20' : c.limitBurst.trim();
    sec.add(
      '    limit_req zone=${name}_req burst=$burst${c.limitNoDelay ? ' nodelay' : ''};',
    );
  }
  if (c.limitConn) {
    sec.add('    limit_conn ${name}_conn ${c.limitConnNum.trim()};');
  }
  if (c.basicAuth) {
    sec.addAll(<String>[
      '    auth_basic "Restricted";',
      '    auth_basic_user_file ${c.authFile.trim()};',
    ]);
  }
  if (c.ipMode == NginxIpMode.allow) {
    for (final ip in parseIpList(c.ipList)) {
      sec.add('    allow $ip;');
    }
    sec.add('    deny all;');
  } else if (c.ipMode == NginxIpMode.deny) {
    for (final ip in parseIpList(c.ipList)) {
      sec.add('    deny $ip;');
    }
  }
  if (sec.isNotEmpty) {
    s.add('');
    s.add('    # ---- 安全加固 ----');
    s.addAll(sec);
  }

  final filters = <String>[];
  if (c.limitMethods) {
    final allow = c.cors ? 'GET|POST|HEAD|OPTIONS' : 'GET|POST|HEAD';
    filters.addAll(<String>[
      '    if (\$request_method !~ ^($allow)\$) {',
      '        return 405;',
      '    }',
    ]);
  }
  if (c.denyUa) {
    filters.addAll(<String>[
      '    if (\$http_user_agent ~* (SemrushBot|AhrefsBot|MJ12Bot|DotBot|PetalBot|Bytespider|ZoominfoBot)) {',
      '        return 403;',
      '    }',
    ]);
  }
  if (filters.isNotEmpty) {
    s.add('');
    s.add('    # ---- 请求过滤 ----');
    s.addAll(filters);
  }

  if (c.denyHidden || c.denyBackup) {
    s.add('');
    s.add('    # ---- 阻止访问敏感文件 ----');
    if (c.denyHidden) {
      s.addAll(<String>[
        '    location ^~ /.well-known/acme-challenge/ {',
        '        allow all;',
        '    }',
        '    location ~ /\\. {',
        '        deny all;',
        '        access_log off;',
        '    }',
      ]);
    }
    if (c.denyBackup) {
      s.addAll(<String>[
        '    location ~* \\.($_backupExt)\$ {',
        '        deny all;',
        '        access_log off;',
        '    }',
      ]);
    }
  }

  s.add('');
  if (c.mode == NginxMode.staticSite) {
    s.addAll(<String>[
      '    location / {',
      '        try_files \$uri \$uri/ =404;',
      '    }',
    ]);
  } else if (c.mode == NginxMode.spa) {
    s.addAll(<String>[
      '    # 前端路由: 找不到的路径交给入口文件',
      '    location / {',
      '        try_files \$uri \$uri/ /$firstIndex;',
      '    }',
    ]);
  } else if (c.mode == NginxMode.php) {
    s.addAll(<String>[
      '    location / {',
      '        try_files \$uri \$uri/ /index.php?\$query_string;',
      '    }',
      '',
      '    location ~ \\.php\$ {',
      '        try_files \$uri =404;',
      '        fastcgi_pass ${c.fastcgi.trim()};',
      '        fastcgi_index index.php;',
      '        include fastcgi_params;',
      '        fastcgi_param SCRIPT_FILENAME ${c.phpRoot.trim().replaceFirst(RegExp(r'\/+$'), '')}\$fastcgi_script_name;',
      '        fastcgi_read_timeout 300s;',
      '        fastcgi_buffers 16 16k;',
      '        fastcgi_buffer_size 32k;',
    ]);
    if (c.fastcgiCache) {
      s.addAll(<String>[
        '        fastcgi_cache ${name}_fcgi;',
        '        fastcgi_cache_valid 200 301 302 ${c.fastcgiCacheTime.trim()};',
        '        fastcgi_cache_use_stale error timeout invalid_header http_500;',
        '        add_header X-Fastcgi-Cache \$upstream_cache_status always;',
      ]);
    }
    s.add('    }');
  } else {
    s.addAll(<String>[
      '    location / {',
      '        proxy_pass http://${name}_backend;',
      '        proxy_http_version 1.1;',
      '        proxy_set_header Host ${c.keepHost ? '\$host' : '\$proxy_host'};',
    ]);
    if (c.realIp) {
      s.addAll(<String>[
        '        proxy_set_header X-Real-IP \$remote_addr;',
        '        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;',
        '        proxy_set_header X-Forwarded-Proto \$scheme;',
        '        proxy_set_header X-Forwarded-Host \$host;',
      ]);
    }
    if (c.websocket) {
      s.addAll(<String>[
        '        proxy_set_header Upgrade \$http_upgrade;',
        '        proxy_set_header Connection "upgrade";',
      ]);
    } else {
      s.add('        proxy_set_header Connection "";');
    }
    s.addAll(<String>[
      '        proxy_connect_timeout ${c.proxyTimeout.trim()};',
      '        proxy_send_timeout ${c.proxyTimeout.trim()};',
      '        proxy_read_timeout ${c.websocket ? '3600s' : c.proxyTimeout.trim()};',
      '        proxy_buffering on;',
      '        proxy_buffer_size 16k;',
      '        proxy_buffers 8 16k;',
      '    }',
    ]);
  }

  if (c.expires != '' || c.antiLeech) {
    s.add('');
    s.add('    # ---- 静态资源缓存 ----');
    if (c.antiLeech) {
      s.addAll(<String>[
        '    location ~* \\.($_imgExt|$_mediaExt)\$ {',
        '        valid_referers none blocked server_names ${c.antiLeechDomains.trim()};',
        '        if (\$invalid_referer) {',
        '            return 403;',
        '        }',
      ]);
      if (c.expires != '') {
        s.add('        expires ${c.expires};');
        if (c.cacheImmutable) {
          s.add('        add_header Cache-Control "public, immutable";');
        }
      }
      if (c.gzipStatic) s.add('        gzip_static on;');
      s.addAll(<String>['        access_log off;', '    }']);
      if (c.expires != '') s.addAll(_cacheLocation(_codeExt, c));
    } else {
      s.addAll(_cacheLocation('$_imgExt|$_mediaExt|$_codeExt', c));
    }
  }

  if (c.cors) {
    final origin = c.corsOrigin.trim();
    final credentials = origin != '*';
    s.add('');
    s.add('    # ---- 跨域 (CORS) ----');
    s.add('    add_header Access-Control-Allow-Origin "$origin" always;');
    if (credentials) {
      s.add('    add_header Access-Control-Allow-Credentials "true" always;');
    }
    s.addAll(<String>[
      '    if (\$request_method = OPTIONS) {',
      '        add_header Access-Control-Allow-Origin "$origin" always;',
      '        add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, PATCH, OPTIONS" always;',
      '        add_header Access-Control-Allow-Headers "Content-Type, Authorization, X-Requested-With" always;',
      '        add_header Access-Control-Max-Age "86400" always;',
      '        return 204;',
      '    }',
    ]);
  }

  if (c.errorPage.trim() != '') {
    s.addAll(<String>[
      '',
      '    error_page 404 ${c.errorPage.trim()};',
      '    location = ${c.errorPage.trim()} {',
      '        internal;',
      '    }',
    ]);
  }
  s.addAll(<String>[
    '',
    '    location = /favicon.ico {',
    '        access_log off;',
    '        log_not_found off;',
    '    }',
  ]);

  servers.add(<String>['server {', ...s, '}'].join('\n'));

  return NginxPlan(
    errors: errors,
    warnings: warnings,
    fileName: fileName,
    conf: composeConf(),
    deploy: _deployLines(name, fileName),
  );
}

void applyNginxPreset(NginxConfig c, NginxPresetId id) {
  switch (id) {
    case NginxPresetId.staticOptimized:
      c
        ..mode = NginxMode.staticSite
        ..https = false
        ..gzip = true
        ..gzipTypes = true
        ..expires = '30d'
        ..cacheImmutable = true
        ..securityHeaders = true
        ..serverTokensOff = true
        ..denyHidden = true
        ..denyBackup = true
        ..sendfile = true
        ..openFileCache = true
        ..keepaliveTimeout = '65'
        ..clientMaxBody = '20m';
    case NginxPresetId.spaRoute:
      c
        ..mode = NginxMode.spa
        ..root = '/var/www/spa'
        ..index = 'index.html'
        ..expires = '30d'
        ..cacheImmutable = true
        ..gzip = true
        ..gzipTypes = true
        ..clientMaxBody = '50m';
    case NginxPresetId.phpWordPress:
      c
        ..mode = NginxMode.php
        ..root = '/var/www/wordpress'
        ..index = 'index.php index.html'
        ..fastcgi = 'unix:/run/php/php-fpm.sock'
        ..phpRoot = '/var/www/wordpress'
        ..fastcgiCache = true
        ..fastcgiCacheTime = '15m'
        ..clientMaxBody = '64m'
        ..denyHidden = true
        ..denyBackup = true;
    case NginxPresetId.proxyWebsocket:
      c
        ..mode = NginxMode.proxy
        ..upstream = 'http://127.0.0.1:8080'
        ..keepHost = true
        ..websocket = true
        ..realIp = true
        ..upstreamKeepalive = true
        ..proxyTimeout = '120s'
        ..clientMaxBody = '100m'
        ..proxyCache = false;
    case NginxPresetId.httpsOptimized:
      c
        ..https = true
        ..redirectHttps = true
        ..http2 = true
        ..hsts = true
        ..hstsMaxAge = '31536000'
        ..securityHeaders = true
        ..gzip = true;
    case NginxPresetId.antiLeechImage:
      c
        ..mode = NginxMode.staticSite
        ..antiLeech = true
        ..antiLeechDomains = 'example.com www.example.com'
        ..expires = '30d'
        ..cacheImmutable = true
        ..gzipStatic = true;
    case NginxPresetId.apiCors:
      c
        ..mode = NginxMode.proxy
        ..upstream = 'http://127.0.0.1:3000'
        ..realIp = true
        ..keepHost = true
        ..cors = true
        ..corsOrigin = '*'
        ..limitMethods = true
        ..proxyCache = false;
  }
}
