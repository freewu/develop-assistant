// sudoers 配置生成: 按用户/组、主机与命令白名单生成 /etc/sudoers.d 片段, 附风险检查与校验部署步骤
enum SudoTargetType { user, group }

enum SudoCommandMode { whitelist, all }

enum SudoRiskLevel { high, medium, low }

class SudoersInput {
  const SudoersInput({
    required this.targetType,
    required this.target,
    required this.runas,
    required this.hosts,
    required this.policyName,
    required this.comment,
    required this.mode,
    required this.commands,
    required this.nopasswd,
    required this.noexec,
    required this.setenv,
    required this.logIo,
  });

  final SudoTargetType targetType;
  final String target;
  final String runas;
  final String hosts;
  final String policyName;
  final String comment;
  final SudoCommandMode mode;
  final String commands;
  final bool nopasswd;
  final bool noexec;
  final bool setenv;
  final bool logIo;

  SudoersInput copyWith({
    SudoTargetType? targetType,
    String? target,
    String? runas,
    String? hosts,
    String? policyName,
    String? comment,
    SudoCommandMode? mode,
    String? commands,
    bool? nopasswd,
    bool? noexec,
    bool? setenv,
    bool? logIo,
  }) => SudoersInput(
    targetType: targetType ?? this.targetType,
    target: target ?? this.target,
    runas: runas ?? this.runas,
    hosts: hosts ?? this.hosts,
    policyName: policyName ?? this.policyName,
    comment: comment ?? this.comment,
    mode: mode ?? this.mode,
    commands: commands ?? this.commands,
    nopasswd: nopasswd ?? this.nopasswd,
    noexec: noexec ?? this.noexec,
    setenv: setenv ?? this.setenv,
    logIo: logIo ?? this.logIo,
  );
}

class SudoRisk {
  const SudoRisk(this.level, this.text, [this.vars = const <String, String>{}]);

  final SudoRiskLevel level;
  final String text;
  final Map<String, String> vars;
}

class SudoParsedCommands {
  const SudoParsedCommands({
    required this.commands,
    required this.invalidPaths,
    required this.invalidChars,
  });

  final List<String> commands;
  final List<String> invalidPaths;
  final List<String> invalidChars;
}

class SudoersPreset {
  const SudoersPreset({
    required this.key,
    required this.label,
    required this.desc,
    required this.input,
  });

  final String key;
  final String label;
  final String desc;
  final SudoersInput input;
}

const SudoersInput kDefaultSudoersInput = SudoersInput(
  targetType: SudoTargetType.user,
  target: 'deploy',
  runas: 'root',
  hosts: 'web01, web02',
  policyName: 'app-ops',
  comment: '应用日常运维操作',
  mode: SudoCommandMode.whitelist,
  commands: '/bin/systemctl status nginx\n/bin/systemctl restart nginx\n/bin/systemctl reload nginx\n/usr/bin/journalctl -u nginx -n 100 --no-pager',
  nopasswd: false,
  noexec: false,
  setenv: false,
  logIo: false,
);

const List<SudoersPreset> kSudoersPresets = <SudoersPreset>[
  SudoersPreset(
    key: 'nginx',
    label: 'Nginx 运维（需密码）',
    desc: 'deploy 用户对 web01/web02 的 nginx 状态查询与启停重载',
    input: kDefaultSudoersInput,
  ),
  SudoersPreset(
    key: 'restart',
    label: '应用重启（免密）',
    desc: 'deploy 用户免密重启与查看应用服务',
    input: SudoersInput(
      targetType: SudoTargetType.user,
      target: 'deploy',
      runas: 'root',
      hosts: 'ALL',
      policyName: 'app-restart',
      comment: '发布脚本免密重启应用',
      mode: SudoCommandMode.whitelist,
      commands: '/bin/systemctl restart app\n/bin/systemctl status app',
      nopasswd: true,
      noexec: false,
      setenv: false,
      logIo: false,
    ),
  ),
  SudoersPreset(
    key: 'logreaders',
    label: '日志查看（用户组）',
    desc: 'ops 用户组只读查看 journal 与 Nginx 日志',
    input: SudoersInput(
      targetType: SudoTargetType.group,
      target: 'ops',
      runas: 'root',
      hosts: 'ALL',
      policyName: 'log-readers',
      comment: '值班人员只读查看日志',
      mode: SudoCommandMode.whitelist,
      commands: '/usr/bin/journalctl -u nginx -n 200 --no-pager --no-hostname\n/usr/bin/tail -n 200 /var/log/nginx/access.log\n/usr/bin/tail -n 200 /var/log/nginx/error.log',
      nopasswd: false,
      noexec: false,
      setenv: false,
      logIo: false,
    ),
  ),
  SudoersPreset(
    key: 'check',
    label: '巡检脚本（免密）',
    desc: 'monitor 用户免密执行 /usr/local/bin 下的巡检脚本',
    input: SudoersInput(
      targetType: SudoTargetType.user,
      target: 'monitor',
      runas: 'root',
      hosts: 'ALL',
      policyName: 'check-scripts',
      comment: '监控巡检脚本',
      mode: SudoCommandMode.whitelist,
      commands: '/usr/local/bin/check_disk.sh\n/usr/local/bin/check_service.sh',
      nopasswd: true,
      noexec: false,
      setenv: false,
      logIo: false,
    ),
  ),
];

final RegExp _nameRe = RegExp(r'^[A-Za-z_][A-Za-z0-9_.-]*$');
final RegExp _policyRe = RegExp(r'^[A-Za-z0-9_-]+$');
final RegExp _hostRe = RegExp(r'^[A-Za-z0-9_.*-]+$');

({List<String> lines, List<String> invalid, bool isAll}) parseHosts(
  String hosts,
) {
  final raw = hosts.trim();
  if (raw.isEmpty) {
    return (lines: <String>['ALL'], invalid: <String>[], isAll: true);
  }
  final parts = raw
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final invalid = <String>[];
  final lines = <String>[];
  for (final p in parts) {
    if (p.toUpperCase() == 'ALL') {
      lines.add('ALL');
    } else if (_hostRe.hasMatch(p)) {
      lines.add(p);
    } else {
      invalid.add(p);
    }
  }
  final isAll = lines.isEmpty || lines.contains('ALL');
  return (lines: lines, invalid: invalid, isAll: isAll);
}

SudoParsedCommands parseCommands(String commands) {
  final out = <String>[];
  final invalidPaths = <String>[];
  final invalidChars = <String>[];
  for (final raw in commands.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (!line.startsWith('/')) {
      invalidPaths.add(line);
      continue;
    }
    if (RegExp(r'[,\\#]').hasMatch(line)) {
      invalidChars.add(line);
      continue;
    }
    out.add(line.replaceAll(RegExp(r'\s+'), ' '));
  }
  return SudoParsedCommands(
    commands: out,
    invalidPaths: invalidPaths,
    invalidChars: invalidChars,
  );
}

/// 生成 Alias 前缀, 例如 app-ops -> APP_OPS。
String aliasPrefix(String policyName) {
  var p = policyName
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9_]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  if (p.isEmpty) p = 'POLICY';
  if (!RegExp(r'^[A-Z]').hasMatch(p)) p = 'P_$p';
  return p;
}

List<String> validateSudoers(SudoersInput inp) {
  final errors = <String>[];
  final target = inp.target.trim();
  if (target.isEmpty) {
    errors.add('授权对象不能为空');
  } else if (inp.targetType == SudoTargetType.group && target.startsWith('%')) {
    errors.add('用户组名称无需带 % 前缀（生成时会自动添加）');
  } else if (!_nameRe.hasMatch(target)) {
    errors.add('授权对象名称格式无效（仅允许字母、数字、下划线、点号、连字符）');
  }
  final runas = inp.runas.trim();
  if (runas.isEmpty) {
    errors.add('Runas 执行身份不能为空');
  } else if (!runas.split(',').every((u) => _nameRe.hasMatch(u.trim()))) {
    errors.add('Runas 执行身份格式无效');
  }
  final policy = inp.policyName.trim();
  if (policy.isEmpty) {
    errors.add('策略名称不能为空');
  } else if (!_policyRe.hasMatch(policy)) {
    errors.add('策略名称只能包含字母、数字、下划线和连字符（不能含点号，也不能以 ~ 结尾）');
  }
  final parsedHosts = parseHosts(inp.hosts);
  if (parsedHosts.invalid.isNotEmpty) {
    errors.add('生效主机格式无效（仅支持主机名、IP、通配符与 ALL，多个用逗号分隔）');
  }
  if (inp.mode == SudoCommandMode.whitelist) {
    final parsed = parseCommands(inp.commands);
    if (parsed.commands.isEmpty &&
        parsed.invalidPaths.isEmpty &&
        parsed.invalidChars.isEmpty) {
      errors.add('命令白名单至少需要一条以 / 开头的绝对路径命令');
    }
    if (parsed.invalidPaths.isNotEmpty) {
      errors.add('命令必须使用绝对路径（以 / 开头）');
    }
    if (parsed.invalidChars.isNotEmpty) {
      errors.add('命令暂不支持英文逗号、# 与反斜杠');
    }
  }
  return errors;
}

List<String> _commandList(SudoersInput inp) =>
    parseCommands(inp.commands).commands;

String _targetPrefix(SudoersInput inp) => inp.targetType == SudoTargetType.group
    ? '%${inp.target.trim()}'
    : inp.target.trim();

String buildSudoers(SudoersInput inp) {
  final alias = aliasPrefix(
    inp.policyName.trim().isEmpty ? 'policy' : inp.policyName.trim(),
  );
  final hostParsed = parseHosts(inp.hosts);
  final cmds = _commandList(inp);
  final target = _targetPrefix(inp);
  final runas = inp.runas.trim().isEmpty ? 'root' : inp.runas.trim();
  final policy = inp.policyName.trim().isEmpty
      ? 'policy'
      : inp.policyName.trim();
  final tags = <String>[];
  if (inp.nopasswd) tags.add('NOPASSWD:');
  if (inp.noexec) tags.add('NOEXEC:');
  if (inp.setenv) tags.add('SETENV:');
  if (inp.logIo) {
    tags.add('LOG_INPUT:');
    tags.add('LOG_OUTPUT:');
  }
  final tagStr = tags.isNotEmpty ? '${tags.join(' ')} ' : '';
  final scope = inp.mode == SudoCommandMode.all
      ? '全部命令（ALL）'
      : '${cmds.length} 条白名单命令';

  final lines = <String>[];
  lines.add('# 由 MagicTools 生成 - sudoers 配置片段');
  lines.add(
    '# 目标: $target（${inp.targetType == SudoTargetType.group ? '用户组' : '用户'}）  Runas: $runas',
  );
  lines.add('# 生效主机: ${hostParsed.lines.join(', ')}');
  lines.add('# 授权范围: $scope');
  if (inp.comment.trim().isNotEmpty) {
    lines.add('# 用途: ${inp.comment.trim().replaceAll(RegExp(r'\r?\n'), ' ')}');
  }
  lines.add('# 建议保存为: /etc/sudoers.d/$policy（属主 root，权限 0440）');
  lines.add('# 校验命令: visudo -cf /etc/sudoers.d/$policy');
  lines.add('# 注意: 修改 sudoers 时请保持另一个 root 会话，避免配置错误导致无法提权');

  final hostRef = hostParsed.isAll ? 'ALL' : '${alias}_HOSTS';
  if (!hostParsed.isAll) {
    lines.add('Host_Alias ${alias}_HOSTS = ${hostParsed.lines.join(', ')}');
  }
  var cmndRef = 'ALL';
  if (inp.mode == SudoCommandMode.whitelist) {
    cmndRef = '${alias}_CMDS';
    if (cmds.length == 1) {
      lines.add('Cmnd_Alias $cmndRef = ${cmds[0]}');
    } else {
      lines.add('Cmnd_Alias $cmndRef = ${cmds.join(', \\\n')}');
    }
  }
  lines.add('$target $hostRef=($runas) $tagStr$cmndRef');
  return lines.join('\n');
}

String buildSudoersCommands(SudoersInput inp) {
  final policy = inp.policyName.trim().isEmpty
      ? 'policy'
      : inp.policyName.trim();
  final testUser = inp.targetType == SudoTargetType.user
      ? inp.target.trim()
      : '<组内用户名>';
  return <String>[
    '# 1. 将生成内容保存为临时文件后，先检查语法',
    'visudo -cf ./$policy.sudoers',
    '# 2. 安装到 sudoers.d（属主 root、权限 0440；文件名不能包含点号，也不能以 ~ 结尾）',
    'sudo install -o root -g root -m 0440 ./$policy.sudoers /etc/sudoers.d/$policy',
    '# 3. 再次校验文件，并确认主配置已引入 sudoers.d 目录',
    'sudo visudo -cf /etc/sudoers.d/$policy',
    r'grep -E "^(@includedir|#includedir)[[:space:]]+/etc/sudoers.d" /etc/sudoers',
    '# 4. 验证目标用户被授权的命令（另开终端测试，避免锁死）',
    'sudo -l -U $testUser',
  ].join('\n');
}

const Set<String> _dangerousBins = <String>{
  'vi',
  'vim',
  'nvim',
  'nano',
  'emacs',
  'pico',
  'ed',
  'man',
  'bash',
  'sh',
  'zsh',
  'csh',
  'ksh',
  'dash',
  'fish',
  'python',
  'python2',
  'python3',
  'perl',
  'ruby',
  'node',
  'nodejs',
  'php',
  'lua',
  'find',
  'less',
  'more',
  'tar',
  'git',
  'docker',
  'podman',
  'kubectl',
  'busybox',
  'chroot',
  'su',
  'sudo',
  'passwd',
  'chmod',
  'chown',
  'chgrp',
  'mount',
  'umount',
  'awk',
  'gawk',
  'sed',
  'gdb',
  'screen',
  'tmux',
  'nc',
  'ncat',
  'socat',
  'ssh',
  'scp',
  'sftp',
  'rsync',
  'curl',
  'wget',
  'env',
  'xargs',
  'tee',
  'dd',
};

String _firstToken(String cmd) => cmd.split(RegExp(r'\s+'))[0];

String _baseName(String path) {
  final parts = path.split('/');
  final last = parts.last;
  return last.isEmpty ? path : last;
}

List<SudoRisk> checkSudoRisks(SudoersInput inp) {
  final risks = <SudoRisk>[];
  final target = inp.target.trim();
  final cmds = inp.mode == SudoCommandMode.whitelist
      ? _commandList(inp)
      : const <String>[];
  final hosts = parseHosts(inp.hosts);

  if (inp.targetType == SudoTargetType.user && target == 'root') {
    risks.add(
      const SudoRisk(
        SudoRiskLevel.high,
        '给 root 配置 sudo 规则没有意义，可能掩盖权限问题或扩大攻击面',
      ),
    );
  }
  if (inp.mode == SudoCommandMode.all) {
    if (inp.nopasswd) {
      risks.add(
        const SudoRisk(
          SudoRiskLevel.high,
          '全部命令（ALL）加 NOPASSWD：任何获得该账号权限的人都可以免密取得 root 权限',
        ),
      );
    } else {
      risks.add(
        const SudoRisk(
          SudoRiskLevel.high,
          '授权范围包含全部命令（ALL）：等价于该账号可直接以运行身份执行任意操作，建议改为命令白名单',
        ),
      );
    }
  }
  final flaggedDangerous = <String>{};
  for (final cmd in cmds) {
    final exec = _firstToken(cmd);
    final bin = _baseName(exec);
    if (exec.endsWith('/')) {
      risks.add(
        SudoRisk(
          SudoRiskLevel.high,
          '授权目录或路径 {path}：授权范围过大，建议只授权具体可执行文件',
          <String, String>{'path': exec},
        ),
      );
    }
    if (exec.startsWith('/home/') ||
        exec.startsWith('/tmp/') ||
        exec.startsWith('/var/tmp/')) {
      risks.add(
        SudoRisk(
          SudoRiskLevel.high,
          '命令位于 /home 或 /tmp 等普通用户可写目录：{path}，攻击者可替换脚本提权，建议移入 /usr/local/bin 并确保仅 root 可写',
          <String, String>{'path': exec},
        ),
      );
    }
    if (_dangerousBins.contains(bin) && !flaggedDangerous.contains(bin)) {
      flaggedDangerous.add(bin);
      risks.add(
        SudoRisk(
          SudoRiskLevel.high,
          '白名单包含高权限命令 {bin}：可借其执行子进程或修改系统文件，基本等价于 root 权限',
          <String, String>{'bin': bin},
        ),
      );
    }
    if (bin == 'systemctl' && RegExp(r'\bedit\b').hasMatch(cmd)) {
      risks.add(
        const SudoRisk(
          SudoRiskLevel.high,
          '授权 systemctl edit 可修改 systemd unit 文件并影响其他服务，请改为具体服务与操作',
        ),
      );
    }
    if (bin == 'journalctl' && !cmd.contains('--no-pager')) {
      risks.add(
        const SudoRisk(
          SudoRiskLevel.medium,
          'journalctl 未加 --no-pager：分页器可能提供 shell 逃逸，建议追加 --no-pager',
        ),
      );
    }
    if (cmd.contains('*')) {
      risks.add(
        SudoRisk(
          SudoRiskLevel.medium,
          '命令包含通配符 *：{cmd}，可能匹配未预期参数或文件，建议写全参数',
          <String, String>{'cmd': cmd},
        ),
      );
    }
  }
  if (inp.setenv) {
    risks.add(
      const SudoRisk(
        SudoRiskLevel.high,
        'SETENV 允许保留环境变量（如 LD_PRELOAD），可能带来提权风险，非必要请关闭',
      ),
    );
  }
  if (inp.nopasswd && inp.mode != SudoCommandMode.all) {
    risks.add(
      const SudoRisk(
        SudoRiskLevel.low,
        '已启用 NOPASSWD：授权命令无需输入密码，请确保账号与授权命令范围最小化',
      ),
    );
  }
  if (inp.noexec) {
    risks.add(
      const SudoRisk(
        SudoRiskLevel.low,
        '已启用 NOEXEC：部分需要派生子进程的命令可能无法正常工作，请实测验证',
      ),
    );
  }
  if (inp.logIo) {
    risks.add(
      const SudoRisk(
        SudoRiskLevel.low,
        '已启用 LOG_INPUT / LOG_OUTPUT：需要系统启用 sudo I/O 日志（iolog_dir），否则命令可能报错',
      ),
    );
  }
  if (inp.targetType == SudoTargetType.group) {
    risks.add(
      const SudoRisk(SudoRiskLevel.low, '以用户组授权：组内所有成员都会获得这些权限，请确认组成员范围'),
    );
  }
  if (hosts.isAll) {
    risks.add(
      const SudoRisk(SudoRiskLevel.low, '生效主机为 ALL：规则将在所有主机生效，建议按主机别名收敛范围'),
    );
  }
  return risks;
}

SudoRiskLevel overallSudoRisk(List<SudoRisk> risks) {
  if (risks.any((x) => x.level == SudoRiskLevel.high)) {
    return SudoRiskLevel.high;
  }
  if (risks.any((x) => x.level == SudoRiskLevel.medium)) {
    return SudoRiskLevel.medium;
  }
  return SudoRiskLevel.low;
}

const Map<SudoRiskLevel, String> kSudoRiskLabel = <SudoRiskLevel, String>{
  SudoRiskLevel.high: '高',
  SudoRiskLevel.medium: '中',
  SudoRiskLevel.low: '低',
};
