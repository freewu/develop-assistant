// 防火墙规则生成: 按默认策略、SSH 限速与放行规则生成 iptables 或 nftables 脚本
enum FirewallBackend { iptables, nftables }

extension FirewallBackendX on FirewallBackend {
  String get label => this == FirewallBackend.iptables ? 'iptables' : 'nftables';
}

enum DefaultPolicy { drop, accept }

extension DefaultPolicyX on DefaultPolicy {
  String get value => this == DefaultPolicy.drop ? 'DROP' : 'ACCEPT';
}

enum RuleProtocol { tcp, udp, both, icmp, all }

extension RuleProtocolX on RuleProtocol {
  String get value => switch (this) {
    RuleProtocol.tcp => 'tcp',
    RuleProtocol.udp => 'udp',
    RuleProtocol.both => 'both',
    RuleProtocol.icmp => 'icmp',
    RuleProtocol.all => 'all',
  };
}

enum FirewallRiskLevel { high, medium, low }

class AllowRule {
  const AllowRule({
    required this.id,
    required this.port,
    required this.protocol,
    required this.source,
    required this.note,
  });

  final String id;
  final String port;
  final RuleProtocol protocol;
  final String source;
  final String note;

  AllowRule copyWith({
    String? port,
    RuleProtocol? protocol,
    String? source,
    String? note,
  }) => AllowRule(
    id: id,
    port: port ?? this.port,
    protocol: protocol ?? this.protocol,
    source: source ?? this.source,
    note: note ?? this.note,
  );
}

class FirewallConfig {
  const FirewallConfig({
    required this.backend,
    required this.defaultPolicy,
    required this.sshPort,
    required this.sshRateLimit,
    required this.sshRatePerMinute,
    required this.allowIcmp,
    required this.logDropped,
    required this.loopback,
    required this.established,
    required this.rules,
  });

  final FirewallBackend backend;
  final DefaultPolicy defaultPolicy;
  final String sshPort;
  final bool sshRateLimit;
  final double sshRatePerMinute;
  final bool allowIcmp;
  final bool logDropped;
  final bool loopback;
  final bool established;
  final List<AllowRule> rules;

  FirewallConfig copyWith({
    FirewallBackend? backend,
    DefaultPolicy? defaultPolicy,
    String? sshPort,
    bool? sshRateLimit,
    double? sshRatePerMinute,
    bool? allowIcmp,
    bool? logDropped,
    bool? loopback,
    bool? established,
    List<AllowRule>? rules,
  }) => FirewallConfig(
    backend: backend ?? this.backend,
    defaultPolicy: defaultPolicy ?? this.defaultPolicy,
    sshPort: sshPort ?? this.sshPort,
    sshRateLimit: sshRateLimit ?? this.sshRateLimit,
    sshRatePerMinute: sshRatePerMinute ?? this.sshRatePerMinute,
    allowIcmp: allowIcmp ?? this.allowIcmp,
    logDropped: logDropped ?? this.logDropped,
    loopback: loopback ?? this.loopback,
    established: established ?? this.established,
    rules: rules ?? this.rules,
  );
}

class FirewallRisk {
  const FirewallRisk(this.level, this.text);

  final FirewallRiskLevel level;
  final String text;
}

class FirewallPreset {
  const FirewallPreset({
    required this.key,
    required this.label,
    required this.desc,
    required this.patch,
  });

  final String key;
  final String label;
  final String desc;
  final FirewallPatch patch;
}

class FirewallPatch {
  const FirewallPatch({
    this.defaultPolicy,
    this.sshPort,
    this.sshRateLimit,
    this.sshRatePerMinute,
    this.allowIcmp,
    this.logDropped,
    this.rules,
  });

  final DefaultPolicy? defaultPolicy;
  final String? sshPort;
  final bool? sshRateLimit;
  final double? sshRatePerMinute;
  final bool? allowIcmp;
  final bool? logDropped;
  final List<AllowRule>? rules;
}

int _ruleSeq = 0;

String nextRuleId() {
  _ruleSeq += 1;
  return 'rule-$_ruleSeq';
}

const Map<RuleProtocol, String> kProtocolLabels = <RuleProtocol, String>{
  RuleProtocol.tcp: 'TCP',
  RuleProtocol.udp: 'UDP',
  RuleProtocol.both: 'TCP + UDP',
  RuleProtocol.icmp: 'ICMP',
  RuleProtocol.all: '全部协议',
};

const FirewallConfig kDefaultFwConfig = FirewallConfig(
  backend: FirewallBackend.iptables,
  defaultPolicy: DefaultPolicy.drop,
  sshPort: '22',
  sshRateLimit: true,
  sshRatePerMinute: 10,
  allowIcmp: true,
  logDropped: true,
  loopback: true,
  established: true,
  rules: <AllowRule>[
    AllowRule(
      id: 'rule-http',
      port: '80',
      protocol: RuleProtocol.tcp,
      source: '',
      note: 'HTTP',
    ),
    AllowRule(
      id: 'rule-https',
      port: '443',
      protocol: RuleProtocol.tcp,
      source: '',
      note: 'HTTPS',
    ),
  ],
);

const List<FirewallPreset> kFirewallPresets = <FirewallPreset>[
  FirewallPreset(
    key: 'web',
    label: '基础 Web 服务器',
    desc: 'DROP 默认策略，放行 SSH + HTTP/HTTPS，开启 SSH 限速与丢弃日志',
    patch: FirewallPatch(
      defaultPolicy: DefaultPolicy.drop,
      sshPort: '22',
      sshRateLimit: true,
      sshRatePerMinute: 10,
      allowIcmp: true,
      logDropped: true,
      rules: <AllowRule>[
        AllowRule(
          id: 'rule-http',
          port: '80',
          protocol: RuleProtocol.tcp,
          source: '',
          note: 'HTTP',
        ),
        AllowRule(
          id: 'rule-https',
          port: '443',
          protocol: RuleProtocol.tcp,
          source: '',
          note: 'HTTPS',
        ),
      ],
    ),
  ),
  FirewallPreset(
    key: 'db',
    label: '数据库服务器（仅内网访问）',
    desc: 'SSH + 3306 仅放行内网网段，不开 ICMP',
    patch: FirewallPatch(
      defaultPolicy: DefaultPolicy.drop,
      sshPort: '22',
      sshRateLimit: true,
      sshRatePerMinute: 5,
      allowIcmp: false,
      logDropped: true,
      rules: <AllowRule>[
        AllowRule(
          id: 'rule-mysql',
          port: '3306',
          protocol: RuleProtocol.tcp,
          source: '10.0.0.0/8',
          note: 'MySQL 仅内网',
        ),
      ],
    ),
  ),
  FirewallPreset(
    key: 'ssh-only',
    label: '仅 SSH 管理',
    desc: '最小暴露面：只放行 SSH 与回环，开启限速',
    patch: FirewallPatch(
      defaultPolicy: DefaultPolicy.drop,
      sshPort: '22',
      sshRateLimit: true,
      sshRatePerMinute: 10,
      allowIcmp: false,
      logDropped: true,
      rules: <AllowRule>[],
    ),
  ),
  FirewallPreset(
    key: 'open',
    label: '宽松策略（不建议生产使用）',
    desc: '默认 ACCEPT、关闭 SSH 限速，用于对比或临时排障',
    patch: FirewallPatch(
      defaultPolicy: DefaultPolicy.accept,
      sshPort: '22',
      sshRateLimit: false,
      sshRatePerMinute: 10,
      allowIcmp: true,
      logDropped: false,
      rules: <AllowRule>[],
    ),
  ),
];

FirewallConfig applyFirewallPreset(FirewallPreset p, FirewallBackend backend) {
  final patch = p.patch;
  return kDefaultFwConfig.copyWith(
    backend: backend,
    defaultPolicy: patch.defaultPolicy,
    sshPort: patch.sshPort,
    sshRateLimit: patch.sshRateLimit,
    sshRatePerMinute: patch.sshRatePerMinute,
    allowIcmp: patch.allowIcmp,
    logDropped: patch.logDropped,
    rules: patch.rules,
  );
}

final RegExp _ipv4Re = RegExp(r'^(\d{1,3}\.){3}\d{1,3}(/\d{1,2})?$');
final RegExp _ipv6Re = RegExp(r'^[0-9a-fA-F:]+(/\d{1,3})?$');

({bool valid, List<String> ports}) _parsePorts(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return (valid: false, ports: const <String>[]);
  if (RegExp(r'[^0-9,\-\s]').hasMatch(text)) {
    return (valid: false, ports: const <String>[]);
  }
  final parts = text
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (parts.isEmpty) return (valid: false, ports: const <String>[]);
  final ports = <String>[];
  for (final p in parts) {
    if (p.contains('-')) {
      final seg = p.split('-');
      if (seg.length != 2 ||
          !RegExp(r'^\d+$').hasMatch(seg[0]) ||
          !RegExp(r'^\d+$').hasMatch(seg[1])) {
        return (valid: false, ports: const <String>[]);
      }
      final start = int.parse(seg[0]);
      final end = int.parse(seg[1]);
      if (start < 1 || end > 65535 || start >= end) {
        return (valid: false, ports: const <String>[]);
      }
      ports.add('$start-$end');
    } else {
      if (!RegExp(r'^\d+$').hasMatch(p)) {
        return (valid: false, ports: const <String>[]);
      }
      final n = int.parse(p);
      if (n < 1 || n > 65535) {
        return (valid: false, ports: const <String>[]);
      }
      ports.add('$n');
    }
  }
  return (valid: true, ports: ports);
}

bool isValidSource(String raw) {
  final s = raw.trim();
  if (s.isEmpty || s == 'any') return true;
  if (_ipv4Re.hasMatch(s)) {
    if (s.contains('/')) {
      final seg = s.split('/');
      final bits = int.tryParse(seg[1]) ?? -1;
      if (bits < 0 || bits > 32) return false;
      return seg[0]
          .split('.')
          .every((o) => (int.tryParse(o) ?? -1) >= 0 && (int.tryParse(o) ?? 999) <= 255);
    }
    return s.split('.').every(
      (o) => (int.tryParse(o) ?? -1) >= 0 && (int.tryParse(o) ?? 999) <= 255,
    );
  }
  return _ipv6Re.hasMatch(s) && s.contains(':');
}

List<String> validateFirewall(FirewallConfig cfg) {
  final errors = <String>[];
  final ssh = int.tryParse(cfg.sshPort.trim()) ?? -1;
  if (!RegExp(r'^\d+$').hasMatch(cfg.sshPort.trim()) || ssh < 1 || ssh > 65535) {
    errors.add('SSH 端口必须是 1-65535 的整数');
  }
  if (cfg.sshRateLimit &&
      (!(cfg.sshRatePerMinute >= 1) || cfg.sshRatePerMinute > 600)) {
    errors.add('SSH 限速需在 1-600 次/分钟之间');
  }
  for (var i = 0; i < cfg.rules.length; i++) {
    final r = cfg.rules[i];
    final label = '第 {i} 条规则';
    if (r.protocol == RuleProtocol.tcp ||
        r.protocol == RuleProtocol.udp ||
        r.protocol == RuleProtocol.both) {
      if (!_parsePorts(r.port).valid) {
        errors.add('$label端口格式无效（需 1-65535，可用逗号分隔或 start-end 范围）'.replaceAll('{i}', '${i + 1}'));
      }
    }
    if (!isValidSource(r.source)) {
      errors.add('$label来源地址格式无效（留空或 any 表示任意来源，支持 IP / CIDR）'.replaceAll('{i}', '${i + 1}'));
    }
    if (r.note.contains('\n')) {
      errors.add('$label备注不能包含换行'.replaceAll('{i}', '${i + 1}'));
    }
  }
  return errors;
}

String _normalizedSource(String source) {
  final s = source.trim();
  if (s.isEmpty || s == 'any') return '';
  return s;
}

String _withPorts(List<String> ports, bool tcp) {
  if (ports.length == 1) {
    final p = ports[0];
    if (tcp) {
      return p.contains('-') ? '--dport ${p.replaceAll('-', ':')}' : '--dport $p';
    }
    return '--dport ${p.replaceAll('-', ':')}';
  }
  final joined = ports.map((p) => p.replaceAll('-', ':')).join(',');
  return '-m multiport --dports $joined';
}

String buildFirewallScript(FirewallConfig cfg) {
  if (cfg.backend == FirewallBackend.nftables) return _buildNftables(cfg);
  return _buildIptables(cfg);
}

String _buildIptables(FirewallConfig cfg) {
  final lines = <String>[];
  final ssh = cfg.sshPort.trim().isEmpty ? '22' : cfg.sshPort.trim();
  final policy = cfg.defaultPolicy.value;
  lines.add('#!/usr/bin/env bash');
  lines.add('set -euo pipefail');
  lines.add('# iptables 防火墙规则（请用 sudo 执行）');
  lines.add(
    '# 默认策略: $policy · SSH 端口: $ssh${cfg.sshRateLimit ? '（限速 ${cfg.sshRatePerMinute.round()} 次/分钟）' : ''}',
  );
  lines.add('# 注意: 执行前确保当前会话可通过控制台访问，避免误断 SSH');
  lines.add('');
  lines.add('# 清空现有规则');
  lines.add('iptables -F');
  lines.add('iptables -X');
  lines.add('iptables -Z');
  lines.add('');
  lines.add('# 默认策略');
  lines.add('iptables -P INPUT $policy');
  lines.add('iptables -P FORWARD DROP');
  lines.add('iptables -P OUTPUT ACCEPT');
  lines.add('');
  if (cfg.loopback) {
    lines.add('# 放行回环流量');
    lines.add('iptables -A INPUT -i lo -j ACCEPT');
    lines.add('');
  }
  if (cfg.established) {
    lines.add('# 放行已建立连接');
    lines.add('iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT');
    lines.add('');
  }
  lines.add('# SSH');
  if (cfg.sshRateLimit) {
    lines.add('# SSH 防爆破: 单 IP 每 60 秒最多 ${cfg.sshRatePerMinute.round()} 次新连接');
    lines.add(
      'iptables -A INPUT -p tcp --dport $ssh -m conntrack --ctstate NEW -m recent --set --name SSH',
    );
    lines.add(
      'iptables -A INPUT -p tcp --dport $ssh -m conntrack --ctstate NEW -m recent --update --seconds 60 --hitcount ${cfg.sshRatePerMinute.round()} --name SSH -j DROP',
    );
  }
  lines.add('iptables -A INPUT -p tcp --dport $ssh -j ACCEPT');
  lines.add('');
  if (cfg.allowIcmp) {
    lines.add('# 允许 ICMP（ping）');
    lines.add('iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT');
    lines.add('');
  }
  if (cfg.rules.isNotEmpty) {
    lines.add('# 放行规则');
    for (final r in cfg.rules) {
      final note = r.note.trim().replaceAll('\n', ' ');
      if (note.isNotEmpty) lines.add('# $note');
      final src = _normalizedSource(r.source);
      final srcFlag = src.isNotEmpty ? '-s $src ' : '';
      if (r.protocol == RuleProtocol.icmp) {
        lines.add('iptables -A INPUT $srcFlag-p icmp -j ACCEPT');
        continue;
      }
      if (r.protocol == RuleProtocol.all) {
        lines.add('iptables -A INPUT $srcFlag-j ACCEPT');
        continue;
      }
      final parsed = _parsePorts(r.port);
      final ports = parsed.valid ? parsed.ports : const <String>[];
      if (r.protocol == RuleProtocol.tcp || r.protocol == RuleProtocol.both) {
        lines.add(
          'iptables -A INPUT $srcFlag-p tcp ${_withPorts(ports, true)} -j ACCEPT',
        );
      }
      if (r.protocol == RuleProtocol.udp || r.protocol == RuleProtocol.both) {
        lines.add(
          'iptables -A INPUT $srcFlag-p udp ${_withPorts(ports, false)} -j ACCEPT',
        );
      }
    }
    lines.add('');
  }
  if (cfg.defaultPolicy == DefaultPolicy.drop) {
    lines.add('# 默认拒绝（可选记录被丢弃的包）');
    if (cfg.logDropped) {
      lines.add('iptables -A INPUT -j LOG --log-prefix "IPT-DROP: " --log-level 4');
    }
    lines.add('iptables -A INPUT -j DROP');
    lines.add('');
  } else {
    lines.add('# 默认策略为 ACCEPT: 未匹配流量将被放行，不做丢弃处理');
    lines.add('');
  }
  lines.add('# 查看生效规则');
  lines.add('iptables -L -n -v --line-numbers');
  return lines.join('\n');
}

String _nftPorts(List<String> ports) {
  if (ports.length == 1) return ports[0];
  return '{ ${ports.join(', ')} }';
}

String _buildNftables(FirewallConfig cfg) {
  final lines = <String>[];
  final ssh = cfg.sshPort.trim().isEmpty ? '22' : cfg.sshPort.trim();
  final policy = cfg.defaultPolicy.value.toLowerCase();
  lines.add('#!/usr/sbin/nft -f');
  lines.add('# nftables 防火墙规则（请用 sudo nft -f ruleset.nft 加载）');
  lines.add(
    '# 默认策略: ${cfg.defaultPolicy.value} · SSH 端口: $ssh${cfg.sshRateLimit ? '（限速 ${cfg.sshRatePerMinute.round()} 次/分钟）' : ''}',
  );
  lines.add('# 注意: 加载前先确认当前会话有控制台兜底，避免误断 SSH');
  lines.add('');
  lines.add('flush ruleset');
  lines.add('');
  lines.add('table inet filter {');
  lines.add('  chain input {');
  lines.add('    type filter hook input priority 0; policy $policy;');
  if (cfg.loopback) lines.add('    iif "lo" accept');
  if (cfg.established) lines.add('    ct state established,related accept');
  if (cfg.sshRateLimit) {
    lines.add(
      '    # SSH 防爆破: 单 IP 每分钟新连接超过 ${cfg.sshRatePerMinute.round()} 次则丢弃',
    );
    lines.add(
      '    tcp dport $ssh ct state new meter ssh_ratelimit { ip saddr limit rate over ${cfg.sshRatePerMinute.round()}/minute } drop',
    );
  }
  lines.add('    tcp dport $ssh accept');
  if (cfg.allowIcmp) {
    lines.add('    # 允许 ICMP（ping）');
    lines.add('    ip protocol icmp accept');
    lines.add('    ip6 nexthdr icmpv6 accept');
  }
  if (cfg.rules.isNotEmpty) {
    lines.add('    # 放行规则');
    for (final r in cfg.rules) {
      final note = r.note.trim().replaceAll('\n', ' ');
      if (note.isNotEmpty) lines.add('    # $note');
      final src = _normalizedSource(r.source);
      final srcPref = src.isNotEmpty ? 'ip saddr $src ' : '';
      if (r.protocol == RuleProtocol.icmp) {
        lines.add('    ${srcPref}ip protocol icmp accept');
        continue;
      }
      if (r.protocol == RuleProtocol.all) {
        lines.add('    ${srcPref}accept');
        continue;
      }
      final parsed = _parsePorts(r.port);
      final ports = parsed.valid ? parsed.ports : const <String>[];
      if (r.protocol == RuleProtocol.tcp || r.protocol == RuleProtocol.both) {
        lines.add('    ${srcPref}tcp dport ${_nftPorts(ports)} accept');
      }
      if (r.protocol == RuleProtocol.udp || r.protocol == RuleProtocol.both) {
        lines.add('    ${srcPref}udp dport ${_nftPorts(ports)} accept');
      }
    }
  }
  if (policy == 'drop') {
    if (cfg.logDropped) {
      lines.add('    # 记录并丢弃未匹配流量');
      lines.add('    counter log prefix "NFT-DROP: " drop');
    }
  } else {
    lines.add('    # 默认策略为 ACCEPT: 未匹配流量将被放行');
  }
  lines.add('  }');
  lines.add('');
  lines.add('  chain forward {');
  lines.add('    type filter hook forward priority 0; policy drop;');
  lines.add('  }');
  lines.add('');
  lines.add('  chain output {');
  lines.add('    type filter hook output priority 0; policy accept;');
  lines.add('  }');
  lines.add('}');
  return lines.join('\n');
}

String buildPersistenceCommands(FirewallBackend backend) {
  if (backend == FirewallBackend.nftables) {
    return const <String>[
      '# 1. 语法检查（不会立即生效）',
      'sudo nft -c -f ruleset.nft',
      '# 2. 备份当前规则并加载',
      'sudo nft list ruleset | sudo tee /etc/nftables.conf.bak > /dev/null',
      'sudo nft -f ruleset.nft',
      'sudo nft list ruleset',
      '# 3. 写入开机持久化',
      'sudo cp ruleset.nft /etc/nftables.conf',
      'sudo systemctl enable --now nftables',
    ].join('\n');
  }
  return const <String>[
    '# 1. 备份当前规则',
    'sudo iptables-save | sudo tee /root/iptables.rules.bak > /dev/null',
    '# 2. 执行规则脚本（先确保不会断开当前 SSH）',
    'sudo bash firewall.sh',
    '# 3. 查看生效规则',
    'sudo iptables -L -n -v --line-numbers',
    '# 4. 持久化（按发行版选择其一）',
    '# Debian/Ubuntu: sudo apt-get install -y iptables-persistent && sudo netfilter-persistent save',
    '# RHEL/CentOS:   sudo dnf install -y iptables-services && sudo service iptables save',
    '# 通用导出:      sudo iptables-save | sudo tee /etc/iptables/rules.v4',
  ].join('\n');
}

List<FirewallRisk> checkFirewallRisks(FirewallConfig cfg) {
  final risks = <FirewallRisk>[];
  if (cfg.defaultPolicy == DefaultPolicy.accept) {
    risks.add(const FirewallRisk(
      FirewallRiskLevel.high,
      '默认策略为 ACCEPT：未匹配流量全部放行，防火墙几乎不起拦截作用',
    ));
  }
  if (!cfg.sshRateLimit) {
    risks.add(const FirewallRisk(
      FirewallRiskLevel.medium,
      '未开启 SSH 限速：SSH 端口暴露时更容易被暴力破解',
    ));
  }
  if (cfg.sshRateLimit && cfg.sshRatePerMinute > 30) {
    risks.add(const FirewallRisk(
      FirewallRiskLevel.low,
      'SSH 限速阈值较宽松，防爆破效果有限',
    ));
  }
  if (cfg.defaultPolicy == DefaultPolicy.drop && !cfg.logDropped) {
    risks.add(const FirewallRisk(
      FirewallRiskLevel.low,
      '未开启丢弃包日志，排障时看不到被拦截的流量',
    ));
  }
  if (!cfg.loopback) {
    risks.add(const FirewallRisk(
      FirewallRiskLevel.medium,
      '未放行回环流量可能导致本机服务访问 127.0.0.1 失败',
    ));
  }
  if (!cfg.established) {
    risks.add(const FirewallRisk(
      FirewallRiskLevel.medium,
      '未放行已建立连接可能导致响应包被拦截、业务异常',
    ));
  }
  for (final r in cfg.rules) {
    final src = _normalizedSource(r.source);
    final openToAll = src.isEmpty || src == '0.0.0.0/0' || src == '::/0';
    if (openToAll && r.protocol == RuleProtocol.all) {
      final name = r.note.isNotEmpty
          ? r.note
          : (r.port.isNotEmpty ? r.port : '全部协议');
      risks.add(FirewallRisk(
        FirewallRiskLevel.high,
        '放行规则「$name」允许任意来源的全部协议，等于开放所有端口',
      ));
    } else if (openToAll &&
        (r.port == '22' || r.port == cfg.sshPort.trim())) {
      risks.add(const FirewallRisk(
        FirewallRiskLevel.low,
        '放行规则中包含 SSH 端口且对任意来源开放，建议限制来源网段',
      ));
    } else if (openToAll &&
        r.protocol == RuleProtocol.tcp &&
        r.port.contains('3306')) {
      risks.add(const FirewallRisk(
        FirewallRiskLevel.medium,
        '数据库端口 3306 对任意来源开放，建议限制为内网网段',
      ));
    }
  }
  if (cfg.rules.isEmpty) {
    risks.add(const FirewallRisk(
      FirewallRiskLevel.low,
      '除 SSH 外未配置其他放行规则，请确认业务端口是否需要放行',
    ));
  }
  if (cfg.defaultPolicy == DefaultPolicy.drop && !cfg.allowIcmp) {
    risks.add(const FirewallRisk(
      FirewallRiskLevel.low,
      '未允许 ICMP：ping 不可达可能影响网络连通性排查',
    ));
  }
  return risks;
}

FirewallRiskLevel overallFirewallRisk(List<FirewallRisk> risks) {
  if (risks.any((r) => r.level == FirewallRiskLevel.high)) {
    return FirewallRiskLevel.high;
  }
  if (risks.any((r) => r.level == FirewallRiskLevel.medium)) {
    return FirewallRiskLevel.medium;
  }
  return FirewallRiskLevel.low;
}

const Map<FirewallRiskLevel, String> kFwRiskLabel = <FirewallRiskLevel, String>{
  FirewallRiskLevel.high: '高',
  FirewallRiskLevel.medium: '中',
  FirewallRiskLevel.low: '低',
};
