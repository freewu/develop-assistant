/// auditd 审计规则生成器 —— 纯 Dart 逻辑层。
///
/// 不依赖 Flutter，便于单元测试与复用。
library;

enum AuditArch {
  x86_64('x86_64'),
  x86_64B64('x86_64-b64'),
  aarch64('aarch64');

  const AuditArch(this.wire);

  final String wire;
}

enum RiskLevel { high, medium, low }

enum IssueLevel { error, warning }

class WatchPreset {
  const WatchPreset({
    required this.id,
    required this.path,
    required this.name,
    required this.desc,
    required this.perm,
    required this.key,
    required this.group,
  });

  final String id;
  final String path;
  final String name;
  final String desc;
  final String perm;
  final String key;
  final String group;
}

class SyscallGroup {
  const SyscallGroup({
    required this.id,
    required this.label,
    required this.desc,
    required this.key,
  });

  final String id;
  final String label;
  final String desc;
  final String key;
}

class CustomWatch {
  const CustomWatch({
    required this.path,
    required this.perm,
    required this.key,
  });

  final String path;
  final String perm;
  final String key;
}

class AuditInput {
  const AuditInput({
    required this.arch,
    required this.backlog,
    required this.failureMode,
    required this.rateLimit,
    required this.backlogWait,
    required this.clearRules,
    required this.loginuidImmutable,
    required this.lockRules,
    required this.watchIds,
    required this.customWatches,
    required this.syscallIds,
    required this.privilegedPaths,
    required this.customRules,
  });

  final AuditArch arch;
  final int backlog;
  final int failureMode;
  final int rateLimit;
  final int backlogWait;
  final bool clearRules;
  final bool loginuidImmutable;
  final bool lockRules;
  final List<String> watchIds;
  final List<CustomWatch> customWatches;
  final List<String> syscallIds;
  final String privilegedPaths;
  final String customRules;

  AuditInput copyWith({
    AuditArch? arch,
    int? backlog,
    int? failureMode,
    int? rateLimit,
    int? backlogWait,
    bool? clearRules,
    bool? loginuidImmutable,
    bool? lockRules,
    List<String>? watchIds,
    List<CustomWatch>? customWatches,
    List<String>? syscallIds,
    String? privilegedPaths,
    String? customRules,
  }) {
    return AuditInput(
      arch: arch ?? this.arch,
      backlog: backlog ?? this.backlog,
      failureMode: failureMode ?? this.failureMode,
      rateLimit: rateLimit ?? this.rateLimit,
      backlogWait: backlogWait ?? this.backlogWait,
      clearRules: clearRules ?? this.clearRules,
      loginuidImmutable: loginuidImmutable ?? this.loginuidImmutable,
      lockRules: lockRules ?? this.lockRules,
      watchIds: watchIds ?? this.watchIds,
      customWatches: customWatches ?? this.customWatches,
      syscallIds: syscallIds ?? this.syscallIds,
      privilegedPaths: privilegedPaths ?? this.privilegedPaths,
      customRules: customRules ?? this.customRules,
    );
  }
}

class AuditInputPatch {
  const AuditInputPatch({
    this.arch,
    this.backlog,
    this.failureMode,
    this.rateLimit,
    this.backlogWait,
    this.clearRules,
    this.loginuidImmutable,
    this.lockRules,
    this.watchIds,
    this.customWatches,
    this.syscallIds,
    this.privilegedPaths,
    this.customRules,
  });

  final AuditArch? arch;
  final int? backlog;
  final int? failureMode;
  final int? rateLimit;
  final int? backlogWait;
  final bool? clearRules;
  final bool? loginuidImmutable;
  final bool? lockRules;
  final List<String>? watchIds;
  final List<CustomWatch>? customWatches;
  final List<String>? syscallIds;
  final String? privilegedPaths;
  final String? customRules;

  AuditInput apply(AuditInput base) {
    return base.copyWith(
      arch: arch,
      backlog: backlog,
      failureMode: failureMode,
      rateLimit: rateLimit,
      backlogWait: backlogWait,
      clearRules: clearRules,
      loginuidImmutable: loginuidImmutable,
      lockRules: lockRules,
      watchIds: watchIds,
      customWatches: customWatches,
      syscallIds: syscallIds,
      privilegedPaths: privilegedPaths,
      customRules: customRules,
    );
  }
}

class AuditPreset {
  const AuditPreset({
    required this.key,
    required this.label,
    required this.patch,
  });

  final String key;
  final String label;
  final AuditInputPatch patch;
}

class AuditIssue {
  const AuditIssue({required this.level, required this.text, this.vars});

  final IssueLevel level;
  final String text;
  final Map<String, Object?>? vars;
}

class AuditRisk {
  const AuditRisk({required this.level, required this.text});

  final RiskLevel level;
  final String text;
}

class ArchOption {
  const ArchOption({required this.value, required this.label});

  final AuditArch value;
  final String label;
}

class ParsedPrivilegedPaths {
  const ParsedPrivilegedPaths({
    required this.paths,
    required this.invalid,
    required this.dup,
  });

  final List<String> paths;
  final List<String> invalid;
  final List<String> dup;
}

const String kDefaultPrivilegedPaths =
    '/usr/bin/sudo\n'
    '/usr/bin/su\n'
    '/usr/bin/passwd\n'
    '/usr/bin/chage\n'
    '/usr/bin/newgrp\n'
    '/usr/bin/gpasswd\n'
    '/usr/bin/chsh\n'
    '/usr/bin/chfn\n'
    '/usr/bin/sudoedit\n'
    '/usr/sbin/visudo\n'
    '/usr/sbin/useradd\n'
    '/usr/sbin/userdel\n'
    '/usr/sbin/usermod\n'
    '/usr/sbin/groupadd\n'
    '/usr/sbin/groupdel\n'
    '/usr/sbin/groupmod\n'
    '/usr/sbin/vipw\n'
    '/usr/sbin/vigr\n'
    '/usr/bin/crontab';

const List<String> kWatchGroupOrder = <String>[
  '身份与认证配置',
  '远程访问与密钥',
  '计划任务与系统启动',
  '内核与引导文件',
  '审计自身保护',
  '登录记录',
  '容器与编排（按需选择）',
];

const List<WatchPreset> kWatchPresets = <WatchPreset>[
  WatchPreset(
    id: 'passwd',
    path: '/etc/passwd',
    name: '用户账户文件',
    desc: '新增用户、修改 shell/UID 等',
    perm: 'wa',
    key: 'identity',
    group: '身份与认证配置',
  ),
  WatchPreset(
    id: 'shadow',
    path: '/etc/shadow',
    name: '密码哈希文件',
    desc: '密码修改、账户锁定状态变更',
    perm: 'wa',
    key: 'identity',
    group: '身份与认证配置',
  ),
  WatchPreset(
    id: 'group',
    path: '/etc/group',
    name: '用户组文件',
    desc: '用户组与成员变更',
    perm: 'wa',
    key: 'identity',
    group: '身份与认证配置',
  ),
  WatchPreset(
    id: 'gshadow',
    path: '/etc/gshadow',
    name: '组密码文件',
    desc: '组密码与管理员变更',
    perm: 'wa',
    key: 'identity',
    group: '身份与认证配置',
  ),
  WatchPreset(
    id: 'sudoers',
    path: '/etc/sudoers',
    name: 'sudo 主配置',
    desc: 'sudo 权限规则变更',
    perm: 'wa',
    key: 'privilege',
    group: '身份与认证配置',
  ),
  WatchPreset(
    id: 'sudoers-d',
    path: '/etc/sudoers.d/',
    name: 'sudo 子配置目录',
    desc: 'sudoers.d 下授权文件增删改',
    perm: 'wa',
    key: 'privilege',
    group: '身份与认证配置',
  ),
  WatchPreset(
    id: 'pam',
    path: '/etc/pam.d/',
    name: 'PAM 配置目录',
    desc: '登录认证模块配置变更',
    perm: 'wa',
    key: 'pam',
    group: '身份与认证配置',
  ),
  WatchPreset(
    id: 'security',
    path: '/etc/security/',
    name: 'PAM 安全策略',
    desc: 'limits、access.conf 等策略文件',
    perm: 'wa',
    key: 'pam',
    group: '身份与认证配置',
  ),
  WatchPreset(
    id: 'ssh',
    path: '/etc/ssh/',
    name: 'SSH 配置与主机密钥',
    desc: 'sshd_config、主机私钥、authorized_keys 等变更',
    perm: 'wa',
    key: 'sshd',
    group: '远程访问与密钥',
  ),
  WatchPreset(
    id: 'crontab',
    path: '/etc/crontab',
    name: '系统 crontab',
    desc: '系统级定时任务配置',
    perm: 'wa',
    key: 'cron',
    group: '计划任务与系统启动',
  ),
  WatchPreset(
    id: 'cron-d',
    path: '/etc/cron.d/',
    name: 'cron.d 目录',
    desc: '定时任务片段新增与修改',
    perm: 'wa',
    key: 'cron',
    group: '计划任务与系统启动',
  ),
  WatchPreset(
    id: 'spool-cron',
    path: '/var/spool/cron/',
    name: '用户 crontab 目录',
    desc: 'crontab -e 创建/修改用户任务',
    perm: 'wa',
    key: 'cron',
    group: '计划任务与系统启动',
  ),
  WatchPreset(
    id: 'systemd-custom',
    path: '/etc/systemd/system/',
    name: 'systemd 自定义 Unit',
    desc: '新增或修改自定义 service/timer',
    perm: 'wa',
    key: 'systemd',
    group: '计划任务与系统启动',
  ),
  WatchPreset(
    id: 'systemd-lib',
    path: '/usr/lib/systemd/system/',
    name: 'systemd 系统 Unit',
    desc: '系统自带 service 文件被篡改',
    perm: 'wa',
    key: 'systemd',
    group: '计划任务与系统启动',
  ),
  WatchPreset(
    id: 'boot',
    path: '/boot/',
    name: '内核与引导文件',
    desc: 'vmlinuz、initramfs、grub 配置变更',
    perm: 'wa',
    key: 'boot',
    group: '内核与引导文件',
  ),
  WatchPreset(
    id: 'auditd-conf',
    path: '/etc/audit/auditd.conf',
    name: 'auditd 主配置',
    desc: '防止篡改审计日志目录、轮转与失败策略',
    perm: 'wa',
    key: 'auditd',
    group: '审计自身保护',
  ),
  WatchPreset(
    id: 'auditd-rules',
    path: '/etc/audit/rules.d/',
    name: '审计规则目录',
    desc: '监控审计规则文件被修改或删除',
    perm: 'wa',
    key: 'auditd',
    group: '审计自身保护',
  ),
  WatchPreset(
    id: 'lastlog',
    path: '/var/log/lastlog',
    name: 'lastlog 登录记录',
    desc: '最近登录信息被清空或篡改',
    perm: 'wa',
    key: 'logins',
    group: '登录记录',
  ),
  WatchPreset(
    id: 'wtmp',
    path: '/var/log/wtmp',
    name: 'wtmp 成功登录记录',
    desc: '登录/登出记录被删除或篡改',
    perm: 'wa',
    key: 'logins',
    group: '登录记录',
  ),
  WatchPreset(
    id: 'btmp',
    path: '/var/log/btmp',
    name: 'btmp 失败登录记录',
    desc: '暴力破解失败记录被清除',
    perm: 'wa',
    key: 'logins',
    group: '登录记录',
  ),
  WatchPreset(
    id: 'docker-conf',
    path: '/etc/docker/',
    name: 'Docker 配置目录',
    desc: 'daemon.json、证书与配置变更',
    perm: 'wa',
    key: 'container',
    group: '容器与编排（按需选择）',
  ),
  WatchPreset(
    id: 'docker-sock',
    path: '/var/run/docker.sock',
    name: 'Docker Socket',
    desc: 'Docker API socket 属性与访问权限变更',
    perm: 'wa',
    key: 'container',
    group: '容器与编排（按需选择）',
  ),
  WatchPreset(
    id: 'containerd',
    path: '/etc/containerd/',
    name: 'containerd 配置目录',
    desc: 'containerd config.toml 等变更',
    perm: 'wa',
    key: 'container',
    group: '容器与编排（按需选择）',
  ),
  WatchPreset(
    id: 'k8s',
    path: '/etc/kubernetes/',
    name: 'Kubernetes 配置目录',
    desc: 'kubelet、apiserver、kubeconfig 与 PKI 变更',
    perm: 'wa',
    key: 'k8s',
    group: '容器与编排（按需选择）',
  ),
];

final List<String> kDefaultWatchIds = <String>[
  for (final w in kWatchPresets)
    if (w.key != 'logins' && w.group != '容器与编排（按需选择）') w.id,
];

const List<SyscallGroup> kSyscallGroups = <SyscallGroup>[
  SyscallGroup(
    id: 'time',
    label: '时间修改',
    desc: 'adjtimex / settimeofday / clock_settime，防止篡改日志时间线',
    key: 'time-change',
  ),
  SyscallGroup(
    id: 'locale',
    label: '主机名与域名',
    desc: 'sethostname / setdomainname，检测系统标识变更',
    key: 'system-locale',
  ),
  SyscallGroup(
    id: 'identity',
    label: '身份切换与提权',
    desc: 'setuid/setgid 等系统调用 + execve 时 uid!=euid 或 gid!=egid（setuid 程序）',
    key: 'identity',
  ),
  SyscallGroup(
    id: 'perm',
    label: '权限与属性修改',
    desc: 'chmod / chown / xattr，按交互用户（auid>=1000）过滤降低守护进程噪声',
    key: 'perm_mod',
  ),
  SyscallGroup(
    id: 'delete',
    label: '文件删除与重命名',
    desc: 'unlink / unlinkat / rename / renameat，按交互用户过滤',
    key: 'delete',
  ),
  SyscallGroup(
    id: 'privileged',
    label: '特权命令执行',
    desc: '对 sudo、su、passwd 等二进制执行做 path + perm=x 监控（路径可编辑）',
    key: 'privileged',
  ),
  SyscallGroup(
    id: 'modules',
    label: '内核模块加载/卸载',
    desc: 'init_module / finit_module / delete_module，检测内核 rootkit',
    key: 'modules',
  ),
  SyscallGroup(
    id: 'mount',
    label: '挂载与卸载',
    desc: 'mount / umount2，按交互用户过滤',
    key: 'mount',
  ),
  SyscallGroup(
    id: 'ptrace',
    label: '进程跟踪与命名空间',
    desc: 'ptrace / unshare / setns，排查进程注入、容器逃逸与调试行为',
    key: 'ptrace',
  ),
];

final List<String> kDefaultSyscallIds = <String>[
  for (final g in kSyscallGroups)
    if (g.id != 'ptrace') g.id,
];

final AuditInput kDefaultAuditInput = AuditInput(
  arch: AuditArch.x86_64,
  backlog: 8192,
  failureMode: 1,
  rateLimit: 0,
  backlogWait: 60000,
  clearRules: true,
  loginuidImmutable: true,
  lockRules: false,
  watchIds: kDefaultWatchIds,
  customWatches: const <CustomWatch>[],
  syscallIds: kDefaultSyscallIds,
  privilegedPaths: kDefaultPrivilegedPaths,
  customRules: '',
);

const List<ArchOption> kArchOptions = <ArchOption>[
  ArchOption(value: AuditArch.x86_64, label: 'x86_64（b64 + b32 兼容）'),
  ArchOption(value: AuditArch.x86_64B64, label: 'x86_64（仅 b64）'),
  ArchOption(value: AuditArch.aarch64, label: 'aarch64 / arm64（仅 b64）'),
];

final List<String> _allWatchIds = <String>[for (final w in kWatchPresets) w.id];
final List<String> _allSyscallIds = <String>[
  for (final g in kSyscallGroups) g.id,
];

final List<AuditPreset> kAuditPresets = <AuditPreset>[
  const AuditPreset(
    key: 'baseline',
    label: '安全基线（推荐）',
    patch: AuditInputPatch(),
  ),
  const AuditPreset(
    key: 'minimal',
    label: '最小化（身份与提权）',
    patch: AuditInputPatch(
      watchIds: <String>[
        'passwd',
        'shadow',
        'group',
        'gshadow',
        'sudoers',
        'sudoers-d',
      ],
      syscallIds: <String>['identity'],
      backlog: 8192,
      lockRules: false,
    ),
  ),
  AuditPreset(
    key: 'compliance',
    label: '等保 / OSPP 合规加固',
    patch: AuditInputPatch(
      watchIds: _allWatchIds
          .where(
            (id) => !<String>[
              'docker-conf',
              'docker-sock',
              'containerd',
              'k8s',
            ].contains(id),
          )
          .toList(),
      syscallIds: _allSyscallIds,
      backlog: 32768,
      lockRules: true,
    ),
  ),
  AuditPreset(
    key: 'container',
    label: '容器 / K8s 宿主机',
    patch: AuditInputPatch(
      watchIds: <String>[
        ...kDefaultWatchIds,
        'docker-conf',
        'docker-sock',
        'containerd',
        'k8s',
      ],
      syscallIds: _allSyscallIds,
      backlog: 32768,
      lockRules: false,
    ),
  ),
  AuditPreset(
    key: 'incident',
    label: '入侵排查（高强度）',
    patch: AuditInputPatch(
      watchIds: <String>[...kDefaultWatchIds, 'lastlog', 'wtmp', 'btmp'],
      syscallIds: _allSyscallIds,
      backlog: 65536,
      lockRules: true,
    ),
  ),
];

const Map<RiskLevel, String> kAuditRiskLabel = <RiskLevel, String>{
  RiskLevel.high: '高',
  RiskLevel.medium: '中',
  RiskLevel.low: '低',
};

const List<String> kAuditNotes = <String>[
  '规则文件建议保存为 /etc/audit/rules.d/audit.rules 后执行 sudo augenrules --load；老系统或未启用 augenrules 时可直接写入 /etc/audit/audit.rules 并重启 auditd。',
  'watch 与 path 规则引用的路径必须真实存在，否则规则加载会失败；部署步骤会自动生成路径存在性检查命令。',
  '目录 watch 不会递归监控子目录，子目录需要单独添加。',
  'auditd 的 watch 规则与同一路径的 syscall 规则可能重复告警，请避免对同一路径同时配置 -w 与 -a always,exit -F path=...。',
  '-e 2 锁定规则后需重启系统才能修改审计规则；调试完成、确认规则无误后再启用。',
  'backlog 缓冲区与 -r 速率限制会影响审计完整性：事件速率过高时内核会丢弃告警，建议配合日志监控。',
  '定期使用 aureport / ausearch 检查审计日志，并将日志转发到远程 syslog 或 SIEM，防止本地日志被篡改。',
];

List<String> archList(AuditArch arch) {
  return arch == AuditArch.x86_64 ? <String>['b64', 'b32'] : <String>['b64'];
}

String archLabel(AuditArch arch) {
  for (final x in kArchOptions) {
    if (x.value == arch) return x.label;
  }
  return 'x86_64（b64 + b32 兼容）';
}

AuditInput applyAuditPatch(AuditInput base, AuditPreset preset) {
  return preset.patch.apply(base);
}

/// 解析特权命令路径列表（每行一个，忽略空行与 # 注释）
ParsedPrivilegedPaths parsePrivilegedPaths(String input) {
  final paths = <String>[];
  final invalid = <String>[];
  final dup = <String>[];
  final seen = <String>{};
  for (final raw in input.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (!line.startsWith('/') || RegExp(r'\s').hasMatch(line)) {
      invalid.add(line);
      continue;
    }
    if (seen.contains(line)) {
      dup.add(line);
      continue;
    }
    seen.add(line);
    paths.add(line);
  }
  return ParsedPrivilegedPaths(paths: paths, invalid: invalid, dup: dup);
}

/// 校验输入, 返回错误与警告列表
List<AuditIssue> validateAuditInput(AuditInput inp) {
  final issues = <AuditIssue>[];
  void err(String text, [Map<String, Object?>? vars]) {
    issues.add(AuditIssue(level: IssueLevel.error, text: text, vars: vars));
  }

  void warn(String text, [Map<String, Object?>? vars]) {
    issues.add(AuditIssue(level: IssueLevel.warning, text: text, vars: vars));
  }

  if (inp.backlog < 64 || inp.backlog > 4194304) {
    err('backlog 缓冲区（-b）必须是 64 到 4194304 之间的整数');
  }
  if (!<int>[0, 1, 2].contains(inp.failureMode)) {
    err('失败模式（-f）只能为 0、1 或 2');
  }
  if (inp.rateLimit < 0 || inp.rateLimit > 10000) {
    err('消息速率限制（-r）必须是 0 到 10000 之间的整数（0 表示不限制）');
  }
  if (inp.backlogWait < 0 || inp.backlogWait > 3600000) {
    err('backlog 等待时间必须是 0 到 3600000 之间的整数（毫秒）');
  }

  // 自定义 watch 校验
  final watchPaths = <String>{};
  for (final w in kWatchPresets) {
    if (inp.watchIds.contains(w.id)) watchPaths.add(w.path);
  }
  for (final w in inp.customWatches) {
    final path = w.path.trim();
    if (path.isEmpty) {
      err('自定义 watch 路径不能为空');
    } else if (!path.startsWith('/') || RegExp(r'\s').hasMatch(path)) {
      err('自定义 watch 路径必须以 / 开头且不能包含空白字符：{path}', {'path': path});
    } else if (watchPaths.contains(path)) {
      err('watch 路径重复：{path}', {'path': path});
    } else {
      watchPaths.add(path);
    }
    final perm = w.perm.trim();
    if (!RegExp(r'^[rwxa]+$').hasMatch(perm) ||
        perm.split('').toSet().length != perm.length) {
      err('自定义 watch 权限无效（仅支持 r、w、x、a 的组合且不能重复）：{perm}', {
        'perm': perm.isEmpty ? '(empty)' : perm,
      });
    }
    final key = w.key.trim();
    if (!RegExp(r'^[A-Za-z0-9_.-]+$').hasMatch(key)) {
      err('自定义 watch key 无效（仅允许字母、数字、下划线、点号和连字符）：{key}', {
        'key': key.isEmpty ? '(empty)' : key,
      });
    }
  }

  // 特权命令路径校验
  if (inp.syscallIds.contains('privileged')) {
    final parsed = parsePrivilegedPaths(inp.privilegedPaths);
    for (final bad in parsed.invalid) {
      err('特权命令路径必须是绝对路径且不能包含空白字符：{path}', {'path': bad});
    }
    for (final d in parsed.dup) {
      err('特权命令路径重复：{path}', {'path': d});
    }
    if (parsed.paths.isEmpty && parsed.invalid.isEmpty) {
      warn('已选择特权命令执行规则，但特权命令路径列表为空，不会生成 path + perm=x 规则');
    } else if (parsed.paths.isNotEmpty) {
      warn(
        '特权命令执行规则通过 path + perm=x 监控，要求列表中每个二进制路径都真实存在；部署前请按部署步骤中的路径检查结果注释或删除缺失项，否则规则加载可能失败。',
      );
    }
  }

  // 自定义规则校验
  for (final raw in inp.customRules.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (RegExp(r'^-D(\s|$)').hasMatch(line) ||
        RegExp(r'^-e\s+2(\s|$)').hasMatch(line)) {
      err('自定义规则不要重复添加 -D 或 -e 2');
      continue;
    }
    if (!RegExp(r'^-(w|a|A|W)(\s|$)').hasMatch(line)) {
      err('自定义规则仅支持 -w、-a、-A、-W 开头的 auditctl 语法：{line}', {'line': line});
    }
  }

  if (!inp.clearRules) {
    warn('未启用开头 -D 清空已有规则：重复加载可能产生重复规则或冲突');
  }
  if (!inp.loginuidImmutable) {
    warn('未启用 --loginuid-immutable：登录审计 UID 可能被篡改');
  }
  if (inp.lockRules) {
    warn('已启用 -e 2 锁定规则：修改规则需重启系统，调试阶段请谨慎开启');
  }
  if (inp.failureMode == 2) {
    warn('失败模式设为 2（panic）：缓冲区满会导致内核崩溃，生产环境请谨慎');
  }
  if (inp.rateLimit > 0) {
    warn('已设置消息速率限制 -r {rate}：超出速率的审计事件会被内核丢弃，可能影响审计完整性', {
      'rate': inp.rateLimit,
    });
  }
  if (inp.watchIds.isEmpty && inp.customWatches.isEmpty) {
    warn('未选择任何 watch 规则');
  }
  if (inp.syscallIds.isEmpty) {
    warn('未选择任何系统调用规则');
  }

  return issues;
}

const String _auidFilter = '-F auid>=1000 -F auid!=4294967295';

List<String> _syscallLines(
  String groupId,
  List<String> archs,
  List<String> privilegedPaths,
) {
  final out = <String>[];
  void each(void Function(String a) fn) {
    for (final a in archs) {
      fn(a);
    }
  }

  switch (groupId) {
    case 'time':
      each(
        (a) => out.add(
          '-a always,exit -F arch=$a -S adjtimex -S settimeofday -S clock_settime -k time-change',
        ),
      );
      break;
    case 'locale':
      each(
        (a) => out.add(
          '-a always,exit -F arch=$a -S sethostname -S setdomainname -k system-locale',
        ),
      );
      break;
    case 'identity':
      each((a) {
        out.add(
          '-a always,exit -F arch=$a -S setuid -S setgid -S setreuid -S setregid -S setresuid -S setresgid $_auidFilter -k identity',
        );
        out.add(
          '-a always,exit -F arch=$a -S execve -C uid!=euid -F euid=0 -k setuid',
        );
        out.add(
          '-a always,exit -F arch=$a -S execve -C gid!=egid -F egid=0 -k setgid',
        );
      });
      break;
    case 'perm':
      each((a) {
        out.add(
          '-a always,exit -F arch=$a -S chmod -S fchmod -S fchmodat -S chown -S fchown -S fchownat -S lchown $_auidFilter -k perm_mod',
        );
        out.add(
          '-a always,exit -F arch=$a -S setxattr -S lsetxattr -S fsetxattr -S removexattr -S lremovexattr -S fremovexattr $_auidFilter -k xattr',
        );
      });
      break;
    case 'delete':
      each(
        (a) => out.add(
          '-a always,exit -F arch=$a -S unlink -S unlinkat -S rename -S renameat $_auidFilter -k delete',
        ),
      );
      break;
    case 'privileged':
      for (final p in privilegedPaths) {
        out.add(
          '-a always,exit -F path=$p -F perm=x $_auidFilter -k privileged',
        );
      }
      break;
    case 'modules':
      each(
        (a) => out.add(
          '-a always,exit -F arch=$a -S init_module -S finit_module -S delete_module -k modules',
        ),
      );
      break;
    case 'mount':
      each(
        (a) => out.add(
          '-a always,exit -F arch=$a -S mount -S umount2 $_auidFilter -k mount',
        ),
      );
      break;
    case 'ptrace':
      each(
        (a) => out.add(
          '-a always,exit -F arch=$a -S ptrace -S unshare -S setns $_auidFilter -k ptrace',
        ),
      );
      break;
    default:
      break;
  }
  return out;
}

/// 生成完整的 audit.rules 文本
String buildAuditRules(AuditInput inp) {
  final lines = <String>[];
  lines.add('# /etc/audit/rules.d/audit.rules');
  lines.add('# 由 GeekIt 极客在线工具箱「auditd 审计规则生成器」生成');
  lines.add('# 架构：${archLabel(inp.arch)}');
  lines.add('# 加载：sudo augenrules --load && sudo auditctl -l');
  lines.add('# 注意：watch 与 path 规则引用的路径必须真实存在，否则加载会失败');

  lines.add('# ===== 全局控制 =====');
  if (inp.clearRules) lines.add('-D');
  lines.add('-b ${inp.backlog}');
  lines.add('-f ${inp.failureMode}');
  lines.add('-r ${inp.rateLimit}');
  lines.add('--backlog_wait_time ${inp.backlogWait}');
  if (inp.loginuidImmutable) lines.add('--loginuid-immutable');

  lines.add('# ===== 文件与目录监控（watch） =====');
  for (final id in inp.watchIds) {
    final w = kWatchPresets.where((x) => x.id == id).firstOrNull;
    if (w != null) {
      lines.add('-w ${w.path} -p ${w.perm} -k ${w.key}');
    }
  }
  for (final w in inp.customWatches) {
    final path = w.path.trim();
    if (path.isEmpty) continue;
    lines.add('-w $path -p ${w.perm.trim()} -k ${w.key.trim()}');
  }

  lines.add('# ===== 系统调用与特权命令监控 =====');
  final archs = archList(inp.arch);
  final privPaths = inp.syscallIds.contains('privileged')
      ? parsePrivilegedPaths(inp.privilegedPaths).paths
      : <String>[];
  for (final id in inp.syscallIds) {
    final g = kSyscallGroups.where((x) => x.id == id).firstOrNull;
    if (g == null) continue;
    lines.add('# ${g.label}');
    lines.addAll(_syscallLines(g.id, archs, privPaths));
  }

  final customLines = inp.customRules
      .split(RegExp(r'\r?\n'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (customLines.isNotEmpty) {
    lines.add('# ===== 自定义规则 =====');
    lines.addAll(customLines);
  }

  if (inp.lockRules) lines.add('-e 2');
  return lines.join('\n');
}

/// 收集需要在部署前检查存在的路径
List<String> collectCheckPaths(AuditInput inp) {
  final out = <String>[];
  final seen = <String>{};
  void add(String p) {
    final path = p.trim();
    if (path.isEmpty || seen.contains(path)) return;
    seen.add(path);
    out.add(path);
  }

  for (final id in inp.watchIds) {
    final w = kWatchPresets.where((x) => x.id == id).firstOrNull;
    if (w != null) add(w.path);
  }
  for (final w in inp.customWatches) {
    add(w.path);
  }
  if (inp.syscallIds.contains('privileged')) {
    for (final p in parsePrivilegedPaths(inp.privilegedPaths).paths) {
      add(p);
    }
  }
  return out;
}

/// 生成部署与验证命令
String buildDeployCommands(AuditInput inp) {
  final lines = <String>[];
  final paths = collectCheckPaths(inp);
  if (paths.isNotEmpty) {
    lines.add('# 1. 检查 watch 与 path 规则引用的路径是否存在（输出 MISS 的路径需在规则中注释或删除）');
    lines.add(
      'for p in ${paths.join(' ')}; do if [ -e "\$p" ]; then echo "OK   \$p"; else echo "MISS \$p"; fi; done',
    );
  } else {
    lines.add('# 1. 当前规则未引用任何 watch / path 路径，跳过路径检查');
  }
  lines.add('# 2. 备份现有规则文件');
  lines.add(
    'sudo cp -a /etc/audit/rules.d/audit.rules /etc/audit/rules.d/audit.rules.bak.\$(date +%F) 2>/dev/null || true',
  );
  lines.add('# 3. 保存生成的规则并加载');
  lines.add(
    'sudo install -m 0640 -o root -g root audit.rules /etc/audit/rules.d/audit.rules',
  );
  lines.add('sudo augenrules --check');
  lines.add('sudo augenrules --load');
  lines.add(
    '# 4. 确认规则已加载（老系统未启用 augenrules 时可写入 /etc/audit/audit.rules 并重启 auditd）',
  );
  lines.add('sudo auditctl -l');
  lines.add('sudo auditctl -s');
  lines.add('# 5. 验证审计日志是否产生');
  lines.add('sudo ausearch -k privileged -ts recent | tail -n 20');
  if (inp.lockRules) {
    lines.add('# 注意：已启用 -e 2 锁定规则，修改规则后需重启系统才能重新加载');
  }
  return lines.join('\n');
}

/// 生成常用查询命令
String buildQueryCommands(AuditInput inp) {
  final keys = <String>{};
  for (final id in inp.watchIds) {
    final w = kWatchPresets.where((x) => x.id == id).firstOrNull;
    if (w != null) keys.add(w.key);
  }
  for (final w in inp.customWatches) {
    if (w.key.trim().isNotEmpty) keys.add(w.key.trim());
  }
  for (final id in inp.syscallIds) {
    final g = kSyscallGroups.where((x) => x.id == id).firstOrNull;
    if (g != null) keys.add(g.key);
  }
  final lines = <String>[];
  if (keys.contains('privileged')) {
    lines.add('# 查看特权命令执行记录');
    lines.add('sudo ausearch -k privileged -ts today | aureport -f -i');
  }
  if (keys.contains('identity')) {
    lines.add('# 查看身份与提权相关事件');
    lines.add('sudo ausearch -k identity -ts today -i');
  }
  if (keys.contains('time-change')) {
    lines.add('# 查看时间修改事件');
    lines.add('sudo ausearch -k time-change -ts today -i');
  }
  if (keys.contains('delete')) {
    lines.add('# 查看文件删除与重命名事件');
    lines.add('sudo ausearch -k delete -ts today -i');
  }
  if (keys.contains('logins')) {
    lines.add('# 查看登录记录相关事件');
    lines.add('sudo ausearch -k logins -ts today -i');
  }
  lines.add('# 汇总全部规则命中');
  lines.add('sudo aureport -k --summary');
  lines.add('sudo aureport -x --summary');
  lines.add('# 实时跟踪审计日志');
  lines.add('sudo tail -f /var/log/audit/audit.log');
  lines.add('# 查询被拒绝的操作（EPERM）');
  lines.add('sudo ausearch -m EPERM -ts today');
  lines.add('# 统计登录失败');
  lines.add('sudo aureport -l --failed --summary');
  return lines.join('\n');
}

/// 安全风险检查
List<AuditRisk> checkAuditRisks(AuditInput inp) {
  final risks = <AuditRisk>[];
  if (inp.failureMode == 2) {
    risks.add(
      const AuditRisk(
        level: RiskLevel.high,
        text: '失败模式 2（panic）会让内核在审计缓冲区满时崩溃，生产环境请改为 1',
      ),
    );
  }
  if (inp.watchIds.isEmpty &&
      inp.customWatches.isEmpty &&
      inp.syscallIds.isEmpty) {
    risks.add(
      const AuditRisk(
        level: RiskLevel.high,
        text: '未配置任何 watch 或系统调用规则，加载后不会监控任何行为',
      ),
    );
  }
  if (!inp.clearRules) {
    risks.add(
      const AuditRisk(
        level: RiskLevel.medium,
        text: '未在开头添加 -D 清空已有规则，重复加载会叠加规则并产生重复告警',
      ),
    );
  }
  if (!inp.loginuidImmutable) {
    risks.add(
      const AuditRisk(
        level: RiskLevel.medium,
        text: '未固定 loginuid，攻击者可能篡改审计会话 UID 以掩盖来源',
      ),
    );
  }
  if (inp.rateLimit > 0) {
    risks.add(
      const AuditRisk(
        level: RiskLevel.medium,
        text: '启用了消息速率限制，超出速率的审计事件会被内核丢弃',
      ),
    );
  }
  if (inp.lockRules) {
    risks.add(
      const AuditRisk(
        level: RiskLevel.low,
        text: '已启用 -e 2 锁定规则，后续修改需重启系统才能生效',
      ),
    );
  }
  if (inp.syscallIds.contains('privileged')) {
    risks.add(
      const AuditRisk(
        level: RiskLevel.low,
        text: '特权命令 path 规则要求二进制路径真实存在，部署前请先执行路径检查',
      ),
    );
  }
  if (inp.backlog < 8192) {
    risks.add(
      const AuditRisk(
        level: RiskLevel.low,
        text: 'backlog 缓冲区小于 8192，突发审计事件时可能丢弃记录',
      ),
    );
  }
  return risks;
}

RiskLevel overallAuditRisk(List<AuditRisk> risks) {
  if (risks.any((x) => x.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((x) => x.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}
