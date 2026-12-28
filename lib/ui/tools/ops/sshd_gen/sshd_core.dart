// sshd_config 生成器：按安全基线生成配置片段，并给出校验、生效与连接测试命令。
enum SshdPermitRootLogin { yes, no, prohibitPassword, forcedCommandsOnly }

enum SshdForwardMode { yes, no, local, remote }

enum SshdLogLevel { quiet, fatal, error, info, verbose }

enum SshdSftpSubsystem { internalSftp, libOpenssh, libexecOpenssh }

extension SshdPermitRootLoginX on SshdPermitRootLogin {
  String get value => switch (this) {
    SshdPermitRootLogin.yes => 'yes',
    SshdPermitRootLogin.no => 'no',
    SshdPermitRootLogin.prohibitPassword => 'prohibit-password',
    SshdPermitRootLogin.forcedCommandsOnly => 'forced-commands-only',
  };
}

extension SshdForwardModeX on SshdForwardMode {
  String get value => name;
}

extension SshdLogLevelX on SshdLogLevel {
  String get value => name.toUpperCase();
}

extension SshdSftpSubsystemX on SshdSftpSubsystem {
  String get value => switch (this) {
    SshdSftpSubsystem.internalSftp => 'internal-sftp',
    SshdSftpSubsystem.libOpenssh => '/usr/lib/openssh/sftp-server',
    SshdSftpSubsystem.libexecOpenssh => '/usr/libexec/openssh/sftp-server',
  };
}

class SshdRootOption {
  const SshdRootOption(this.value, this.desc);
  final SshdPermitRootLogin value;
  final String desc;
}

const List<SshdRootOption> kSshdPermitRootOptions = <SshdRootOption>[
  SshdRootOption(SshdPermitRootLogin.prohibitPassword, '禁止密码登录 root（保留密钥登录）'),
  SshdRootOption(SshdPermitRootLogin.no, '完全禁止 root 登录'),
  SshdRootOption(SshdPermitRootLogin.yes, '允许密码登录 root'),
  SshdRootOption(SshdPermitRootLogin.forcedCommandsOnly, '仅允许强制命令密钥'),
];

const List<SshdForwardMode> kSshdForwardModes = SshdForwardMode.values;
const List<SshdLogLevel> kSshdLogLevels = SshdLogLevel.values;
const List<SshdSftpSubsystem> kSshdSftpSubsystems = SshdSftpSubsystem.values;

class SshdConfig {
  const SshdConfig({
    required this.port,
    required this.listenAddress,
    required this.permitRootLogin,
    required this.passwordAuthentication,
    required this.pubkeyAuthentication,
    required this.kbdInteractiveAuthentication,
    required this.permitEmptyPasswords,
    required this.usePAM,
    required this.maxAuthTries,
    required this.maxSessions,
    required this.loginGraceTime,
    required this.clientAliveInterval,
    required this.clientAliveCountMax,
    required this.authorizedKeysFile,
    required this.subsystemSftp,
    required this.allowUsers,
    required this.allowGroups,
    required this.denyUsers,
    required this.x11Forwarding,
    required this.allowTcpForwarding,
    required this.allowAgentForwarding,
    required this.useDNS,
    required this.gssapiAuthentication,
    required this.printMotd,
    required this.banner,
    required this.logLevel,
  });

  final double port;
  final String listenAddress;
  final SshdPermitRootLogin permitRootLogin;
  final bool passwordAuthentication;
  final bool pubkeyAuthentication;
  final bool kbdInteractiveAuthentication;
  final bool permitEmptyPasswords;
  final bool usePAM;
  final double maxAuthTries;
  final double maxSessions;
  final String loginGraceTime;
  final double clientAliveInterval;
  final double clientAliveCountMax;
  final String authorizedKeysFile;
  final SshdSftpSubsystem subsystemSftp;
  final String allowUsers;
  final String allowGroups;
  final String denyUsers;
  final bool x11Forwarding;
  final SshdForwardMode allowTcpForwarding;
  final bool allowAgentForwarding;
  final bool useDNS;
  final bool gssapiAuthentication;
  final bool printMotd;
  final String banner;
  final SshdLogLevel logLevel;

  SshdConfig copyWith({
    double? port,
    String? listenAddress,
    SshdPermitRootLogin? permitRootLogin,
    bool? passwordAuthentication,
    bool? pubkeyAuthentication,
    bool? kbdInteractiveAuthentication,
    bool? permitEmptyPasswords,
    bool? usePAM,
    double? maxAuthTries,
    double? maxSessions,
    String? loginGraceTime,
    double? clientAliveInterval,
    double? clientAliveCountMax,
    String? authorizedKeysFile,
    SshdSftpSubsystem? subsystemSftp,
    String? allowUsers,
    String? allowGroups,
    String? denyUsers,
    bool? x11Forwarding,
    SshdForwardMode? allowTcpForwarding,
    bool? allowAgentForwarding,
    bool? useDNS,
    bool? gssapiAuthentication,
    bool? printMotd,
    String? banner,
    SshdLogLevel? logLevel,
  }) => SshdConfig(
    port: port ?? this.port,
    listenAddress: listenAddress ?? this.listenAddress,
    permitRootLogin: permitRootLogin ?? this.permitRootLogin,
    passwordAuthentication:
        passwordAuthentication ?? this.passwordAuthentication,
    pubkeyAuthentication: pubkeyAuthentication ?? this.pubkeyAuthentication,
    kbdInteractiveAuthentication:
        kbdInteractiveAuthentication ?? this.kbdInteractiveAuthentication,
    permitEmptyPasswords: permitEmptyPasswords ?? this.permitEmptyPasswords,
    usePAM: usePAM ?? this.usePAM,
    maxAuthTries: maxAuthTries ?? this.maxAuthTries,
    maxSessions: maxSessions ?? this.maxSessions,
    loginGraceTime: loginGraceTime ?? this.loginGraceTime,
    clientAliveInterval: clientAliveInterval ?? this.clientAliveInterval,
    clientAliveCountMax: clientAliveCountMax ?? this.clientAliveCountMax,
    authorizedKeysFile: authorizedKeysFile ?? this.authorizedKeysFile,
    subsystemSftp: subsystemSftp ?? this.subsystemSftp,
    allowUsers: allowUsers ?? this.allowUsers,
    allowGroups: allowGroups ?? this.allowGroups,
    denyUsers: denyUsers ?? this.denyUsers,
    x11Forwarding: x11Forwarding ?? this.x11Forwarding,
    allowTcpForwarding: allowTcpForwarding ?? this.allowTcpForwarding,
    allowAgentForwarding: allowAgentForwarding ?? this.allowAgentForwarding,
    useDNS: useDNS ?? this.useDNS,
    gssapiAuthentication: gssapiAuthentication ?? this.gssapiAuthentication,
    printMotd: printMotd ?? this.printMotd,
    banner: banner ?? this.banner,
    logLevel: logLevel ?? this.logLevel,
  );
}

const SshdConfig kDefaultSshdConfig = SshdConfig(
  port: 22,
  listenAddress: '',
  permitRootLogin: SshdPermitRootLogin.prohibitPassword,
  passwordAuthentication: false,
  pubkeyAuthentication: true,
  kbdInteractiveAuthentication: false,
  permitEmptyPasswords: false,
  usePAM: true,
  maxAuthTries: 3,
  maxSessions: 10,
  loginGraceTime: '30s',
  clientAliveInterval: 300,
  clientAliveCountMax: 3,
  authorizedKeysFile: '.ssh/authorized_keys',
  subsystemSftp: SshdSftpSubsystem.internalSftp,
  allowUsers: '',
  allowGroups: '',
  denyUsers: '',
  x11Forwarding: false,
  allowTcpForwarding: SshdForwardMode.no,
  allowAgentForwarding: false,
  useDNS: false,
  gssapiAuthentication: false,
  printMotd: false,
  banner: '',
  logLevel: SshdLogLevel.info,
);

class SshdPresetPatch {
  const SshdPresetPatch({
    this.permitRootLogin,
    this.passwordAuthentication,
    this.pubkeyAuthentication,
    this.kbdInteractiveAuthentication,
    this.permitEmptyPasswords,
    this.maxAuthTries,
    this.loginGraceTime,
    this.x11Forwarding,
    this.allowTcpForwarding,
    this.allowAgentForwarding,
    this.useDNS,
    this.gssapiAuthentication,
    this.printMotd,
    this.logLevel,
  });

  final SshdPermitRootLogin? permitRootLogin;
  final bool? passwordAuthentication;
  final bool? pubkeyAuthentication;
  final bool? kbdInteractiveAuthentication;
  final bool? permitEmptyPasswords;
  final double? maxAuthTries;
  final String? loginGraceTime;
  final bool? x11Forwarding;
  final SshdForwardMode? allowTcpForwarding;
  final bool? allowAgentForwarding;
  final bool? useDNS;
  final bool? gssapiAuthentication;
  final bool? printMotd;
  final SshdLogLevel? logLevel;

  SshdConfig apply(SshdConfig c) => c.copyWith(
    permitRootLogin: permitRootLogin,
    passwordAuthentication: passwordAuthentication,
    pubkeyAuthentication: pubkeyAuthentication,
    kbdInteractiveAuthentication: kbdInteractiveAuthentication,
    permitEmptyPasswords: permitEmptyPasswords,
    maxAuthTries: maxAuthTries,
    loginGraceTime: loginGraceTime,
    x11Forwarding: x11Forwarding,
    allowTcpForwarding: allowTcpForwarding,
    allowAgentForwarding: allowAgentForwarding,
    useDNS: useDNS,
    gssapiAuthentication: gssapiAuthentication,
    printMotd: printMotd,
    logLevel: logLevel,
  );
}

class SshdPreset {
  const SshdPreset(this.key, this.label, this.desc, this.patch);
  final String key;
  final String label;
  final String desc;
  final SshdPresetPatch patch;
}

const List<SshdPreset> kSshdPresets = <SshdPreset>[
  SshdPreset(
    'hardened',
    '安全加固（推荐）',
    '禁 root 密码登录、仅密钥认证、关闭转发',
    SshdPresetPatch(
      permitRootLogin: SshdPermitRootLogin.prohibitPassword,
      passwordAuthentication: false,
      pubkeyAuthentication: true,
      kbdInteractiveAuthentication: false,
      permitEmptyPasswords: false,
      maxAuthTries: 3,
      loginGraceTime: '30s',
      x11Forwarding: false,
      allowTcpForwarding: SshdForwardMode.no,
      allowAgentForwarding: false,
      useDNS: false,
      gssapiAuthentication: false,
      logLevel: SshdLogLevel.info,
    ),
  ),
  SshdPreset(
    'key-only',
    '仅密钥登录',
    '禁止所有密码认证，保留 sftp 与端口转发限制',
    SshdPresetPatch(
      permitRootLogin: SshdPermitRootLogin.no,
      passwordAuthentication: false,
      pubkeyAuthentication: true,
      kbdInteractiveAuthentication: false,
      permitEmptyPasswords: false,
      maxAuthTries: 3,
      x11Forwarding: false,
      allowTcpForwarding: SshdForwardMode.no,
      allowAgentForwarding: false,
      useDNS: false,
      gssapiAuthentication: false,
    ),
  ),
  SshdPreset(
    'intranet',
    '内网宽松',
    '允许密码登录与端口转发，适合受信内网',
    SshdPresetPatch(
      permitRootLogin: SshdPermitRootLogin.yes,
      passwordAuthentication: true,
      pubkeyAuthentication: true,
      kbdInteractiveAuthentication: true,
      maxAuthTries: 6,
      loginGraceTime: '2m',
      x11Forwarding: false,
      allowTcpForwarding: SshdForwardMode.yes,
      allowAgentForwarding: false,
      useDNS: false,
      gssapiAuthentication: false,
      printMotd: true,
      logLevel: SshdLogLevel.verbose,
    ),
  ),
];

String _yesNo(bool v) => v ? 'yes' : 'no';

String _fmtSshdNum(double v) {
  if (v.isFinite && v == v.truncateToDouble()) return v.toInt().toString();
  return v.toString();
}

String buildSshdConfig(SshdConfig cfg) {
  final lines = <String>[
    '# /etc/ssh/sshd_config.d/99-custom.conf',
    '# 修改后执行: sshd -t && systemctl reload sshd',
    '',
    '# 网络与认证',
    'Port ${_fmtSshdNum(cfg.port)}',
  ];
  if (cfg.listenAddress.trim().isNotEmpty) {
    lines.add('ListenAddress ${cfg.listenAddress.trim()}');
  }
  lines.addAll(<String>[
    'PermitRootLogin ${cfg.permitRootLogin.value}',
    'PubkeyAuthentication ${_yesNo(cfg.pubkeyAuthentication)}',
    'PasswordAuthentication ${_yesNo(cfg.passwordAuthentication)}',
    'KbdInteractiveAuthentication ${_yesNo(cfg.kbdInteractiveAuthentication)}',
    'PermitEmptyPasswords ${_yesNo(cfg.permitEmptyPasswords)}',
    'UsePAM ${_yesNo(cfg.usePAM)}',
    'AuthorizedKeysFile ${cfg.authorizedKeysFile.trim().isEmpty ? '.ssh/authorized_keys' : cfg.authorizedKeysFile.trim()}',
    'MaxAuthTries ${_fmtSshdNum(cfg.maxAuthTries)}',
    'LoginGraceTime ${cfg.loginGraceTime.trim().isEmpty ? '30s' : cfg.loginGraceTime.trim()}',
    'LogLevel ${cfg.logLevel.value}',
    '',
    '# 会话保活',
    'ClientAliveInterval ${_fmtSshdNum(cfg.clientAliveInterval)}',
    'ClientAliveCountMax ${_fmtSshdNum(cfg.clientAliveCountMax)}',
    'MaxSessions ${_fmtSshdNum(cfg.maxSessions)}',
    '',
    '# 访问控制',
    cfg.allowUsers.trim().isNotEmpty
        ? 'AllowUsers ${cfg.allowUsers.trim()}'
        : '# AllowUsers user1 user2',
    cfg.allowGroups.trim().isNotEmpty
        ? 'AllowGroups ${cfg.allowGroups.trim()}'
        : '# AllowGroups ssh-users',
    cfg.denyUsers.trim().isNotEmpty
        ? 'DenyUsers ${cfg.denyUsers.trim()}'
        : '# DenyUsers baduser',
    '',
    '# 转发与其他',
    'X11Forwarding ${_yesNo(cfg.x11Forwarding)}',
    'AllowTcpForwarding ${cfg.allowTcpForwarding.value}',
    'AllowAgentForwarding ${_yesNo(cfg.allowAgentForwarding)}',
    'UseDNS ${_yesNo(cfg.useDNS)}',
    'GSSAPIAuthentication ${_yesNo(cfg.gssapiAuthentication)}',
    'PrintMotd ${_yesNo(cfg.printMotd)}',
  ]);
  if (cfg.banner.trim().isNotEmpty) {
    lines.add('Banner ${cfg.banner.trim()}');
  }
  lines.add('Subsystem sftp ${cfg.subsystemSftp.value}');
  return lines.join('\n');
}

class SshdIssue {
  const SshdIssue(this.isError, this.message);
  final bool isError;
  final String message;
}

List<SshdIssue> validateSshd(SshdConfig cfg) {
  final issues = <SshdIssue>[];
  void err(String m) => issues.add(SshdIssue(true, m));
  void warn(String m) => issues.add(SshdIssue(false, m));

  final port = cfg.port;
  if (!port.isFinite ||
      port != port.truncateToDouble() ||
      port < 1 ||
      port > 65535) {
    err('端口必须是 1-65535 的整数');
  }
  if (cfg.listenAddress.trim().isNotEmpty &&
      !RegExp(r'^[0-9a-fA-F:.]+$').hasMatch(cfg.listenAddress.trim())) {
    err('ListenAddress 格式不正确');
  }
  if (!cfg.maxAuthTries.isFinite ||
      cfg.maxAuthTries < 1 ||
      cfg.maxAuthTries > 10) {
    err('MaxAuthTries 建议为 1-10');
  } else if (cfg.maxAuthTries > 6) {
    warn('MaxAuthTries 大于 6 会放宽暴力破解尝试空间');
  }
  if (!cfg.maxSessions.isFinite || cfg.maxSessions < 1) {
    err('MaxSessions 必须大于等于 1');
  }
  if (!cfg.clientAliveInterval.isFinite || cfg.clientAliveInterval < 0) {
    err('ClientAliveInterval 不能为负数');
  }
  if (!cfg.clientAliveCountMax.isFinite || cfg.clientAliveCountMax < 0) {
    err('ClientAliveCountMax 不能为负数');
  }
  if (!RegExp(r'^\d+[smhd]?$').hasMatch(cfg.loginGraceTime.trim())) {
    err('LoginGraceTime 格式不正确（如 30s / 2m）');
  }
  if (cfg.banner.trim().isNotEmpty && !cfg.banner.trim().startsWith('/')) {
    err('Banner 必须是绝对路径');
  }
  if (<String>[
    cfg.allowUsers,
    cfg.allowGroups,
    cfg.denyUsers,
  ].any((v) => v.contains(','))) {
    err('用户/组列表条目用空格分隔，不要用逗号');
  }
  if (cfg.permitEmptyPasswords) err('禁止 PermitEmptyPasswords yes');
  if (!cfg.pubkeyAuthentication &&
      !cfg.passwordAuthentication &&
      !cfg.kbdInteractiveAuthentication) {
    warn('公钥、密码、键盘交互认证全部关闭，将无法登录');
  }
  if (cfg.permitRootLogin == SshdPermitRootLogin.yes) {
    warn('允许 root 密码登录风险很高，建议改为 prohibit-password 或 no');
  }
  if (cfg.passwordAuthentication) {
    warn('开启密码登录会面临暴力破解风险，建议仅使用密钥');
  }
  if (cfg.x11Forwarding) warn('X11 转发会扩大攻击面，如非必要建议关闭');
  if (cfg.allowTcpForwarding == SshdForwardMode.yes) {
    warn('允许任意 TCP 转发可被用作隧道，建议限制为 local 或 no');
  }
  if (cfg.allowAgentForwarding) {
    warn('Agent 转发会暴露本机密钥，建议关闭');
  }
  if (cfg.useDNS) warn('UseDNS yes 会拖慢登录速度');
  if (cfg.gssapiAuthentication) {
    warn('GSSAPI 认证一般不需要，建议关闭');
  }
  if (!cfg.usePAM && cfg.passwordAuthentication) {
    warn('密码认证通常需要 UsePAM yes');
  }
  return issues;
}

String buildSshdTestCommands(SshdConfig cfg) {
  final port =
      cfg.port.isFinite &&
          cfg.port == cfg.port.truncateToDouble() &&
          cfg.port > 0
      ? cfg.port.toInt()
      : 22;
  return <String>[
    '# 1. 校验配置语法',
    'sudo sshd -t -f /etc/ssh/sshd_config.d/99-custom.conf',
    '# 2. 查看最终生效值',
    "sudo sshd -T | grep -Ei '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|maxauthtries)'",
    '# 3. 平滑重载（保持当前会话不断开）',
    'sudo systemctl reload sshd || sudo systemctl reload ssh',
    '# 4. 从另一终端验证登录',
    'ssh -p $port -o PubkeyAuthentication=yes -o PasswordAuthentication=no user@host',
    '# 5. 端口监听确认',
    "ss -tlnp | grep ':$port'",
  ].join('\n');
}
