import 'package:develop_assistant/ui/tools/generator/robots_txt_generator/robots_txt_gen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('buildRobotsTxt emits user-agent, rules, crawl-delay and sitemaps', () {
    final text = buildRobotsTxt(
      const RobotsBuildOptions(
        userAgent: 'Googlebot',
        rules: <RobotsRule>[
          RobotsRule(kind: RobotsRuleKind.disallow, path: '/admin/'),
          RobotsRule(kind: RobotsRuleKind.allow, path: '/public/'),
        ],
        sitemaps: <String>['https://example.com/sitemap.xml'],
        crawlDelay: 5,
      ),
    );
    expect(text, contains('User-agent: Googlebot'));
    expect(text, contains('Disallow: /admin/'));
    expect(text, contains('Allow: /public/'));
    expect(text, contains('Crawl-delay: 5'));
    expect(text, contains('\n\nSitemap: https://example.com/sitemap.xml'));
    expect(text.endsWith('\n'), isTrue);
  });

  test('buildRobotsTxt rejects invalid input kinds', () {
    expect(
      () => buildRobotsTxt(
        const RobotsBuildOptions(userAgent: '   ', rules: <RobotsRule>[]),
      ),
      throwsA(
        isA<RobotsGenException>().having(
          (e) => e.kind,
          'kind',
          RobotsErrorKind.uaEmpty,
        ),
      ),
    );
    expect(
      () => buildRobotsTxt(
        const RobotsBuildOptions(
          userAgent: '*',
          rules: <RobotsRule>[
            RobotsRule(kind: RobotsRuleKind.disallow, path: 'admin'),
          ],
        ),
      ),
      throwsA(
        isA<RobotsGenException>().having(
          (e) => e.kind,
          'kind',
          RobotsErrorKind.pathPrefix,
        ),
      ),
    );
    expect(
      () => buildRobotsTxt(
        const RobotsBuildOptions(
          userAgent: '*',
          rules: <RobotsRule>[],
          sitemaps: <String>['example.com/sitemap.xml'],
        ),
      ),
      throwsA(
        isA<RobotsGenException>().having(
          (e) => e.kind,
          'kind',
          RobotsErrorKind.sitemapScheme,
        ),
      ),
    );
  });

  test('presets include blockAdmin rules', () {
    final blockAdmin = kRobotsPresets.firstWhere(
      (p) => p.id == RobotsPresetId.blockAdmin,
    );
    expect(blockAdmin.userAgent, '*');
    expect(blockAdmin.rules.map((r) => r.path), contains('/admin/'));
  });
}
