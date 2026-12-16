import 'package:develop_assistant/ui/tools/generator/iptables_rules/iptables_core.dart';
import 'package:develop_assistant/ui/tools/generator/iptables_rules/iptables_simple.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseIptables handles commands and iptables-save policies', () {
    final result = parseIptables(
      'iptables -t nat -A PREROUTING -p tcp --dport 8080 -j REDIRECT --to-ports 80\n'
      ':INPUT DROP [0:0]\n'
      'not a rule',
    );
    expect(result.rules, hasLength(2));
    expect(result.rules.first.table, 'nat');
    expect(result.rules.first.op, IpOp.append);
    expect(result.rules.first.chain, 'PREROUTING');
    expect(result.rules.first.dport, '8080');
    expect(result.rules.first.args['toPorts'], '80');
    expect(result.rules[1].op, IpOp.policy);
    expect(result.rules[1].target, 'DROP');
    expect(result.errors, <String>['not a rule']);
  });

  test('buildRulePlan generates command, restore line and script', () {
    final cfg = RuleConfig(
      protocol: 'tcp',
      dport: '80',
      states: <String>['NEW'],
      comment: 'web',
    );
    final plan = buildRulePlan(cfg);
    expect(plan.errors, isEmpty);
    expect(
      plan.command,
      'iptables -t filter -A INPUT -p tcp --dport 80 -m state --state NEW '
      '-m comment --comment web -j ACCEPT',
    );
    expect(plan.restoreLine, startsWith('-A INPUT -p tcp'));
    expect(plan.persist, isNotEmpty);
    expect(buildIptablesScript(plan), contains(plan.command));
  });

  test('validation returns stable error codes', () {
    final c = RuleConfig()
      ..protocol = 'icmp'
      ..dport = '80';
    expect(validateRule(c), containsAll(<String>['port-proto']));
    expect(validateRule(RuleConfig()..table = ''), contains('table'));
    expect(
      validateRule(RuleConfig()..comment = 'x' * 257),
      contains('comment'),
    );
    expect(
      validateRule(
        RuleConfig()
          ..op = IpOp.policy
          ..target = 'REJECT',
      ),
      contains('policy'),
    );
  });

  test('simple open / forward plans generate expected commands', () {
    final open = buildSimplePlan(SimpleConfig(port: '443'));
    expect(open.errors, isEmpty);
    expect(
      open.commands.single,
      contains('-A INPUT -p tcp --dport 443 -j ACCEPT'),
    );
    expect(open.warnings, contains('simple-open-established'));

    final forward = buildSimplePlan(
      SimpleConfig(
        scene: SimpleScene.forward,
        port: '8080',
        targetIp: '192.168.1.10',
        targetPort: '80',
      ),
    );
    expect(forward.commands, hasLength(3));
    expect(
      forward.commands.first,
      contains('DNAT --to-destination 192.168.1.10:80'),
    );
    expect(forward.extra, isNotEmpty);
    expect(buildSimpleScript(forward), contains('#!/bin/bash'));

    final bad = buildSimplePlan(SimpleConfig(scene: SimpleScene.blockIp));
    expect(bad.errors, contains('simple-ip-required'));
  });
}
