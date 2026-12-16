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
}
