// fail2ban 配置生成: 按 Jail 与封禁策略生成 jail.local, 附风险检查、验证与解封命令
enum BreakTimeUnit { s, m, h, d, w }

extension BreakTimeUnitX on BreakTimeUnit {
  String get value => switch (this) {
    BreakTimeUnit.s => 's',
    BreakTimeUnit.m => 'm',
    BreakTimeUnit.h => 'h',
    BreakTimeUnit.d => 'd',
    BreakTimeUnit.w => 'w',
  };

  String get localizedKey => switch (this) {
    BreakTimeUnit.s => '秒',
    BreakTimeUnit.m => '分钟',
    BreakTimeUnit.h => '小时',
    BreakTimeUnit.d => '天',
    BreakTimeUnit.w => '周',
  };
}

enum BanAction {
  iptablesMultiport,
  nftablesMultiport,
  firewallcmdRichRules,
  ufw,
}

extension BanActionX on BanAction {
  String get value => switch (this) {
    BanAction.iptablesMultiport => 'iptables-multiport',
    BanAction.nftablesMultiport => 'nftables-multiport',
    BanAction.firewallcmdRichRules => 'firewallcmd-rich-rules',
    BanAction.ufw => 'ufw',
  };
}

enum SshLogPreset { debian, rhel, systemd }

enum F2bRiskLevel { high, medium, low }

class F2bJails {
  const F2bJails({
    required this.sshd,
    required this.nginxHttpAuth,
    required this.nginxLimitReq,
    required this.nginxBotsearch,
  });

  final bool sshd;
  final bool nginxHttpAuth;
  final bool nginxLimitReq;
  final bool nginxBotsearch;

  F2bJails copyWith({
    bool? sshd,
    bool? nginxHttpAuth,
    bool? nginxLimitReq,
    bool? nginxBotsearch,
  }) => F2bJails(
    sshd: sshd ?? this.sshd,
    nginxHttpAuth: nginxHttpAuth ?? this.nginxHttpAuth,
    nginxLimitReq: nginxLimitReq ?? this.nginxLimitReq,
    nginxBotsearch: nginxBotsearch ?? this.nginxBotsearch,
  );
}

class Fail2banConfig {
  const Fail2banConfig({
    required this.ignoreip,
    required this.bantimeValue,
    required this.bantimeUnit,
    required this.findtimeValue,
    required this.findtimeUnit,
    required this.maxretry,
    required this.banaction,
    required this.increment,
    required this.sshLogPreset,
    required this.sshPort,
    required this.webPort,
    required this.jails,
    required this.customJails,
  });

  final String ignoreip;
  final double bantimeValue;
  final BreakTimeUnit bantimeUnit;
  final double findtimeValue;
  final BreakTimeUnit findtimeUnit;
  final double maxretry;
  final BanAction banaction;
  final bool increment;
  final SshLogPreset sshLogPreset;
  final String sshPort;
  final String webPort;
  final F2bJails jails;
  final String customJails;

  Fail2banConfig copyWith({
    String? ignoreip,
    double? bantimeValue,
    BreakTimeUnit? bantimeUnit,
    double? findtimeValue,
    BreakTimeUnit? findtimeUnit,
    double? maxretry,
    BanAction? banaction,
    bool? increment,
    SshLogPreset? sshLogPreset,
    String? sshPort,
    String? webPort,
    F2bJails? jails,
    String? customJails,
  }) => Fail2banConfig(
    ignoreip: ignoreip ?? this.ignoreip,
    bantimeValue: bantimeValue ?? this.bantimeValue,
    bantimeUnit: bantimeUnit ?? this.bantimeUnit,
    findtimeValue: findtimeValue ?? this.findtimeValue,
    findtimeUnit: findtimeUnit ?? this.findtimeUnit,
    maxretry: maxretry ?? this.maxretry,
    banaction: banaction ?? this.banaction,
    increment: increment ?? this.increment,
    sshLogPreset: sshLogPreset ?? this.sshLogPreset,
    sshPort: sshPort ?? this.sshPort,
    webPort: webPort ?? this.webPort,
    jails: jails ?? this.jails,
    customJails: customJails ?? this.customJails,
  );
}

class RiskItem {
  const RiskItem(this.level, this.text);

  final F2bRiskLevel level;
  final String text;
}

class JailDef {
  const JailDef({
    required this.key,
    required this.label,
    required this.configSection,
    required this.desc,
    required this.logPath,
    required this.behavior,
    required this.note,
    required this.scene,
  });

  final String key;
  final String label;
  final String configSection;
  final String desc;
  final String logPath;
  final String behavior;
  final String note;
  final String scene;
}

class Fail2banPreset {
  const Fail2banPreset({
    required this.key,
    required this.label,
    required this.desc,
    required this.patch,
  });

  final String key;
  final String label;
  final String desc;
  final F2bPatch patch;
}

class F2bPatch {
  const F2bPatch({
    this.bantimeValue,
    this.bantimeUnit,
    this.findtimeValue,
    this.findtimeUnit,
    this.maxretry,
    this.banaction,
    this.increment,
    this.sshLogPreset,
    this.sshPort,
    this.webPort,
    this.jails,
  });

  final double? bantimeValue;
  final BreakTimeUnit? bantimeUnit;
  final double? findtimeValue;
  final BreakTimeUnit? findtimeUnit;
  final double? maxretry;
  final BanAction? banaction;
  final bool? increment;
  final SshLogPreset? sshLogPreset;
  final String? sshPort;
  final String? webPort;
  final F2bJails? jails;
}

const List<JailDef> kJails = <JailDef>[
  JailDef(
    key: 'sshd',
    label: 'SSH 防爆破',
    configSection: 'sshd',
    desc: '监控 SSH 认证失败日志，多次失败后封禁来源 IP（推荐开启）',
    logPath: '/var/log/auth.log 或 /var/log/secure',
    behavior: 'SSH 密码/密钥认证失败',
    note: 'Debian/Ubuntu 与 RHEL 系日志路径不同；修改 SSH 端口需同步配置 port',
    scene: 'SSH 防爆破（推荐）',
  ),
  JailDef(
    key: 'nginxHttpAuth',
    label: 'Nginx HTTP 认证失败',
    configSection: 'nginx-http-auth',
    desc: '检测 Basic Auth 多次失败，读取 /var/log/nginx/error.log',
    logPath: '/var/log/nginx/error.log',
    behavior: 'HTTP Basic 认证失败',
    note: '仅对开启 auth_basic 的站点生效',
    scene: 'SSH + Nginx 全防护',
  ),
  JailDef(
    key: 'nginxLimitReq',
    label: 'Nginx 限流触发',
    configSection: 'nginx-limit-req',
    desc: '封禁频繁触发 limit_req 的 IP，需要 Nginx 配置限流并记录日志',
    logPath: '/var/log/nginx/error.log',
    behavior: '触发 Nginx limit_req 限流',
    note: '需配置 limit_req 并记录限流日志，且 fail2ban 含该 filter',
    scene: 'SSH + Nginx 全防护',
  ),
  JailDef(
    key: 'nginxBotsearch',
    label: 'Nginx 恶意扫描',
    configSection: 'nginx-botsearch',
    desc: '识别常见敏感路径扫描与恶意请求，读取 /var/log/nginx/access.log',
    logPath: '/var/log/nginx/access.log',
    behavior: '敏感路径扫描、恶意探测',
    note: '依赖默认访问日志格式与内置 filter 规则',
    scene: 'SSH + Nginx 全防护',
  ),
];

class BanActionInfo {
  const BanActionInfo(this.value, this.desc);

  final BanAction value;
  final String desc;
}

const List<BanActionInfo> kBanActions = <BanActionInfo>[
  BanActionInfo(BanAction.iptablesMultiport, '传统 iptables 环境，最通用'),
  BanActionInfo(BanAction.nftablesMultiport, '系统使用 nftables 防火墙'),
  BanActionInfo(BanAction.firewallcmdRichRules, 'RHEL/CentOS 使用 firewalld'),
  BanActionInfo(BanAction.ufw, 'Ubuntu/Debian 使用 ufw（需 action.d/ufw.conf 存在）'),
];

class SshLogPresetInfo {
  const SshLogPresetInfo(this.value, this.label, this.logPath);

  final SshLogPreset value;
  final String label;
  final String logPath;
}

const List<SshLogPresetInfo> kSshLogPresets = <SshLogPresetInfo>[
  SshLogPresetInfo(
    SshLogPreset.debian,
    'Debian / Ubuntu（/var/log/auth.log）',
    '/var/log/auth.log',
  ),
  SshLogPresetInfo(
    SshLogPreset.rhel,
    'RHEL / CentOS / Rocky（/var/log/secure）',
    '/var/log/secure',
  ),
  SshLogPresetInfo(
    SshLogPreset.systemd,
    'systemd journal（无日志文件，backend=systemd）',
    '',
  ),
];

const Fail2banConfig kDefaultF2bConfig = Fail2banConfig(
  ignoreip: '127.0.0.1/8 ::1',
  bantimeValue: 1,
  bantimeUnit: BreakTimeUnit.h,
  findtimeValue: 10,
  findtimeUnit: BreakTimeUnit.m,
  maxretry: 5,
  banaction: BanAction.iptablesMultiport,
  increment: false,
  sshLogPreset: SshLogPreset.debian,
  sshPort: 'ssh',
  webPort: 'http,https',
  jails: F2bJails(
    sshd: true,
    nginxHttpAuth: false,
    nginxLimitReq: false,
    nginxBotsearch: false,
  ),
  customJails: '',
);

const List<Fail2banPreset> kF2bPresets = <Fail2banPreset>[
  Fail2banPreset(
    key: 'ssh',
    label: 'SSH 防爆破（推荐）',
    desc: '只开 sshd，1 小时封禁 / 10 分钟窗口 / 5 次失败',
    patch: F2bPatch(
      bantimeValue: 1,
      bantimeUnit: BreakTimeUnit.h,
      findtimeValue: 10,
      findtimeUnit: BreakTimeUnit.m,
      maxretry: 5,
      banaction: BanAction.iptablesMultiport,
      increment: true,
      sshPort: 'ssh',
      jails: F2bJails(
        sshd: true,
        nginxHttpAuth: false,
        nginxLimitReq: false,
        nginxBotsearch: false,
      ),
    ),
  ),
  Fail2banPreset(
    key: 'ssh-nginx',
    label: 'SSH + Nginx 全防护',
    desc: 'sshd + Nginx HTTP 认证 / 限流 / 恶意扫描',
    patch: F2bPatch(
      bantimeValue: 2,
      bantimeUnit: BreakTimeUnit.h,
      findtimeValue: 10,
      findtimeUnit: BreakTimeUnit.m,
      maxretry: 5,
      banaction: BanAction.iptablesMultiport,
      increment: true,
      sshPort: 'ssh',
      webPort: 'http,https',
      jails: F2bJails(
        sshd: true,
        nginxHttpAuth: true,
        nginxLimitReq: true,
        nginxBotsearch: true,
      ),
    ),
  ),
  Fail2banPreset(
    key: 'centos',
    label: 'CentOS + firewalld',
    desc: 'RHEL 系日志路径与 firewallcmd-rich-rules',
    patch: F2bPatch(
      bantimeValue: 1,
      bantimeUnit: BreakTimeUnit.h,
      findtimeValue: 10,
      findtimeUnit: BreakTimeUnit.m,
      maxretry: 5,
      banaction: BanAction.firewallcmdRichRules,
      increment: false,
      sshLogPreset: SshLogPreset.rhel,
      sshPort: 'ssh',
      jails: F2bJails(
        sshd: true,
        nginxHttpAuth: false,
        nginxLimitReq: false,
        nginxBotsearch: false,
      ),
    ),
  ),
  Fail2banPreset(
    key: 'strict',
    label: '严格模式（长封禁+累进）',
    desc: '1 天封禁 / 5 分钟窗口 / 3 次失败 / 累进封禁',
    patch: F2bPatch(
      bantimeValue: 1,
      bantimeUnit: BreakTimeUnit.d,
      findtimeValue: 5,
      findtimeUnit: BreakTimeUnit.m,
      maxretry: 3,
      banaction: BanAction.iptablesMultiport,
      increment: true,
      sshPort: 'ssh',
      webPort: 'http,https',
      jails: F2bJails(
        sshd: true,
        nginxHttpAuth: true,
        nginxLimitReq: true,
        nginxBotsearch: true,
      ),
    ),
  ),
];

Fail2banConfig applyF2bPreset(Fail2banPreset p) {
  final patch = p.patch;
  return kDefaultF2bConfig.copyWith(
    bantimeValue: patch.bantimeValue,
    bantimeUnit: patch.bantimeUnit,
    findtimeValue: patch.findtimeValue,
    findtimeUnit: patch.findtimeUnit,
    maxretry: patch.maxretry,
    banaction: patch.banaction,
    increment: patch.increment,
    sshLogPreset: patch.sshLogPreset,
    sshPort: patch.sshPort,
    webPort: patch.webPort,
    jails: patch.jails,
  );
}

const Map<BreakTimeUnit, int> _unitSeconds = <BreakTimeUnit, int>{
  BreakTimeUnit.s: 1,
  BreakTimeUnit.m: 60,
  BreakTimeUnit.h: 3600,
  BreakTimeUnit.d: 86400,
  BreakTimeUnit.w: 604800,
};

double toSeconds(double value, BreakTimeUnit unit) {
  final v = value < 0 ? 0.0 : value;
  return v * _unitSeconds[unit]!;
}

/// 规范化为 fail2ban 支持的时间写法（秒数不带后缀，其余取最大整除单位）。
String formatDuration(double seconds) {
  final s = seconds < 0 ? 0 : seconds.round();
  if (s == 0) return '0';
  if (s % 604800 == 0) return '${s ~/ 604800}w';
  if (s % 86400 == 0) return '${s ~/ 86400}d';
  if (s % 3600 == 0) return '${s ~/ 3600}h';
  if (s % 60 == 0) return '${s ~/ 60}m';
  return '$s';
}

String sshLogPath(SshLogPreset preset) =>
    kSshLogPresets.firstWhere((p) => p.value == preset).logPath;

/// 解析自定义 Jail（每行一个名称）。
List<String> parseCustomJails(String text) {
  final seen = <String>{};
  final out = <String>[];
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final name = raw.trim();
    if (name.isEmpty || name.startsWith('#')) continue;
    if (!RegExp(r'^[A-Za-z0-9_.-]+$').hasMatch(name)) continue;
    if (!seen.add(name)) continue;
    out.add(name);
  }
  return out;
}

List<String> enabledJailNames(Fail2banConfig cfg) {
  final names = <String>[];
  if (cfg.jails.sshd) names.add('sshd');
  if (cfg.jails.nginxHttpAuth) names.add('nginx-http-auth');
  if (cfg.jails.nginxLimitReq) names.add('nginx-limit-req');
  if (cfg.jails.nginxBotsearch) names.add('nginx-botsearch');
  for (final c in parseCustomJails(cfg.customJails)) {
    if (!names.contains(c)) names.add(c);
  }
  return names;
}

List<String> validateF2b(Fail2banConfig cfg) {
  final errors = <String>[];
  if (!(cfg.bantimeValue > 0)) errors.add('封禁时长必须大于 0');
  if (!(cfg.findtimeValue > 0)) errors.add('检测窗口必须大于 0');
  if (!(cfg.maxretry > 0)) errors.add('最大失败次数必须大于 0');
  if (enabledJailNames(cfg).isEmpty) errors.add('至少需要启用一个 Jail');
  if (cfg.jails.sshd && cfg.sshPort.trim().isEmpty) {
    errors.add('启用 sshd Jail 时 SSH 端口不能为空');
  }
  if (cfg.sshPort.contains('\n')) errors.add('SSH 端口不能包含换行');
  if (cfg.webPort.trim().isEmpty &&
      (cfg.jails.nginxHttpAuth ||
          cfg.jails.nginxLimitReq ||
          cfg.jails.nginxBotsearch)) {
    errors.add('启用 Nginx 相关 Jail 时 Web 端口不能为空');
  }
  return errors;
}

String buildJailLocal(Fail2banConfig cfg) {
  final bantime = formatDuration(toSeconds(cfg.bantimeValue, cfg.bantimeUnit));
  final findtime = formatDuration(
    toSeconds(cfg.findtimeValue, cfg.findtimeUnit),
  );
  final jailNames = enabledJailNames(cfg);
  final lines = <String>[];
  lines.add('# fail2ban 配置（jail.local）');
  lines.add('# 建议保存为: /etc/fail2ban/jail.local');
  lines.add(
    '# 全局: bantime=$bantime findtime=$findtime maxretry=${_numText(cfg.maxretry)} banaction=${cfg.banaction.value}',
  );
  lines.add(
    '# 启用 Jail: ${jailNames.isNotEmpty ? jailNames.join(', ') : '(无)'}',
  );
  lines.add('# 校验命令: sudo fail2ban-client -t');
  lines.add('# 应用配置: sudo systemctl restart fail2ban');
  lines.add('# 注意: 修改前先备份现有配置；本文件覆盖 /etc/fail2ban/jail.conf，不要直接修改 jail.conf');
  lines.add('[DEFAULT]');
  lines.add(
    'ignoreip = ${cfg.ignoreip.trim().isEmpty ? '127.0.0.1/8 ::1' : cfg.ignoreip.trim()}',
  );
  lines.add('bantime = $bantime');
  lines.add('findtime = $findtime');
  lines.add('maxretry = ${_numText(cfg.maxretry)}');
  lines.add('banaction = ${cfg.banaction.value}');
  if (cfg.increment) {
    lines.add('bantime.increment = true');
    lines.add('bantime.factor = 2');
    lines.add('bantime.maxtime = 1w');
  }
  if (cfg.jails.sshd) {
    lines.add('[sshd]');
    lines.add('enabled = true');
    lines.add('filter = sshd');
    lines.add(
      'port = ${cfg.sshPort.trim().isEmpty ? 'ssh' : cfg.sshPort.trim()}',
    );
    if (cfg.sshLogPreset == SshLogPreset.systemd) {
      lines.add('backend = systemd');
    } else {
      lines.add('logpath = ${sshLogPath(cfg.sshLogPreset)}');
    }
  }
  final webPort = cfg.webPort.trim().isEmpty
      ? 'http,https'
      : cfg.webPort.trim();
  final nginxJails = <(bool, String, String, String)>[
    (
      cfg.jails.nginxHttpAuth,
      'nginx-http-auth',
      'nginx-http-auth',
      '/var/log/nginx/error.log',
    ),
    (
      cfg.jails.nginxLimitReq,
      'nginx-limit-req',
      'nginx-limit-req',
      '/var/log/nginx/error.log',
    ),
    (
      cfg.jails.nginxBotsearch,
      'nginx-botsearch',
      'nginx-botsearch',
      '/var/log/nginx/access.log',
    ),
  ];
  for (final (on, section, filter, log) in nginxJails) {
    if (!on) continue;
    lines.add('[$section]');
    lines.add('enabled = true');
    lines.add('filter = $filter');
    lines.add('port = http,https');
    lines.add('logpath = $log');
  }
  if (cfg.jails.nginxHttpAuth ||
      cfg.jails.nginxLimitReq ||
      cfg.jails.nginxBotsearch) {
    lines.add('# Nginx 端口参考: $webPort');
  }
  for (final name in parseCustomJails(cfg.customJails)) {
    lines.add('[$name]');
    lines.add('enabled = true');
    lines.add('filter = $name');
    lines.add('logpath = /var/log/$name.log');
  }
  return lines.join('\n');
}

String _numText(double v) =>
    v == v.roundToDouble() ? '${v.round()}' : v.toString();

String buildF2bCommands(Fail2banConfig cfg) {
  final jailNames = enabledJailNames(cfg);
  final sampleJail = jailNames.isNotEmpty ? jailNames.first : 'sshd';
  final logFile = cfg.sshLogPreset == SshLogPreset.systemd
      ? '/var/log/auth.log'
      : sshLogPath(cfg.sshLogPreset);
  final lines = <String>[
    '# 1. 备份现有配置（如不存在则忽略）',
    'sudo cp -a /etc/fail2ban/jail.local /etc/fail2ban/jail.local.bak 2>/dev/null || true',
    '# 2. 将生成内容保存为 /etc/fail2ban/jail.local 后校验语法',
    'sudo fail2ban-client -t',
    '# 3. 重启服务并查看 jail 状态',
    'sudo systemctl restart fail2ban',
    'sudo systemctl status fail2ban --no-pager',
    'sudo fail2ban-client status',
    'sudo fail2ban-client status $sampleJail',
    '# 4. 查看/解封封禁 IP（示例 IP 请替换为实际地址）',
    'sudo fail2ban-client set $sampleJail unbanip 203.0.113.10',
    '# 5. 测试 filter 是否匹配本机日志（按需执行）',
    'sudo fail2ban-regex $logFile $sampleJail',
    '# 6. 测试封禁与解封动作（使用测试 IP，避免误封自己）',
    'sudo fail2ban-client set $sampleJail banip 203.0.113.50',
    'sudo fail2ban-client set $sampleJail unbanip 203.0.113.50',
    '# 7. 跟踪 fail2ban 日志确认封禁动作生效',
    'sudo tail -f /var/log/fail2ban.log',
  ];
  return lines.join('\n');
}

List<RiskItem> checkF2bRisks(Fail2banConfig cfg) {
  final risks = <RiskItem>[];
  final jailNames = enabledJailNames(cfg);
  if (jailNames.isEmpty) {
    risks.add(const RiskItem(F2bRiskLevel.high, '未启用任何 Jail，配置不会产生防护效果'));
  }
  if (cfg.jails.sshd && cfg.sshPort.trim().isEmpty) {
    risks.add(
      const RiskItem(F2bRiskLevel.high, '已启用 sshd Jail 但 SSH 端口为空，规则可能无法匹配'),
    );
  }
  final ignore = cfg.ignoreip.trim();
  if (ignore.isEmpty) {
    risks.add(
      const RiskItem(
        F2bRiskLevel.medium,
        'ignoreip 为空：请至少保留 127.0.0.1/8 ::1，避免误封管理地址',
      ),
    );
  }
  if (RegExp(r'(^|[\s,])0\.0\.0\.0/0([\s,]|$)').hasMatch(ignore) ||
      RegExp(r'(^|\s)\*(\s|$)').hasMatch(ignore)) {
    risks.add(
      const RiskItem(
        F2bRiskLevel.high,
        'ignoreip 包含全部地址（0.0.0.0/0 或 *），封禁规则将完全失效',
      ),
    );
  }
  if (cfg.maxretry < 3) {
    risks.add(
      const RiskItem(F2bRiskLevel.high, '最大失败次数 maxretry 偏低，正常用户输错密码也可能被误封'),
    );
  }
  final banSec = toSeconds(cfg.bantimeValue, cfg.bantimeUnit);
  if (banSec < 600) {
    risks.add(const RiskItem(F2bRiskLevel.medium, '封禁时长不足 10 分钟，攻击者可快速重试爆破'));
  }
  final findSec = toSeconds(cfg.findtimeValue, cfg.findtimeUnit);
  if (findSec > banSec * 4) {
    risks.add(const RiskItem(F2bRiskLevel.low, '检测窗口远大于封禁时长，低频慢速爆破不易被拦截'));
  }
  if (cfg.jails.sshd && cfg.banaction == BanAction.ufw) {
    risks.add(
      const RiskItem(
        F2bRiskLevel.low,
        'banaction=ufw 依赖 action.d/ufw.conf 且需 ufw 正常运行，请先在目标机验证',
      ),
    );
  }
  if (cfg.jails.sshd &&
      cfg.sshLogPreset != SshLogPreset.systemd &&
      cfg.sshLogPreset == SshLogPreset.debian &&
      cfg.banaction == BanAction.firewallcmdRichRules) {
    risks.add(
      const RiskItem(
        F2bRiskLevel.low,
        'firewallcmd-rich-rules 常见于 RHEL 系，Debian 日志路径可能不匹配，请确认发行版',
      ),
    );
  }
  if (cfg.increment && banSec < 600) {
    risks.add(
      const RiskItem(F2bRiskLevel.low, '初始封禁时长很短时累进封禁效果有限，建议初始 ≥ 10 分钟'),
    );
  }
  if (cfg.jails.nginxHttpAuth ||
      cfg.jails.nginxLimitReq ||
      cfg.jails.nginxBotsearch) {
    risks.add(
      const RiskItem(
        F2bRiskLevel.low,
        'Nginx 相关 Jail 依赖 /var/log/nginx 日志路径与内置 filter 规则，请确认日志格式一致',
      ),
    );
  }
  return risks;
}

F2bRiskLevel overallRisk(List<RiskItem> risks) {
  if (risks.any((r) => r.level == F2bRiskLevel.high)) {
    return F2bRiskLevel.high;
  }
  if (risks.any((r) => r.level == F2bRiskLevel.medium)) {
    return F2bRiskLevel.medium;
  }
  return F2bRiskLevel.low;
}

const Map<F2bRiskLevel, String> kF2bRiskLabel = <F2bRiskLevel, String>{
  F2bRiskLevel.high: '高',
  F2bRiskLevel.medium: '中',
  F2bRiskLevel.low: '低',
};
