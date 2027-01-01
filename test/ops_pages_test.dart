import 'package:develop_assistant/theme/app_theme.dart';
import 'package:develop_assistant/ui/tools/tool_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _newOpsIds = <String>[
  'fstab_gen',
  'sysctl_gen',
  'systemd_gen',
  'quota_planner',
  'dmesg_filter',
  'lsblk_parser',
  'sshd_gen',
  'config_generator',
  'ssh_key_gen',
  'ss_netstat_parser',
  'bond_bridge_vlan_generator',
  'netplan_static_ip_generator',
  'prometheus_storage_calc',
  'auditd_rules_generator',
  'docker_daemon_json_generator',
  'swap_ulimit_planner',
  'server_concurrency_calc',
  'port_planning_generator',
  'tls_security_config_generator',
];

String? selectableText(WidgetTester tester, String key) {
  final finder = find.byKey(Key(key));
  if (finder.evaluate().isEmpty) return null;
  final w = tester.widget(finder);
  if (w is SelectableText) return w.data;
  return null;
}

void main() {
  testWidgets('19 个新增运维工具页面可打开并渲染', (tester) async {
    tester.view.physicalSize = const Size(1280, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final id in _newOpsIds) {
      final tool = kTools.firstWhere(
        (t) => t.id == id,
        orElse: () => throw StateError('missing $id'),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Builder(builder: tool.builder),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Scaffold), findsWidgets, reason: id);
    }
  });

  testWidgets('配置生成器页面交互：切换设备与修改主机名', (tester) async {
    tester.view.physicalSize = const Size(1280, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tool = kTools.firstWhere((t) => t.id == 'config_generator');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Builder(builder: tool.builder),
      ),
    );
    await tester.pumpAndSettle();
    expect(selectableText(tester, 'config-output'), contains('hostname R1'));
    await tester.ensureVisible(find.byKey(const Key('config-hostname')));
    await tester.enterText(find.byKey(const Key('config-hostname')), 'edge');
    await tester.pumpAndSettle();
    expect(selectableText(tester, 'config-output'), contains('hostname edge'));
  });

  testWidgets('SSH 密钥生成器页面：点击生成后展示公钥和指纹', (tester) async {
    tester.view.physicalSize = const Size(1280, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tool = kTools.firstWhere((t) => t.id == 'ssh_key_gen');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Builder(builder: tool.builder),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('ssh-generate')));
    await tester.tap(find.byKey(const Key('ssh-generate')));
    await tester.pumpAndSettle();
    expect(
      selectableText(tester, 'ssh-public-key'),
      startsWith('ssh-ed25519 '),
    );
    expect(
      selectableText(tester, 'ssh-private-key'),
      contains('BEGIN OPENSSH PRIVATE KEY'),
    );
    expect(selectableText(tester, 'ssh-fingerprint'), startsWith('SHA256:'));
  });

  testWidgets('dmesg 日志过滤器页面：加载样例后统计出重复行', (tester) async {
    tester.view.physicalSize = const Size(1280, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tool = kTools.firstWhere((t) => t.id == 'dmesg_filter');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Builder(builder: tool.builder),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('dmesg-sample')));
    await tester.tap(find.byKey(const Key('dmesg-sample')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dmesg-entries')), findsOneWidget);
    expect(find.byKey(const Key('dmesg-dup')), findsOneWidget);
  });
}
