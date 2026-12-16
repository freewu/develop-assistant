import 'package:develop_assistant/ui/tools/generator/nginx_config/nginx_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('default static plan produces server block and deploy commands', () {
    final plan = buildNginxPlan(NginxConfig());
    expect(plan.errors, isEmpty);
    expect(plan.fileName, 'example.conf');
    expect(plan.conf, contains('server_name example.com www.example.com;'));
    expect(plan.conf, contains('listen 80;'));
    expect(plan.conf, contains('root /var/www/example;'));
    expect(plan.deploy, isNotEmpty);
    expect(plan.warnings, isNotEmpty);
  });

  test('presets for spa / php / proxy / https render expected directives', () {
    final spa = NginxConfig();
    applyNginxPreset(spa, NginxPresetId.spaRoute);
    final spaPlan = buildNginxPlan(spa);
    expect(spaPlan.errors, isEmpty);
    expect(spaPlan.conf, contains('try_files'));

    final php = NginxConfig();
    applyNginxPreset(php, NginxPresetId.phpWordPress);
    final phpPlan = buildNginxPlan(php);
    expect(phpPlan.errors, isEmpty);
    expect(phpPlan.conf, contains('fastcgi_pass'));

    final proxy = NginxConfig();
    applyNginxPreset(proxy, NginxPresetId.proxyWebsocket);
    final proxyPlan = buildNginxPlan(proxy);
    expect(proxyPlan.errors, isEmpty);
    expect(proxyPlan.conf, contains('upstream example_backend'));
    expect(proxyPlan.conf, contains('proxy_pass'));
    expect(proxyPlan.conf, contains('Upgrade'));

    final https = NginxConfig();
    applyNginxPreset(https, NginxPresetId.httpsOptimized);
    final httpsPlan = buildNginxPlan(https);
    expect(httpsPlan.errors, isEmpty);
    expect(httpsPlan.conf, contains('listen 443 ssl http2;'));
    expect(httpsPlan.conf, contains('Strict-Transport-Security'));
  });

  test('validation catches invalid fields', () {
    final c = NginxConfig()..siteName = '';
    expect(validateNginx(c), contains('site-name'));
    final c2 = NginxConfig()..listenPort = '99999';
    expect(validateNginx(c2), contains('listen-port'));
    final c3 = NginxConfig()
      ..mode = NginxMode.proxy
      ..upstream = 'ftp://x';
    expect(validateNginx(c3), contains('upstream-format'));
  });
}
