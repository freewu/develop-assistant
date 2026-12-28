import 'package:develop_assistant/app.dart';
import 'package:develop_assistant/l10n/app_language.dart';
import 'package:develop_assistant/state/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpTools(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      DevelopAssistantApp(
        settings: SettingsController(language: AppLanguage.zhHans),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('工具'));
    await tester.pumpAndSettle();
  }

  Future<void> openTool(WidgetTester tester, String query, String name) async {
    await tester.enterText(find.byKey(const Key('tools-search')), query);
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  testWidgets('robots.txt 生成页：预设、清空与校验错误', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'robots', 'robots.txt 生成');

    String preview() => tester
        .widget<TextField>(find.byKey(const Key('robots-preview')))
        .controller!
        .text;

    expect(find.byKey(const Key('robots-preview')), findsOneWidget);
    await tester.tap(find.byKey(const Key('robots-preset-0')));
    await tester.pumpAndSettle();
    expect(preview(), contains('Disallow: /admin/'));
    expect(find.byKey(const Key('robots-error')), findsNothing);

    await tester.tap(find.byKey(const Key('robots-clear-rules')));
    await tester.pumpAndSettle();
    expect(preview(), isNot(contains('Disallow')));

    await tester.enterText(
      find.byKey(const Key('robots-sitemaps')),
      'bad-sitemap',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('robots-error')), findsOneWidget);
  });

  testWidgets('tc 规则页：预设切换与非法限速提示', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'tc 规则', 'tc 规则');

    String script() => tester
        .widget<TextField>(find.byKey(const Key('tc-script')))
        .controller!
        .text;

    expect(script(), contains('htb'));
    await tester.tap(find.byKey(const Key('tc-preset-5')));
    await tester.pumpAndSettle();
    expect(script(), contains('root tbf'));
    expect(find.byKey(const Key('tc-error-rate')), findsNothing);

    await tester.enterText(find.byKey(const Key('tc-rate')), 'abc');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tc-error-rate')), findsOneWidget);
  });

  testWidgets('nginx 配置页：预设生成配置与空站点名校验', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'nginx', 'nginx 配置');

    String conf() => tester
        .widget<TextField>(find.byKey(const Key('nginx-conf')))
        .controller!
        .text;

    expect(conf(), contains('server_name example.com'));
    expect(find.byKey(const Key('nginx-deploy')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nginx-preset-2')));
    await tester.pumpAndSettle();
    expect(conf(), contains('fastcgi_pass'));

    await tester.enterText(find.byKey(const Key('nginx-site-name')), '');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('nginx-error-site-name')), findsOneWidget);
  });

  testWidgets('iptables 规则页：简单配置、生成与解析载入', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'iptables', 'iptables 规则');

    expect(find.byKey(const Key('iptables-simple-commands')), findsOneWidget);
    expect(
      find.textContaining('iptables -t filter -A INPUT -p tcp --dport 80'),
      findsWidgets,
    );

    // 切到「生成」页签，查看默认规则命令。
    await tester.tap(find.byKey(const Key('iptables-tab-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('iptables-command')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('iptables-protocol')), 'tcp');
    await tester.enterText(find.byKey(const Key('iptables-dport')), '80');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('iptables -t filter -A INPUT -p tcp --dport 80'),
      findsWidgets,
    );

    // 切到「解析」页签，载入示例并加载第一条规则回生成页签。
    await tester.tap(find.byKey(const Key('iptables-tab-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('iptables-parse-sample')));
    await tester.pumpAndSettle();
    expect(find.text('共 2 条规则'), findsOneWidget);
    await tester.tap(find.byKey(const Key('iptables-load-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('iptables-command')), findsOneWidget);
    expect(
      find.textContaining(
        'iptables -t nat -A PREROUTING -p tcp --dport 8080 -j REDIRECT',
      ),
      findsWidgets,
    );
  });

  testWidgets('防火墙规则生成页：预设、后端切换与校验', (tester) async {
    await pumpTools(tester);
    await openTool(tester, '防火墙', '防火墙规则生成器');

    String script() => tester
        .widget<SelectableText>(find.byKey(const Key('firewall-script')))
        .data!;

    expect(script(), contains('iptables -P INPUT DROP'));
    expect(script(), isNot(contains('NFT-DROP')));

    await tester.ensureVisible(find.byKey(const Key('firewall-backend-1')));
    await tester.tap(find.byKey(const Key('firewall-backend-1')));
    await tester.pumpAndSettle();
    expect(script(), contains('table inet filter {'));

    await tester.ensureVisible(find.byKey(const Key('firewall-preset-open')));
    await tester.tap(find.byKey(const Key('firewall-preset-open')));
    await tester.pumpAndSettle();
    expect(script(), contains('policy accept;'));

    await tester.ensureVisible(find.byKey(const Key('firewall-ssh-port')));
    await tester.enterText(find.byKey(const Key('firewall-ssh-port')), '70000');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('firewall-error-0')), findsOneWidget);
  });

  testWidgets('fail2ban 配置生成页：预设、日志路径与校验', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'fail2ban', 'fail2ban 配置生成器');

    String config() => tester
        .widget<SelectableText>(find.byKey(const Key('f2b-config')))
        .data!;

    expect(config(), contains('[sshd]'));
    await tester.ensureVisible(find.byKey(const Key('f2b-preset-strict')));
    await tester.tap(find.byKey(const Key('f2b-preset-strict')));
    await tester.pumpAndSettle();
    expect(config(), contains('bantime.increment = true'));

    await tester.ensureVisible(find.byKey(const Key('f2b-ssh-log-1')));
    await tester.tap(find.byKey(const Key('f2b-ssh-log-1')));
    await tester.pumpAndSettle();
    expect(config(), contains('/var/log/secure'));

    await tester.ensureVisible(find.byKey(const Key('f2b-ssh-port')));
    await tester.enterText(find.byKey(const Key('f2b-ssh-port')), '');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('f2b-error-0')), findsOneWidget);
  });

  testWidgets('sudoers 配置生成页：预设、全部命令风险与错误提示', (tester) async {
    await pumpTools(tester);
    await openTool(tester, 'sudoers', 'sudoers 配置生成器');

    String config() => tester
        .widget<SelectableText>(find.byKey(const Key('sudo-config')))
        .data!;

    expect(config(), contains('Cmnd_Alias APP_OPS_CMDS'));
    await tester.ensureVisible(find.byKey(const Key('sudo-preset-restart')));
    await tester.tap(find.byKey(const Key('sudo-preset-restart')));
    await tester.pumpAndSettle();
    expect(config(), contains('NOPASSWD:'));

    await tester.ensureVisible(find.byKey(const Key('sudo-mode-1')));
    await tester.tap(find.byKey(const Key('sudo-mode-1')));
    await tester.pumpAndSettle();
    expect(config(), contains('(root) NOPASSWD: ALL'));
    expect(find.byKey(const Key('sudo-risk-level')), findsOneWidget);
    expect(find.byKey(const Key('sudo-risk-0')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('sudo-policy')));
    await tester.enterText(find.byKey(const Key('sudo-policy')), 'bad.name');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sudo-error-0')), findsOneWidget);
  });
}
