import 'package:develop_assistant/ui/tools/ops/tls_security_config_generator/tls_security_config_generator_core.dart';
import 'package:flutter_test/flutter_test.dart';

TlsInput cfg({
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
}) => kDefaultTlsInput.copyWith(
  domains: domains,
  port: port,
  profile: profile,
  certPath: certPath,
  keyPath: keyPath,
  chainPath: chainPath,
  redirect80: redirect80,
  http2: http2,
  hstsEnabled: hstsEnabled,
  hstsMaxAge: hstsMaxAge,
  hstsSubdomains: hstsSubdomains,
  hstsPreload: hstsPreload,
  ocsp: ocsp,
  resolver: resolver,
  mtls: mtls,
  mtlsCa: mtlsCa,
);

void main() {
  group('TlsSecurityConfigGenerator 解析与校验', () {
    test('域名解析与 IP 校验', () {
      final a = parseDomains('example.com, www.example.com');
      expect(a.domains, <String>['example.com', 'www.example.com']);
      expect(a.invalid, isEmpty);
      expect(
        parseDomains('*.example.com api.internal.example').domains,
        <String>['*.example.com', 'api.internal.example'],
      );
      final bad = parseDomains('bad_domain example..com');
      expect(bad.domains, isEmpty);
      expect(bad.invalid, <String>['bad_domain', 'example..com']);
      final blank = parseDomains('   ');
      expect(blank.domains, isEmpty);
      expect(blank.invalid, isEmpty);
      expect(isValidIp('223.5.5.5'), isTrue);
      expect(isValidIp('256.1.1.1'), isFalse);
      expect(isValidIp('2400:3200::1'), isTrue);
      expect(parseResolvers('223.5.5.5 119.29.29.29').ips, <String>[
        '223.5.5.5',
        '119.29.29.29',
      ]);
      expect(parseResolvers('1.1.1.1 bad').invalid, <String>['bad']);
    });

    test('默认输入通过校验', () {
      expect(validateTls(kDefaultTlsInput), isEmpty);
    });

    test('域名、端口与路径错误', () {
      expect(validateTls(cfg(domains: '')).join(' '), contains('不能为空'));
      expect(
        validateTls(cfg(domains: 'bad_domain')).join(' '),
        contains('域名格式无效'),
      );
      expect(validateTls(cfg(port: '0')).join(' '), contains('1-65535'));
      expect(validateTls(cfg(port: '70000')).join(' '), contains('1-65535'));
      expect(validateTls(cfg(port: 'abc')).join(' '), contains('1-65535'));
      expect(
        validateTls(cfg(certPath: 'certs/fullchain.pem')).join(' '),
        contains('证书链文件路径'),
      );
      expect(
        validateTls(cfg(keyPath: '/etc/ssl/private/priv key.pem')).join(' '),
        contains('私钥文件路径'),
      );
      expect(
        validateTls(
          cfg(
            certPath: '/etc/ssl/certs/a.pem',
            keyPath: '/etc/ssl/certs/a.pem',
          ),
        ).join(' '),
        contains('不能相同'),
      );
      expect(
        validateTls(cfg(chainPath: 'chain.pem')).join(' '),
        contains('OCSP 信任链路径'),
      );
    });

    test('OCSP resolver、HSTS 与 mTLS 错误', () {
      expect(validateTls(cfg(resolver: '')).join(' '), contains('不能为空'));
      expect(
        validateTls(cfg(resolver: 'dns.google')).join(' '),
        contains('resolver 格式无效'),
      );
      expect(validateTls(cfg(hstsMaxAge: '0')).join(' '), contains('正整数'));
      expect(validateTls(cfg(hstsMaxAge: 'abc')).join(' '), contains('正整数'));
      expect(
        validateTls(cfg(hstsPreload: true)).join(' '),
        contains('preload'),
      );
      expect(
        validateTls(
          cfg(hstsPreload: true, hstsSubdomains: true, hstsMaxAge: '15552000'),
        ).join(' '),
        contains('preload'),
      );
      expect(
        validateTls(
          cfg(hstsPreload: true, hstsSubdomains: true, hstsMaxAge: '31536000'),
        ),
        isEmpty,
      );
      expect(
        validateTls(cfg(mtls: true, mtlsCa: 'client-ca.pem')).join(' '),
        contains('mTLS 客户端 CA'),
      );
      expect(
        validateTls(cfg(mtls: true, mtlsCa: '/etc/ssl/certs/client-ca.pem')),
        isEmpty,
      );
      expect(
        validateTls(cfg(ocsp: false, resolver: '', chainPath: '')),
        isEmpty,
      );
    });
  });

  group('TlsSecurityConfigGenerator 配置生成', () {
    test('默认 Nginx 配置关键内容', () {
      final out = buildNginxConfig(kDefaultTlsInput);
      expect(out, contains('# /etc/nginx/conf.d/example.com.conf'));
      expect(out, contains('# 配置档案：现代（推荐）：TLS 1.2 + TLS 1.3'));
      expect(out, contains('listen 443 ssl;'));
      expect(out, contains('http2 on;'));
      expect(out, contains('server_name example.com;'));
      expect(out, contains('ssl_certificate /etc/ssl/certs/fullchain.pem;'));
      expect(
        out,
        contains('ssl_certificate_key /etc/ssl/private/privkey.pem;'),
      );
      expect(out, contains('ssl_protocols TLSv1.2 TLSv1.3;'));
      expect(out, contains("ssl_ciphers 'ECDHE-ECDSA-AES128-GCM-SHA256:"));
      expect(out, contains('ssl_prefer_server_ciphers off;'));
      expect(out, contains('ssl_ecdh_curve X25519:prime256v1:secp384r1;'));
      expect(out, contains('ssl_dhparam /etc/ssl/certs/dhparam.pem;'));
      expect(out, contains('ssl_session_tickets off;'));
      expect(out, contains('ssl_stapling on;'));
      expect(
        out,
        contains('ssl_trusted_certificate /etc/ssl/certs/chain.pem;'),
      );
      expect(out, contains('resolver 223.5.5.5 119.29.29.29 valid=300s;'));
      expect(
        out,
        contains(
          'add_header Strict-Transport-Security "max-age=31536000" always;',
        ),
      );
      expect(out, contains(r'return 301 https://$host$request_uri;'));
      expect(out, isNot(contains('ssl_verify_client')));
    });

    test('端口、HSTS 选项与 mTLS 变化', () {
      final out = buildNginxConfig(
        cfg(
          domains: '*.example.com www.example.com',
          port: '8443',
          profile: TlsProfile.strict,
          hstsMaxAge: '63072000',
          hstsSubdomains: true,
          hstsPreload: true,
          mtls: true,
          mtlsCa: '/etc/ssl/certs/client-ca.pem',
        ),
      );
      expect(out, contains('# /etc/nginx/conf.d/wildcard.example.com.conf'));
      expect(out, contains('listen 8443 ssl;'));
      expect(out, contains(r'return 301 https://$host:8443$request_uri;'));
      expect(out, contains('ssl_protocols TLSv1.3;'));
      expect(out, isNot(contains('ssl_ciphers')));
      expect(
        out,
        contains(
          'add_header Strict-Transport-Security "max-age=63072000; includeSubDomains; preload" always;',
        ),
      );
      expect(
        out,
        contains('ssl_client_certificate /etc/ssl/certs/client-ca.pem;'),
      );
      expect(out, contains('ssl_verify_client on;'));
      expect(out, contains('server_name *.example.com www.example.com;'));

      final off = buildNginxConfig(
        cfg(redirect80: false, http2: false, hstsEnabled: false, ocsp: false),
      );
      expect(off, isNot(contains('listen 80;')));
      expect(off, isNot(contains('http2 on;')));
      expect(off, contains('# HSTS 已关闭'));
      expect(off, contains('# OCSP Stapling 已关闭'));
    });

    test('兼容档包含 CBC 套件且仅 TLS 1.2 档限制协议', () {
      final compat = buildNginxConfig(cfg(profile: TlsProfile.compat));
      expect(compat, contains('ECDHE-RSA-AES128-SHA256'));
      expect(compat, contains('ssl_prefer_server_ciphers on;'));
      final tls12 = buildNginxConfig(cfg(profile: TlsProfile.tls12));
      expect(tls12, contains('ssl_protocols TLSv1.2;'));
      expect(tls12, isNot(contains('TLSv1.3;')));
    });

    test('Apache 配置', () {
      final out = buildApacheConfig(
        cfg(domains: 'example.com, www.example.com'),
      );
      expect(out, contains('<VirtualHost *:80>'));
      expect(out, contains('ServerAlias www.example.com'));
      expect(
        out,
        contains(r'Redirect permanent / https://example.com$request_uri'),
      );
      expect(out, contains('<VirtualHost *:443>'));
      expect(out, contains('SSLEngine on'));
      expect(out, contains('SSLProtocol all -SSLv3 -TLSv1 -TLSv1.1'));
      expect(out, contains('Protocols h2 http/1.1'));
      expect(out, contains('SSLUseStapling on'));
      expect(
        out,
        contains(
          'Header always set Strict-Transport-Security "max-age=31536000"',
        ),
      );
      final mtls = buildApacheConfig(cfg(mtls: true));
      expect(mtls, contains('SSLVerifyClient require'));
      expect(
        mtls,
        contains('SSLCACertificateFile /etc/ssl/certs/client-ca.pem'),
      );
    });

    test('生成与验证命令', () {
      final cmds = buildVerifyCommands(kDefaultTlsInput);
      expect(
        cmds,
        contains('openssl dhparam -out /etc/ssl/certs/dhparam.pem 2048'),
      );
      expect(cmds, contains('sudo nginx -t && sudo systemctl reload nginx'));
      expect(cmds, contains('sudo apachectl configtest'));
      expect(
        cmds,
        contains(
          'openssl s_client -connect example.com:443 -servername example.com -tls1_2',
        ),
      );
      expect(
        cmds,
        contains(
          'openssl s_client -connect example.com:443 -servername example.com -tls1_3',
        ),
      );
      expect(cmds, contains('-alpn h2'));
      expect(
        cmds,
        contains('nmap --script ssl-enum-ciphers -p 443 example.com'),
      );
      expect(cmds, contains('./testssl.sh example.com:443'));
      expect(cmds, contains('sslscan example.com:443'));
      expect(cmds, contains('grep -i strict-transport-security'));
      expect(cmds, contains('curl -sI http://example.com/'));
      expect(cmds, contains('openssl x509 -noout -enddate'));
      expect(
        buildVerifyCommands(cfg(profile: TlsProfile.strict)),
        contains('仅 TLS 1.3 档案，应失败'),
      );
    });
  });

  group('TlsSecurityConfigGenerator 风险与预设', () {
    test('默认无明显风险', () {
      expect(checkTlsRisks(kDefaultTlsInput), isEmpty);
      expect(overallTlsRisk(const <TlsRisk>[]), RiskLevel.low);
    });

    test('档案与 HSTS 风险', () {
      expect(
        checkTlsRisks(cfg(profile: TlsProfile.strict))
            .any((x) => x.text.contains('仅启用 TLS 1.3')),
        isTrue,
      );
      expect(
        checkTlsRisks(cfg(profile: TlsProfile.compat))
            .any((x) => x.text.contains('CBC')),
        isTrue,
      );
      expect(
        checkTlsRisks(cfg(profile: TlsProfile.tls12))
            .any((x) => x.text.contains('仅启用 TLS 1.2')),
        isTrue,
      );
      expect(
        checkTlsRisks(cfg(hstsEnabled: false))
            .any((x) => x.text.contains('未启用 HSTS')),
        isTrue,
      );
      expect(
        checkTlsRisks(cfg(hstsMaxAge: '86400'))
            .any((x) => x.text.contains('少于 180 天')),
        isTrue,
      );
      final pre = checkTlsRisks(
        cfg(hstsSubdomains: true, hstsPreload: true, hstsMaxAge: '63072000'),
      );
      expect(pre.any((x) => x.text.contains('preload')), isTrue);
      expect(pre.any((x) => x.text.contains('includeSubDomains')), isTrue);
      expect(overallTlsRisk(pre), RiskLevel.medium);
    });

    test('其他开关风险与总体等级', () {
      final risks = checkTlsRisks(
        cfg(mtls: true, ocsp: false, redirect80: false),
      );
      expect(risks.any((x) => x.text.contains('双向 TLS')), isTrue);
      expect(risks.any((x) => x.text.contains('OCSP Stapling')), isTrue);
      expect(risks.any((x) => x.text.contains('80 端口跳转')), isTrue);
      expect(overallTlsRisk(risks), RiskLevel.low);
      expect(
        overallTlsRisk(const <TlsRisk>[
          TlsRisk(level: RiskLevel.high, text: 'h'),
          TlsRisk(level: RiskLevel.low, text: 'l'),
        ]),
        RiskLevel.high,
      );
    });

    test('全部预设合法', () {
      expect(kTlsPresets.length, 5);
      for (final p in kTlsPresets) {
        expect(
          validateTls(
            cfg(
              domains: p.patch.domains,
              port: p.patch.port,
              profile: p.patch.profile,
              certPath: p.patch.certPath,
              keyPath: p.patch.keyPath,
              chainPath: p.patch.chainPath,
              redirect80: p.patch.redirect80,
              http2: p.patch.http2,
              hstsEnabled: p.patch.hstsEnabled,
              hstsMaxAge: p.patch.hstsMaxAge,
              hstsSubdomains: p.patch.hstsSubdomains,
              hstsPreload: p.patch.hstsPreload,
              ocsp: p.patch.ocsp,
              resolver: p.patch.resolver,
              mtls: p.patch.mtls,
              mtlsCa: p.patch.mtlsCa,
            ),
          ),
          isEmpty,
        );
      }
      final mtls = checkTlsRisks(kTlsPresets[2].patch);
      expect(mtls.any((x) => x.text.contains('双向 TLS')), isTrue);
      expect(
        buildNginxConfig(kTlsPresets[1].patch),
        contains('/etc/letsencrypt/live/example.com/fullchain.pem'),
      );
      expect(
        buildNginxConfig(kTlsPresets[3].patch),
        contains('max-age=63072000; includeSubDomains'),
      );
    });
  });
}
