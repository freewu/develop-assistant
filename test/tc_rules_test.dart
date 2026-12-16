import 'package:develop_assistant/ui/tools/generator/tc_rules/tc_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('HTB plan builds qdisc, classes, sfq and script', () {
    final plan = buildTcPlan(TcConfig());
    expect(plan.errors, isEmpty);
    expect(
      plan.add.first,
      startsWith('tc qdisc add dev eth0 root handle 1: htb'),
    );
    expect(
      plan.add.any((l) => l.contains('classid 1:10 htb rate 10mbit')),
      isTrue,
    );
    expect(plan.add.any((l) => l.contains('sfq perturb 10')), isTrue);
    expect(plan.script, contains('#!/bin/bash'));
    expect(plan.script, contains('tc -s qdisc show dev eth0'));
    expect(plan.warnings, contains('need-root'));
  });

  test('ingress adds ifb setup, netem and tbf modes behave', () {
    final ingress = buildTcPlan(
      TcConfig(direction: TcDirection.ingress, filterKind: TcFilterKind.port),
    );
    expect(ingress.add.any((l) => l.contains('modprobe ifb')), isTrue);
    expect(ingress.add.any((l) => l.contains('redirect dev ifb0')), isTrue);
    expect(ingress.add.any((l) => l.contains('match ip dport 80')), isTrue);

    final netem = buildTcPlan(
      TcConfig(mode: TcMode.netem, delayMs: '100', lossPct: '2'),
    );
    expect(netem.add.first, contains('root netem delay 100ms loss 2%'));

    final tbf = buildTcPlan(
      TcConfig(mode: TcMode.tbf, rate: '2', rateUnit: TcRateUnit.mbit),
    );
    expect(tbf.add.first, contains('root tbf rate 2mbit'));
  });

  test('validation returns stable error codes', () {
    expect(validateTc(TcConfig(dev: '')), contains('dev'));
    expect(validateTc(TcConfig(mode: TcMode.netem)), contains('netem-empty'));
    expect(validateTc(TcConfig(rate: '50', total: '100')), isEmpty);
    expect(
      validateTc(TcConfig(rate: '200', total: '100')),
      contains('rate-total'),
    );
    expect(validateTc(TcConfig(classId: '1')), contains('class-id'));
  });

  test('applyTcPreset updates config', () {
    final c = TcConfig();
    applyTcPreset(c, TcPresetId.tbf1m);
    expect(c.mode, TcMode.tbf);
  });
}
