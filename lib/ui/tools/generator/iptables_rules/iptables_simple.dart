import 'iptables_core.dart';

/// 场景
enum SimpleScene { open, blockIp, blockNet, forward }

class SimpleConfig {
  SimpleConfig({
    this.scene = SimpleScene.open,
    this.protocol = 'tcp',
    this.port = '80',
    this.sourceIp = '',
    this.sourceNet = '',
    this.targetIp = '',
    this.targetPort = '',
    this.outIface = 'eth0',
    this.comment = '',
  });

  SimpleScene scene;
  String protocol;
  String port;
  String sourceIp;
  String sourceNet;
  String targetIp;
  String targetPort;
  String outIface;
  String comment;
}

class SimplePlan {
  const SimplePlan({
    required this.errors,
    required this.warnings,
    required this.commands,
    required this.extra,
    required this.restore,
    required this.view,
    required this.remove,
    required this.persist,
    required this.fileName,
  });

  final List<String> errors;
  final List<String> warnings;
  final List<String> commands;
  final List<String> extra;
  final List<String> restore;
  final List<String> view;
  final List<String> remove;
  final List<String> persist;
  final String fileName;
}

bool _isIpv4(String v) {
  final m = RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$')
      .firstMatch(v);
  if (m == null) return false;
  for (var i = 1; i <= 4; i++) {
    if (int.parse(m.group(i)!) > 255) return false;
  }
  return true;
}

bool _isIpv6(String v) {
  if (!v.contains(':') || !RegExp(r'^[0-9a-fA-F:]+$').hasMatch(v)) {
    return false;
  }
  if (RegExp(r'::').allMatches(v).length > 1) return false;
  return v.split(':').length <= 8;
}

/// IP 字面量（仅 IPv4 / IPv6，不接受主机名）。
bool isIpLiteral(String v) => _isIpv4(v) || _isIpv6(v);

/// 网段（IPv4 / IPv6 + 掩码）。
bool isCidr(String v) {
  final i = v.lastIndexOf('/');
  if (i <= 0) return false;
  final addr = v.substring(0, i);
  final mask = v.substring(i + 1);
  if (!RegExp(r'^\d{1,3}$').hasMatch(mask)) return false;
  final n = int.parse(mask);
  if (_isIpv4(addr)) return n <= 32;
  if (_isIpv6(addr)) return n <= 128;
  return false;
}

bool _isSinglePort(String v) {
  if (!RegExp(r'^\d{1,5}$').hasMatch(v)) return false;
  final n = int.parse(v);
  return n >= 1 && n <= 65535;
}

List<String> _dedupe(List<String> arr) {
  final seen = <String>{};
  return <String>[
    for (final s in arr)
      if (seen.add(s)) s,
  ];
}

String _fileNameOf(SimpleScene scene) => switch (scene) {
  SimpleScene.open => 'iptables-open.sh',
  SimpleScene.blockIp => 'iptables-block-ip.sh',
  SimpleScene.blockNet => 'iptables-block-net.sh',
  SimpleScene.forward => 'iptables-forward.sh',
};

RuleConfig _mk({
  String table = 'filter',
  String chain = 'INPUT',
  String protocol = '',
  String source = '',
  String destination = '',
  String dport = '',
  String target = 'ACCEPT',
  Map<String, String>? args,
  String comment = '',
  String outIface = '',
}) => RuleConfig(
  table: table,
  chain: chain,
  protocol: protocol,
  source: source,
  destination: destination,
  dport: dport,
  target: target,
  args: args ?? <String, String>{},
  comment: comment,
  outIface: outIface,
  position: '',
);

SimplePlan buildSimplePlan(SimpleConfig c) {
  final errors = <String>[];
  final warnings = <String>[];
  final extra = <String>[];
  final rules = <RuleConfig>[];

  final proto = c.protocol.trim() == 'udp' ? 'udp' : 'tcp';
  final comment = c.comment.trim();
  final port = c.port.trim();

  if (c.scene == SimpleScene.open || c.scene == SimpleScene.forward) {
    if (port.isEmpty) {
      errors.add('simple-port-required');
    } else if (!isValidPort(port)) {
      errors.add('simple-port-format');
    }
  }
  if (c.scene == SimpleScene.blockIp) {
    final ip = c.sourceIp.trim();
    if (ip.isEmpty) {
      errors.add('simple-ip-required');
    } else if (!isIpLiteral(ip)) {
      errors.add('simple-ip-format');
    }
  }
  if (c.scene == SimpleScene.blockNet) {
    final net = c.sourceNet.trim();
    if (net.isEmpty) {
      errors.add('simple-net-required');
    } else if (!isCidr(net)) {
      errors.add('simple-net-format');
    }
  }

  final targetIp = c.targetIp.trim();
  final targetPort = c.targetPort.trim();
  if (c.scene == SimpleScene.forward) {
    if (targetIp.isEmpty) {
      errors.add('simple-target-ip-required');
    } else if (!isIpLiteral(targetIp)) {
      errors.add('simple-target-ip-format');
    }
    if (targetPort.isEmpty) {
      errors.add('simple-target-port-required');
    } else if (!_isSinglePort(targetPort)) {
      errors.add('simple-target-port-format');
    }
  }

  if (errors.isNotEmpty) {
    return SimplePlan(
      errors: _dedupe(errors),
      warnings: const <String>[],
      commands: const <String>[],
      extra: const <String>[],
      restore: const <String>[],
      view: const <String>[],
      remove: const <String>[],
      persist: const <String>[],
      fileName: _fileNameOf(c.scene),
    );
  }

  if (c.scene == SimpleScene.open) {
    rules.add(
      _mk(
        chain: 'INPUT',
        protocol: proto,
        dport: port,
        target: 'ACCEPT',
        comment: comment,
      ),
    );
    warnings.add('simple-open-established');
    if (port.split(RegExp(r'[:,]')).contains('22')) {
      warnings.add('simple-open-ssh');
    }
  } else if (c.scene == SimpleScene.blockIp) {
    rules.add(
      _mk(
        chain: 'INPUT',
        source: c.sourceIp.trim(),
        target: 'DROP',
        comment: comment,
      ),
    );
    warnings.addAll(['simple-block-existing', 'simple-block-inbound']);
  } else if (c.scene == SimpleScene.blockNet) {
    rules.add(
      _mk(
        chain: 'INPUT',
        source: c.sourceNet.trim(),
        target: 'DROP',
        comment: comment,
      ),
    );
    warnings.addAll(['simple-block-existing', 'simple-block-inbound']);
  } else {
    final outIface = c.outIface.trim();
    final dest = _isIpv6(targetIp)
        ? '[$targetIp]:$targetPort'
        : '$targetIp:$targetPort';
    rules.add(
      _mk(
        table: 'nat',
        chain: 'PREROUTING',
        protocol: proto,
        dport: port,
        target: 'DNAT',
        args: <String, String>{'toDestination': dest},
        comment: comment,
      ),
    );
    rules.add(
      _mk(
        chain: 'FORWARD',
        protocol: proto,
        destination: targetIp,
        dport: targetPort,
        target: 'ACCEPT',
        comment: comment,
      ),
    );
    rules.add(
      _mk(
        table: 'nat',
        chain: 'POSTROUTING',
        outIface: outIface,
        target: 'MASQUERADE',
      ),
    );
    if (outIface.isEmpty) {
      warnings.add('simple-forward-iface');
    }
    extra.addAll(<String>[
      'sysctl -w net.ipv4.ip_forward=1    # 开启内核转发',
      'echo "net.ipv4.ip_forward = 1" > /etc/sysctl.d/99-ip-forward.conf    # 开机自动生效',
      'sysctl -p /etc/sysctl.d/99-ip-forward.conf',
    ]);
  }

  final plans = rules.map(buildRulePlan).toList();
  final commands = <String>[
    for (final p in plans)
      if (p.command.isNotEmpty) p.command,
  ];
  final restore = <String>[
    for (final p in plans)
      if (p.restoreLine.isNotEmpty) p.restoreLine,
  ];
  final view = _dedupe(<String>[
    ...rules.map((r) => 'iptables -t ${r.table} -nL ${r.chain} --line-numbers'),
    'iptables -t ${rules.first.table} -nL -v',
  ]);
  final remove = rules
      .map((r) => buildIptablesCommand(cloneRuleConfig(r, op: IpOp.delete)))
      .toList();
  final persist = plans.first.persist;

  return SimplePlan(
    errors: const <String>[],
    warnings: _dedupe(<String>[
      ...warnings,
      ...plans.expand((p) => p.warnings),
    ]),
    commands: commands,
    extra: extra,
    restore: restore,
    view: view,
    remove: remove,
    persist: persist,
    fileName: _fileNameOf(c.scene),
  );
}

String buildSimpleScript(SimplePlan plan) {
  if (plan.commands.isEmpty) return '';
  final lines = <String>[
    '#!/bin/bash',
    '# iptables 简单配置脚本 (请用 root 执行)',
    'set -e',
    '',
    ...plan.commands,
  ];
  if (plan.extra.isNotEmpty) {
    lines.addAll(<String>['', '# ---- 附加系统指令 (内核转发) ----', ...plan.extra]);
  }
  lines.addAll(<String>[
    '',
    '# ---- 查看 ----',
    ...plan.view,
    '',
    '# ---- 删除 ----',
    ...plan.remove,
    '',
    '# ---- 保存 ----',
    ...plan.persist,
    '',
  ]);
  return lines.join('\n');
}
