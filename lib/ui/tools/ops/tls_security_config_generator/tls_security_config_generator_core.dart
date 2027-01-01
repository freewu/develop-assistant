// TLS 安全配置生成: 生成 Nginx / Apache 的现代 TLS 配置, 覆盖协议、套件、HSTS、OCSP、HTTP/2、mTLS 与验证命令
// 纯 Dart 实现, 不依赖 Flutter。

enum TlsProfile {
  modern('modern'),
  strict('strict'),
  compat('compat'),
  tls12('tls12');

  const TlsProfile(this.wire);

  /// TS 中的原始字符串值。
  final String wire;
}

enum RiskLevel {
  high('high'),
  medium('medium'),
  low('low');

  const RiskLevel(this.wire);

  /// TS 中的原始字符串值。
  final String wire;
}

class TlsInput {
  const TlsInput({
    required this.domains,
    required this.port,
    required this.profile,
    required this.certPath,
    required this.keyPath,
    required this.chainPath,
    required this.redirect80,
    required this.http2,
    required this.hstsEnabled,
    required this.hstsMaxAge,
    required this.hstsSubdomains,
    required this.hstsPreload,
    required this.ocsp,
    required this.resolver,
    required this.mtls,
    required this.mtlsCa,
  });

  final String domains;
  final String port;
  final TlsProfile profile;
  final String certPath;
  final String keyPath;
  final String chainPath;
  final bool redirect80;
  final bool http2;
  final bool hstsEnabled;
  final String hstsMaxAge;
  final bool hstsSubdomains;
  final bool hstsPreload;
  final bool ocsp;
  final String resolver;
  final bool mtls;
  final String mtlsCa;

  TlsInput copyWith({
    String? domains,
    String? port,
    TlsProfile? profile,
    String? certPath,
    String? keyPath,
    String? chainPath,
    bool? redirect80,
    bool? http2,
    bool? hstsEnabled,
    String? hstsMaxAge,
    bool? hstsSubdomains,
    bool? hstsPreload,
    bool? ocsp,
    String? resolver,
    bool? mtls,
    String? mtlsCa,
  }) {
    return TlsInput(
      domains: domains ?? this.domains,
      port: port ?? this.port,
      profile: profile ?? this.profile,
      certPath: certPath ?? this.certPath,
      keyPath: keyPath ?? this.keyPath,
      chainPath: chainPath ?? this.chainPath,
      redirect80: redirect80 ?? this.redirect80,
      http2: http2 ?? this.http2,
      hstsEnabled: hstsEnabled ?? this.hstsEnabled,
      hstsMaxAge: hstsMaxAge ?? this.hstsMaxAge,
      hstsSubdomains: hstsSubdomains ?? this.hstsSubdomains,
      hstsPreload: hstsPreload ?? this.hstsPreload,
      ocsp: ocsp ?? this.ocsp,
      resolver: resolver ?? this.resolver,
      mtls: mtls ?? this.mtls,
      mtlsCa: mtlsCa ?? this.mtlsCa,
    );
  }
}

class TlsRisk {
  const TlsRisk({required this.level, required this.text, this.vars});

  final RiskLevel level;

  /// 中文文案模板（与 TS 原文一致）。
  final String text;
  final Map<String, String>? vars;
}

class TlsPreset {
  const TlsPreset({
    required this.key,
    required this.label,
    required this.desc,
    required this.patch,
  });

  final String key;
  final String label;
  final String desc;

  /// 预设的完整输入（TS 中的 `Partial<TlsInput>` 覆盖默认值）。
  final TlsInput patch;
}

const Map<TlsProfile, String> kTlsProfileLabel = <TlsProfile, String>{
  TlsProfile.modern: '现代（推荐）：TLS 1.2 + TLS 1.3',
  TlsProfile.strict: '严格：仅 TLS 1.3',
  TlsProfile.compat: '兼容旧客户端：TLS 1.2 + TLS 1.3',
  TlsProfile.tls12: '仅 TLS 1.2（极旧系统兼容）',
};

const List<TlsProfile> kTlsProfileOptions = <TlsProfile>[
  TlsProfile.modern,
  TlsProfile.strict,
  TlsProfile.compat,
  TlsProfile.tls12,
];

const String kModernCiphers =
    'ECDHE-ECDSA-AES128-GCM-SHA256:'
    'ECDHE-RSA-AES128-GCM-SHA256:'
    'ECDHE-ECDSA-AES256-GCM-SHA384:'
    'ECDHE-RSA-AES256-GCM-SHA384:'
    'ECDHE-ECDSA-CHACHA20-POLY1305:'
    'ECDHE-RSA-CHACHA20-POLY1305:'
    'DHE-RSA-AES128-GCM-SHA256:'
    'DHE-RSA-AES256-GCM-SHA384:'
    'DHE-RSA-CHACHA20-POLY1305';

const String kCompatCbcCiphers =
    'ECDHE-ECDSA-AES128-SHA256:'
    'ECDHE-RSA-AES128-SHA256:'
    'ECDHE-ECDSA-AES256-SHA384:'
    'ECDHE-RSA-AES256-SHA384:'
    'DHE-RSA-AES128-SHA256:'
    'DHE-RSA-AES256-SHA256:'
    'ECDHE-RSA-AES128-SHA:'
    'ECDHE-RSA-AES256-SHA';

const String kTls13Suites =
    'TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256:TLS_AES_128_GCM_SHA256';

const TlsInput kDefaultTlsInput = TlsInput(
  domains: 'example.com',
  port: '443',
  profile: TlsProfile.modern,
  certPath: '/etc/ssl/certs/fullchain.pem',
  keyPath: '/etc/ssl/private/privkey.pem',
  chainPath: '/etc/ssl/certs/chain.pem',
  redirect80: true,
  http2: true,
  hstsEnabled: true,
  hstsMaxAge: '31536000',
  hstsSubdomains: false,
  hstsPreload: false,
  ocsp: true,
  resolver: '223.5.5.5 119.29.29.29',
  mtls: false,
  mtlsCa: '/etc/ssl/certs/client-ca.pem',
);

const TlsPreset _presetPublic = TlsPreset(
  key: 'public',
  label: '公网 HTTPS 站点（推荐）',
  desc: 'TLS 1.2+1.3 · HSTS · OCSP · HTTP/2 · 80 跳转 HTTPS',
  patch: kDefaultTlsInput,
);

const TlsPreset _presetLetsEncrypt = TlsPreset(
  key: 'letsencrypt',
  label: "Let's Encrypt 站点",
  desc: '使用 /etc/letsencrypt 证书路径 · 多域名',
  patch: TlsInput(
    domains: 'example.com, www.example.com',
    port: '443',
    profile: TlsProfile.modern,
    certPath: '/etc/letsencrypt/live/example.com/fullchain.pem',
    keyPath: '/etc/letsencrypt/live/example.com/privkey.pem',
    chainPath: '/etc/letsencrypt/live/example.com/chain.pem',
    redirect80: true,
    http2: true,
    hstsEnabled: true,
    hstsMaxAge: '31536000',
    hstsSubdomains: false,
    hstsPreload: false,
    ocsp: true,
    resolver: '223.5.5.5 119.29.29.29',
    mtls: false,
    mtlsCa: '/etc/ssl/certs/client-ca.pem',
  ),
);

const TlsPreset _presetMtls = TlsPreset(
  key: 'mtls',
  label: '内部服务 mTLS',
  desc: '客户端证书双向校验 · 内网域名 · 关闭 OCSP/HSTS',
  patch: TlsInput(
    domains: 'api.internal.example',
    port: '443',
    profile: TlsProfile.modern,
    certPath: '/etc/ssl/certs/internal-fullchain.pem',
    keyPath: '/etc/ssl/private/internal-privkey.pem',
    chainPath: '/etc/ssl/certs/internal-chain.pem',
    redirect80: true,
    http2: true,
    hstsEnabled: false,
    hstsMaxAge: '31536000',
    hstsSubdomains: false,
    hstsPreload: false,
    ocsp: false,
    resolver: '223.5.5.5 119.29.29.29',
    mtls: true,
    mtlsCa: '/etc/ssl/certs/client-ca.pem',
  ),
);

const TlsPreset _presetStrict = TlsPreset(
  key: 'strict',
  label: '严格安全（仅 TLS 1.3）',
  desc: 'TLS 1.3 only · HSTS 2 年 + includeSubDomains',
  patch: TlsInput(
    domains: 'example.com',
    port: '443',
    profile: TlsProfile.strict,
    certPath: '/etc/ssl/certs/fullchain.pem',
    keyPath: '/etc/ssl/private/privkey.pem',
    chainPath: '/etc/ssl/certs/chain.pem',
    redirect80: true,
    http2: true,
    hstsEnabled: true,
    hstsMaxAge: '63072000',
    hstsSubdomains: true,
    hstsPreload: false,
    ocsp: true,
    resolver: '223.5.5.5 119.29.29.29',
    mtls: false,
    mtlsCa: '/etc/ssl/certs/client-ca.pem',
  ),
);

const TlsPreset _presetCompat = TlsPreset(
  key: 'compat',
  label: '旧客户端兼容',
  desc: '兼容部分 CBC 套件 · HSTS 180 天',
  patch: TlsInput(
    domains: 'example.com',
    port: '443',
    profile: TlsProfile.compat,
    certPath: '/etc/ssl/certs/fullchain.pem',
    keyPath: '/etc/ssl/private/privkey.pem',
    chainPath: '/etc/ssl/certs/chain.pem',
    redirect80: true,
    http2: true,
    hstsEnabled: true,
    hstsMaxAge: '15552000',
    hstsSubdomains: false,
    hstsPreload: false,
    ocsp: true,
    resolver: '223.5.5.5 119.29.29.29',
    mtls: false,
    mtlsCa: '/etc/ssl/certs/client-ca.pem',
  ),
);

const List<TlsPreset> kTlsPresets = <TlsPreset>[
  _presetPublic,
  _presetLetsEncrypt,
  _presetMtls,
  _presetStrict,
  _presetCompat,
];

final RegExp _domainRe = RegExp(
  r'^(\*\.)?([A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,}$',
);

/// 解析域名列表, 支持逗号或空格分隔与 *. 通配符
({List<String> domains, List<String> invalid}) parseDomains(String raw) {
  final trimmed = raw.trim();
  final parts = trimmed.isEmpty
      ? const <String>[]
      : trimmed.split(RegExp(r'[\s,]+')).where((p) => p.isNotEmpty).toList();
  final domains = <String>[];
  final invalid = <String>[];
  for (final p in parts) {
    if (_domainRe.hasMatch(p)) {
      domains.add(p);
    } else {
      invalid.add(p);
    }
  }
  return (domains: domains, invalid: invalid);
}

bool _isValidIPv4(String s) {
  final parts = s.split('.');
  if (parts.length != 4) return false;
  final digitRe = RegExp(r'^\d{1,3}$');
  for (final p in parts) {
    if (!digitRe.hasMatch(p)) return false;
    final n = int.parse(p);
    if (n < 0 || n > 255) return false;
  }
  return true;
}

bool _isValidIPv6(String s) {
  if (!s.contains(':')) return false;
  return RegExp(r'^[0-9A-Fa-f:]+$').hasMatch(s) && s.split('::').length <= 3;
}

bool isValidIp(String s) => _isValidIPv4(s) || _isValidIPv6(s);

bool isAbsolutePath(String p) =>
    p.startsWith('/') && !RegExp(r'\s').hasMatch(p) && p.length > 1;

({List<String> ips, List<String> invalid}) parseResolvers(String raw) {
  final trimmed = raw.trim();
  final parts = trimmed.isEmpty
      ? const <String>[]
      : trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  final ips = <String>[];
  final invalid = <String>[];
  for (final p in parts) {
    if (isValidIp(p)) {
      ips.add(p);
    } else {
      invalid.add(p);
    }
  }
  return (ips: ips, invalid: invalid);
}

/// JS `Number(x)` 的近似实现：解析失败返回 null（对应 NaN）。
double? _jsNumber(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return 0;
  return double.tryParse(s);
}

/// 校验输入参数
List<String> validateTls(TlsInput inp) {
  final errors = <String>[];
  final dom = parseDomains(inp.domains);
  if (dom.domains.isEmpty && dom.invalid.isEmpty) {
    errors.add('域名 / 主机名不能为空');
  }
  if (dom.invalid.isNotEmpty) {
    errors.add('域名格式无效（仅支持合规域名与 *.example.com 通配符，多个用逗号或空格分隔）');
  }
  final portNum = _jsNumber(inp.port);
  final badPort =
      portNum == null ||
      !portNum.isFinite ||
      portNum != portNum.roundToDouble() ||
      portNum < 1 ||
      portNum > 65535;
  if (!RegExp(r'^\d+$').hasMatch(inp.port.trim()) || badPort) {
    errors.add('HTTPS 监听端口必须为 1-65535 的整数');
  }
  if (!isAbsolutePath(inp.certPath.trim())) {
    errors.add('证书链文件路径必须以 / 开头的绝对路径（不能包含空白字符）');
  }
  if (!isAbsolutePath(inp.keyPath.trim())) {
    errors.add('私钥文件路径必须以 / 开头的绝对路径（不能包含空白字符）');
  }
  if (inp.certPath.trim().isNotEmpty &&
      inp.certPath.trim() == inp.keyPath.trim()) {
    errors.add('证书链与私钥文件路径不能相同');
  }
  if (inp.ocsp && !isAbsolutePath(inp.chainPath.trim())) {
    errors.add('OCSP 信任链路径必须以 / 开头的绝对路径');
  }
  if (inp.mtls && !isAbsolutePath(inp.mtlsCa.trim())) {
    errors.add('mTLS 客户端 CA 证书路径必须以 / 开头的绝对路径');
  }
  if (inp.ocsp) {
    final res = parseResolvers(inp.resolver);
    if (res.ips.isEmpty && res.invalid.isEmpty) {
      errors.add('OCSP DNS resolver 不能为空');
    }
    if (res.invalid.isNotEmpty) {
      errors.add('OCSP DNS resolver 格式无效（需为空格分隔的 IP 地址）');
    }
  }
  if (inp.hstsEnabled) {
    final age = inp.hstsMaxAge.trim();
    final ageNum = double.tryParse(age);
    if (!RegExp(r'^\d+$').hasMatch(age) || (ageNum ?? 0) <= 0) {
      errors.add('HSTS max-age 必须为正整数（秒）');
    } else if (inp.hstsPreload &&
        ((ageNum ?? 0) < 31536000 || !inp.hstsSubdomains)) {
      errors.add('启用 preload 需要 max-age 不少于 31536000 秒并勾选 includeSubDomains');
    }
  }
  return errors;
}

String firstDomain(TlsInput inp) {
  final dom = parseDomains(inp.domains).domains;
  return dom.isNotEmpty ? dom.first : 'example.com';
}

List<String> allDomains(TlsInput inp) {
  final dom = parseDomains(inp.domains).domains;
  return dom.isNotEmpty ? dom : <String>['example.com'];
}

String safePort(TlsInput inp) {
  final n = _jsNumber(inp.port);
  if (n == null ||
      !n.isFinite ||
      n != n.roundToDouble() ||
      n < 1 ||
      n > 65535) {
    return '443';
  }
  return '${n.round()}';
}

String safeMaxAge(TlsInput inp) {
  final age = inp.hstsMaxAge.trim();
  return RegExp(r'^\d+$').hasMatch(age) ? age : '31536000';
}

String hstsValue(TlsInput inp) {
  var v = 'max-age=${safeMaxAge(inp)}';
  if (inp.hstsSubdomains) v += '; includeSubDomains';
  if (inp.hstsPreload) v += '; preload';
  return v;
}

String cipherList(TlsProfile profile) => profile == TlsProfile.compat
    ? '$kModernCiphers:$kCompatCbcCiphers'
    : kModernCiphers;

List<String> _nginxProfileBlock(TlsInput inp) {
  final lines = <String>[];
  final p = inp.profile;
  final protocols = p == TlsProfile.strict
      ? 'TLSv1.3'
      : p == TlsProfile.tls12
      ? 'TLSv1.2'
      : 'TLSv1.2 TLSv1.3';
  lines.add('    # 协议与加密套件');
  lines.add('    ssl_protocols $protocols;');
  if (p != TlsProfile.strict) {
    lines.add("    ssl_ciphers '${cipherList(p)}';");
    lines.add(
      '    ssl_prefer_server_ciphers '
      '${p == TlsProfile.compat || p == TlsProfile.tls12 ? 'on' : 'off'};',
    );
  }
  lines.add('    ssl_ecdh_curve X25519:prime256v1:secp384r1;');
  if (p != TlsProfile.strict) {
    lines.add(
      '    ssl_dhparam /etc/ssl/certs/dhparam.pem;   # 生成命令见「生成与验证」标签页',
    );
  }
  if (p == TlsProfile.strict ||
      p == TlsProfile.modern ||
      p == TlsProfile.compat) {
    lines.add(
      '    # TLS 1.3 套件（OpenSSL 1.1.1+ 默认已启用强套件；Nginx 1.19.4+ 可取消下一行注释显式指定）',
    );
    lines.add('    # ssl_conf_command Ciphersuites $kTls13Suites;');
  }
  lines.add('    # 会话缓存与票据');
  lines.add('    ssl_session_cache shared:SSL:10m;');
  lines.add('    ssl_session_timeout 1d;');
  lines.add('    ssl_session_tickets off;');
  return lines;
}

/// 生成 Nginx server 配置片段
String buildNginxConfig(TlsInput inp) {
  final domains = allDomains(inp);
  final first = firstDomain(inp);
  final port = safePort(inp);
  final fileBase = first.replaceFirst(RegExp(r'^\*\.'), 'wildcard.');
  final lines = <String>[];
  lines.add('# /etc/nginx/conf.d/$fileBase.conf');
  lines.add('# 由 GeekIt 极客在线工具箱「TLS 安全配置生成器」生成');
  lines.add('# 配置档案：${kTlsProfileLabel[inp.profile]}');

  if (inp.redirect80) {
    final target = port == '443'
        ? r'https://$host$request_uri'
        : 'https://\$host:$port\$request_uri';
    lines.add('server {');
    lines.add('    listen 80;');
    lines.add('    listen [::]:80;');
    lines.add('    server_name ${domains.join(' ')};');
    lines.add('    return 301 $target;');
    lines.add('}');
  }

  lines.add('server {');
  lines.add('    listen $port ssl;');
  lines.add('    listen [::]:$port ssl;');
  if (inp.http2) {
    lines.add(
      '    http2 on;   # Nginx < 1.25.1 请删除本行，并将 listen 改为 listen $port ssl http2;',
    );
  }
  lines.add('    server_name ${domains.join(' ')};');
  lines.add(
    '    ssl_certificate ${inp.certPath.trim().isNotEmpty ? inp.certPath.trim() : '/etc/ssl/certs/fullchain.pem'};',
  );
  lines.add(
    '    ssl_certificate_key ${inp.keyPath.trim().isNotEmpty ? inp.keyPath.trim() : '/etc/ssl/private/privkey.pem'};',
  );
  lines.addAll(_nginxProfileBlock(inp));

  if (inp.ocsp) {
    final res = parseResolvers(inp.resolver).ips;
    lines.add('    # OCSP Stapling（需服务器可访问 CA 的 OCSP 响应）');
    lines.add('    ssl_stapling on;');
    lines.add('    ssl_stapling_verify on;');
    lines.add(
      '    ssl_trusted_certificate ${inp.chainPath.trim().isNotEmpty ? inp.chainPath.trim() : '/etc/ssl/certs/chain.pem'};',
    );
    lines.add(
      '    resolver ${res.isNotEmpty ? res.join(' ') : '223.5.5.5 119.29.29.29'} valid=300s;',
    );
    lines.add('    resolver_timeout 5s;');
  } else {
    lines.add('    # OCSP Stapling 已关闭');
  }

  if (inp.hstsEnabled) {
    lines.add('    # HSTS（确认所有子域均支持 HTTPS 后再考虑 includeSubDomains / preload）');
    lines.add(
      '    add_header Strict-Transport-Security "${hstsValue(inp)}" always;',
    );
  } else {
    lines.add('    # HSTS 已关闭');
  }

  if (inp.mtls) {
    lines.add('    # 双向 TLS（mTLS，校验客户端证书）');
    lines.add(
      '    ssl_client_certificate ${inp.mtlsCa.trim().isNotEmpty ? inp.mtlsCa.trim() : '/etc/ssl/certs/client-ca.pem'};',
    );
    lines.add('    ssl_verify_client on;');
    lines.add('    ssl_verify_depth 2;');
  }

  lines.add('    location / {');
  lines.add('        # 在此放置你的反向代理或静态资源配置，例如：');
  lines.add('        # proxy_pass http://127.0.0.1:8080;');
  lines.add('        # proxy_set_header Host \$host;');
  lines.add('        # proxy_set_header X-Forwarded-Proto \$scheme;');
  lines.add(
    '        # proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;',
  );
  lines.add('    }');
  lines.add('}');
  return lines.join('\n');
}

/// 生成 Apache VirtualHost 配置
String buildApacheConfig(TlsInput inp) {
  final domains = allDomains(inp);
  final first = firstDomain(inp);
  final rest = domains.length > 1 ? domains.sublist(1) : const <String>[];
  final port = safePort(inp);
  final fileBase = first.replaceFirst(RegExp(r'^\*\.'), 'wildcard.');
  final lines = <String>[];
  lines.add('# /etc/apache2/sites-available/$fileBase.conf');
  lines.add('# 由 GeekIt 极客在线工具箱「TLS 安全配置生成器」生成');
  lines.add('# 配置档案：${kTlsProfileLabel[inp.profile]}');

  if (inp.redirect80) {
    final target = port == '443'
        ? 'https://$first\$request_uri'
        : 'https://$first:$port\$request_uri';
    lines.add('<VirtualHost *:80>');
    lines.add('    ServerName $first');
    if (rest.isNotEmpty) lines.add('    ServerAlias ${rest.join(' ')}');
    lines.add('    Redirect permanent / $target');
    lines.add('</VirtualHost>');
  }

  lines.add('<VirtualHost *:$port>');
  lines.add('    ServerName $first');
  if (rest.isNotEmpty) lines.add('    ServerAlias ${rest.join(' ')}');
  lines.add('    SSLEngine on');
  lines.add(
    '    SSLCertificateFile ${inp.certPath.trim().isNotEmpty ? inp.certPath.trim() : '/etc/ssl/certs/fullchain.pem'}',
  );
  lines.add(
    '    SSLCertificateKeyFile ${inp.keyPath.trim().isNotEmpty ? inp.keyPath.trim() : '/etc/ssl/private/privkey.pem'}',
  );
  lines.add(
    '    SSLCertificateChainFile ${inp.chainPath.trim().isNotEmpty ? inp.chainPath.trim() : '/etc/ssl/certs/chain.pem'}',
  );

  lines.add('    # 协议与加密套件');
  if (inp.profile == TlsProfile.strict) {
    lines.add('    SSLProtocol -all +TLSv1.3');
    lines.add('    # TLS 1.3 套件由 OpenSSL 默认强套件管理，无需配置 SSLCipherSuite');
  } else {
    final proto = inp.profile == TlsProfile.tls12
        ? '-all +TLSv1.2'
        : 'all -SSLv3 -TLSv1 -TLSv1.1';
    lines.add('    SSLProtocol $proto');
    lines.add('    SSLCipherSuite ${cipherList(inp.profile)}');
    lines.add(
      '    SSLHonorCipherOrder '
      '${inp.profile == TlsProfile.compat || inp.profile == TlsProfile.tls12 ? 'on' : 'off'}',
    );
    lines.add('    SSLOpenSSLConfCmd DHParameters /etc/ssl/certs/dhparam.pem');
  }
  lines.add('    SSLOpenSSLConfCmd Curves X25519:prime256v1:secp384r1');
  if (inp.http2) lines.add('    Protocols h2 http/1.1');
  lines.add('    # 会话缓存与票据');
  lines.add('    SSLSessionCache shmcb:/var/cache/apache2/ssl_scache(512000)');
  lines.add('    SSLSessionCacheTimeout 86400');
  lines.add('    SSLSessionTickets off');

  if (inp.ocsp) {
    lines.add('    # OCSP Stapling');
    lines.add('    SSLUseStapling on');
    lines.add('    SSLStaplingCache shmcb:/var/run/ocsp(128000)');
    lines.add('    SSLStaplingResponderTimeout 5');
    lines.add('    SSLStaplingReturnResponderErrors off');
  } else {
    lines.add('    # OCSP Stapling 已关闭');
  }

  if (inp.hstsEnabled) {
    lines.add('    # HSTS（确认所有子域均支持 HTTPS 后再考虑 includeSubDomains / preload）');
    lines.add(
      '    Header always set Strict-Transport-Security "${hstsValue(inp)}"',
    );
  } else {
    lines.add('    # HSTS 已关闭');
  }

  if (inp.mtls) {
    lines.add('    # 双向 TLS（mTLS，校验客户端证书）');
    lines.add('    SSLVerifyClient require');
    lines.add('    SSLVerifyDepth 2');
    lines.add(
      '    SSLCACertificateFile ${inp.mtlsCa.trim().isNotEmpty ? inp.mtlsCa.trim() : '/etc/ssl/certs/client-ca.pem'}',
    );
  }

  lines.add('    # 在此放置你的站点配置，例如：');
  lines.add('    # DocumentRoot /var/www/html');
  lines.add('    # ProxyPass / http://127.0.0.1:8080/');
  lines.add('</VirtualHost>');
  return lines.join('\n');
}

/// 生成与验证命令
String buildVerifyCommands(TlsInput inp) {
  final first = firstDomain(inp);
  final port = safePort(inp);
  final cert = inp.certPath.trim().isNotEmpty
      ? inp.certPath.trim()
      : '/etc/ssl/certs/fullchain.pem';
  final key = inp.keyPath.trim().isNotEmpty
      ? inp.keyPath.trim()
      : '/etc/ssl/private/privkey.pem';
  final tls12Line = inp.profile == TlsProfile.strict
      ? '（仅 TLS 1.3 档案，应失败）'
      : '（应成功）';
  final tls13Line = inp.profile == TlsProfile.tls12
      ? '（仅 TLS 1.2 档案，应失败）'
      : '（应成功）';
  final lines = <String>[];
  lines.add('# 1. 生成 DHE 参数（DHE 套件需要，生成耗时较长属正常现象）');
  lines.add('openssl dhparam -out /etc/ssl/certs/dhparam.pem 2048');
  lines.add('# 2. 检查证书与私钥是否匹配（下方两行输出应一致）');
  lines.add('openssl x509 -noout -pubkey -in $cert | openssl sha256');
  lines.add('openssl pkey -pubout -in $key | openssl sha256');
  lines.add('# 3. 查看证书有效期与主体');
  lines.add('openssl x509 -in $cert -noout -dates -subject');
  lines.add('# 4. 校验 Nginx / Apache 配置语法并热加载');
  lines.add('sudo nginx -t && sudo systemctl reload nginx');
  lines.add('sudo apachectl configtest && sudo systemctl reload apache2');
  lines.add('# 5. 验证 TLS 1.2$tls12Line');
  lines.add(
    'openssl s_client -connect $first:$port -servername $first -tls1_2 </dev/null',
  );
  lines.add('# 6. 验证 TLS 1.3$tls13Line');
  lines.add(
    'openssl s_client -connect $first:$port -servername $first -tls1_3 </dev/null',
  );
  lines.add('# 7. 验证已禁用旧协议（TLS 1.0/1.1 应失败）');
  lines.add(
    'openssl s_client -connect $first:$port -servername $first -tls1_1 </dev/null',
  );
  lines.add('# 8. 验证 ALPN HTTP/2');
  lines.add(
    'openssl s_client -connect $first:$port -servername $first -alpn h2 </dev/null',
  );
  lines.add('# 9. 枚举协议与加密套件');
  lines.add('nmap --script ssl-enum-ciphers -p $port $first');
  lines.add('# 10. 使用 testssl.sh 全面检测');
  lines.add('./testssl.sh $first:$port');
  lines.add('# 11. 使用 sslscan 检查');
  lines.add('sslscan $first:$port');
  lines.add('# 12. 检查 HSTS 响应头');
  lines.add(
    'curl -sI https://$first:$port/ | grep -i strict-transport-security',
  );
  lines.add('# 13. 检查 HTTP 跳转 HTTPS');
  lines.add('curl -sI http://$first/ | head -n 5');
  lines.add('# 14. 检查证书到期时间');
  lines.add(
    'echo | openssl s_client -connect $first:$port -servername $first 2>/dev/null | openssl x509 -noout -enddate',
  );
  return lines.join('\n');
}

/// 风险与安全提示
List<TlsRisk> checkTlsRisks(TlsInput inp) {
  final risks = <TlsRisk>[];
  if (inp.profile == TlsProfile.strict) {
    risks.add(
      const TlsRisk(
        level: RiskLevel.medium,
        text: '仅启用 TLS 1.3：部分旧客户端与中间设备不支持，请确认访问端兼容',
      ),
    );
  }
  if (inp.profile == TlsProfile.compat) {
    risks.add(
      const TlsRisk(
        level: RiskLevel.medium,
        text: '兼容旧客户端档案包含 CBC 套件：存在弱套件风险，仅在确有旧客户端需求时使用',
      ),
    );
  }
  if (inp.profile == TlsProfile.tls12) {
    risks.add(
      const TlsRisk(
        level: RiskLevel.medium,
        text: '仅启用 TLS 1.2：未提供 TLS 1.3 的安全与性能优势，建议逐步启用 TLS 1.3',
      ),
    );
  }
  if (!inp.hstsEnabled) {
    risks.add(
      const TlsRisk(
        level: RiskLevel.medium,
        text: '未启用 HSTS：客户端首次仍可能通过 HTTP 明文访问，建议启用 HSTS',
      ),
    );
  } else {
    final age = double.tryParse(safeMaxAge(inp)) ?? double.infinity;
    if (age < 15552000) {
      risks.add(
        const TlsRisk(
          level: RiskLevel.low,
          text: 'HSTS max-age 少于 180 天（15552000 秒），保护窗口较短，建议不少于 1 年',
        ),
      );
    }
  }
  if (inp.hstsEnabled && inp.hstsPreload) {
    risks.add(
      const TlsRisk(
        level: RiskLevel.medium,
        text: '已启用 HSTS preload：提交到浏览器预加载列表后难以快速撤回，请确认所有子域长期支持 HTTPS',
      ),
    );
  }
  if (inp.hstsEnabled && inp.hstsSubdomains) {
    risks.add(
      const TlsRisk(
        level: RiskLevel.low,
        text: '已启用 includeSubDomains：所有子域都必须支持 HTTPS，否则将无法访问',
      ),
    );
  }
  if (inp.mtls) {
    risks.add(
      const TlsRisk(
        level: RiskLevel.low,
        text: '已启用双向 TLS（mTLS）：所有客户端必须提供由指定 CA 签发的证书，请确认客户端证书分发与续期',
      ),
    );
  }
  if (!inp.ocsp) {
    risks.add(
      const TlsRisk(
        level: RiskLevel.low,
        text: '未启用 OCSP Stapling：客户端需自行查询证书吊销状态，握手延迟与隐私略有影响',
      ),
    );
  }
  if (!inp.redirect80) {
    risks.add(
      const TlsRisk(
        level: RiskLevel.low,
        text: '未启用 80 端口跳转 HTTPS：HTTP 访问不会被自动重定向，建议启用',
      ),
    );
  }
  return risks;
}

RiskLevel overallTlsRisk(List<TlsRisk> risks) {
  if (risks.any((x) => x.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((x) => x.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}

const Map<RiskLevel, String> kTlsRiskLabel = <RiskLevel, String>{
  RiskLevel.high: '高',
  RiskLevel.medium: '中',
  RiskLevel.low: '低',
};
