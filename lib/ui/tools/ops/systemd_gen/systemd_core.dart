// Systemd Unit 生成器：按表单生成 .service 文件与安装命令。
enum SystemdType { simple, forking, oneshot, notify, idle }

enum RestartPolicy { no, onFailure, always, onAbnormal }

extension RestartPolicyX on RestartPolicy {
  String get value => switch (this) {
    RestartPolicy.no => 'no',
    RestartPolicy.onFailure => 'on-failure',
    RestartPolicy.always => 'always',
    RestartPolicy.onAbnormal => 'on-abnormal',
  };

  static RestartPolicy parse(String v) => switch (v) {
    'on-failure' => RestartPolicy.onFailure,
    'always' => RestartPolicy.always,
    'on-abnormal' => RestartPolicy.onAbnormal,
    _ => RestartPolicy.no,
  };
}

extension SystemdTypeX on SystemdType {
  String get value => name;
}

class SystemdConfig {
  const SystemdConfig({
    required this.name,
    required this.description,
    required this.type,
    required this.user,
    required this.group,
    required this.workdir,
    required this.execStart,
    required this.execStop,
    required this.execReload,
    required this.envFile,
    required this.after,
    required this.env,
    required this.restart,
    required this.restartSec,
    required this.timeoutStopSec,
    required this.limitNofile,
    required this.wantedBy,
  });

  final String name;
  final String description;
  final SystemdType type;
  final String user;
  final String group;
  final String workdir;
  final String execStart;
  final String execStop;
  final String execReload;
  final String envFile;
  final String after;
  final String env;
  final RestartPolicy restart;
  final String restartSec;
  final String timeoutStopSec;
  final String limitNofile;
  final String wantedBy;

  SystemdConfig copyWith({
    String? name,
    String? description,
    SystemdType? type,
    String? user,
    String? group,
    String? workdir,
    String? execStart,
    String? execStop,
    String? execReload,
    String? envFile,
    String? after,
    String? env,
    RestartPolicy? restart,
    String? restartSec,
    String? timeoutStopSec,
    String? limitNofile,
    String? wantedBy,
  }) => SystemdConfig(
    name: name ?? this.name,
    description: description ?? this.description,
    type: type ?? this.type,
    user: user ?? this.user,
    group: group ?? this.group,
    workdir: workdir ?? this.workdir,
    execStart: execStart ?? this.execStart,
    execStop: execStop ?? this.execStop,
    execReload: execReload ?? this.execReload,
    envFile: envFile ?? this.envFile,
    after: after ?? this.after,
    env: env ?? this.env,
    restart: restart ?? this.restart,
    restartSec: restartSec ?? this.restartSec,
    timeoutStopSec: timeoutStopSec ?? this.timeoutStopSec,
    limitNofile: limitNofile ?? this.limitNofile,
    wantedBy: wantedBy ?? this.wantedBy,
  );
}

class SystemdTemplate {
  const SystemdTemplate(this.key, this.label, this.desc, this.build);
  final String key;
  final String label;
  final String desc;
  final SystemdConfig Function() build;
}

const SystemdConfig kDefaultSystemdConfig = SystemdConfig(
  name: 'myapp',
  description: 'My Application',
  type: SystemdType.simple,
  user: 'www',
  group: 'www',
  workdir: '/opt/myapp',
  execStart: '/usr/local/bin/myapp --config /etc/myapp/config.yml',
  execStop: '',
  execReload: '',
  envFile: '/etc/myapp/env',
  after: 'network.target network-online.target',
  env: '',
  restart: RestartPolicy.onFailure,
  restartSec: '5',
  timeoutStopSec: '30',
  limitNofile: '65536',
  wantedBy: 'multi-user.target',
);

const List<SystemdTemplate> kSystemdTemplates = <SystemdTemplate>[
  SystemdTemplate('node', 'Node / Java 应用', '前台常驻进程，自动重启', _nodeTemplate),
  SystemdTemplate('python', 'Python 脚本服务', 'venv 里的入口脚本', _pythonTemplate),
  SystemdTemplate('oneshot', '一次性任务', '挂载、初始化、备份脚本', _oneshotTemplate),
];

SystemdConfig _nodeTemplate() => kDefaultSystemdConfig;

SystemdConfig _pythonTemplate() => kDefaultSystemdConfig.copyWith(
  name: 'myscript',
  description: 'My Python Service',
  user: 'app',
  group: 'app',
  workdir: '/opt/myscript',
  execStart: '/opt/myscript/.venv/bin/python -u /opt/myscript/main.py',
  envFile: '-/etc/myscript/env',
  after: 'network.target',
  env: 'PYTHONUNBUFFERED=1\nTZ=Asia/Shanghai',
  restartSec: '10',
  limitNofile: '32768',
);

SystemdConfig _oneshotTemplate() => kDefaultSystemdConfig.copyWith(
  name: 'init-data',
  description: 'Initialize data volume',
  type: SystemdType.oneshot,
  user: 'root',
  group: 'root',
  workdir: '/usr/local/bin',
  execStart: '/usr/local/bin/init-data.sh',
  envFile: '',
  after: 'local-fs.target network.target',
  restart: RestartPolicy.no,
  restartSec: '',
  timeoutStopSec: '120',
  limitNofile: '',
);

SystemdConfig systemdTemplateConfig(String key) =>
    kSystemdTemplates.firstWhere((t) => t.key == key).build();

/// 规范化服务名（补 .service 后缀，非法字符替换为 -）。
String systemdUnitName(String name) {
  final trimmed = name.trim();
  final base = trimmed.isEmpty ? 'myapp' : trimmed;
  final raw = base.replaceAll(RegExp(r'[^A-Za-z0-9@._-]'), '-');
  return raw.endsWith('.service') ? raw : '$raw.service';
}

/// 去 `.service` 后缀的短名，用于 systemctl 参数。
String systemdServiceShortName(String name) =>
    systemdUnitName(name).replaceFirst(RegExp(r'\.service$'), '');

List<String> validateSystemd(SystemdConfig cfg) {
  final errors = <String>[];
  if (cfg.name.trim().isEmpty) errors.add('服务名不能为空');
  if (cfg.description.trim().isEmpty) errors.add('Description 不能为空');
  final exec = cfg.execStart.trim();
  if (exec.isEmpty) {
    errors.add('ExecStart 不能为空');
  } else if (!exec.startsWith('/')) {
    errors.add('ExecStart 必须使用绝对路径');
  }
  if (cfg.type == SystemdType.oneshot && cfg.restart != RestartPolicy.no) {
    errors.add('Type=oneshot 不建议配置 Restart (会与服务语义冲突)');
  }
  if (cfg.type == SystemdType.forking && !exec.contains('daemon')) {
    errors.add('Type=forking 要求程序自己能 fork 到后台 (老程序 daemonize)');
  }
  final limit = cfg.limitNofile.trim();
  if (limit.isNotEmpty && !RegExp(r'^\d+(:\d+)?$').hasMatch(limit)) {
    errors.add('LimitNOFILE 必须是数字或 软限:硬限');
  }
  final rs = cfg.restartSec.trim();
  if (rs.isNotEmpty && !RegExp(r'^\d+(s|min)?$').hasMatch(rs)) {
    errors.add('RestartSec 必须是秒数或带 s / min 的时长');
  }
  return errors;
}

String buildSystemdUnitFile(SystemdConfig cfg) {
  final lines = <String>[];
  lines.add('[Unit]');
  final desc = cfg.description.trim();
  lines.add(
    'Description=${desc.isEmpty ? systemdServiceShortName(cfg.name) : desc}',
  );
  if (cfg.after.trim().isNotEmpty) lines.add('After=${cfg.after.trim()}');
  lines.add('Wants=network-online.target');
  lines.add('');
  lines.add('[Service]');
  lines.add('Type=${cfg.type.value}');
  if (cfg.user.trim().isNotEmpty) lines.add('User=${cfg.user.trim()}');
  if (cfg.group.trim().isNotEmpty) lines.add('Group=${cfg.group.trim()}');
  if (cfg.workdir.trim().isNotEmpty) {
    lines.add('WorkingDirectory=${cfg.workdir.trim()}');
  }
  if (cfg.envFile.trim().isNotEmpty) {
    lines.add('EnvironmentFile=${cfg.envFile.trim()}');
  }
  for (final line
      in cfg.env.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty)) {
    lines.add('Environment="${line.replaceAll('"', r'\"')}"');
  }
  lines.add('ExecStart=${cfg.execStart.trim()}');
  if (cfg.execStop.trim().isNotEmpty) {
    lines.add('ExecStop=${cfg.execStop.trim()}');
  }
  if (cfg.execReload.trim().isNotEmpty) {
    lines.add('ExecReload=${cfg.execReload.trim()}');
  }
  lines.add('Restart=${cfg.restart.value}');
  if (cfg.restartSec.trim().isNotEmpty) {
    lines.add('RestartSec=${cfg.restartSec.trim()}');
  }
  if (cfg.timeoutStopSec.trim().isNotEmpty) {
    lines.add('TimeoutStopSec=${cfg.timeoutStopSec.trim()}');
  }
  if (cfg.limitNofile.trim().isNotEmpty) {
    lines.add('LimitNOFILE=${cfg.limitNofile.trim()}');
  }
  if (cfg.type == SystemdType.oneshot) lines.add('RemainAfterExit=yes');
  lines.add('StandardOutput=journal');
  lines.add('StandardError=journal');
  lines.add('');
  lines.add('[Install]');
  final wanted = cfg.wantedBy.trim();
  lines.add('WantedBy=${wanted.isEmpty ? 'multi-user.target' : wanted}');
  return '${lines.join('\n')}\n';
}

String buildSystemdInstallCommands(SystemdConfig cfg) {
  final unit = systemdUnitName(cfg.name);
  final short = systemdServiceShortName(cfg.name);
  final unitFile = buildSystemdUnitFile(cfg).trimRight();
  return '${<String>['# 1. 写入 unit 文件 (改完必须 daemon-reload)', "sudo tee /etc/systemd/system/$unit > /dev/null <<'EOF'", unitFile, 'EOF', '', '# 2. 重载并设为开机自启 + 立即启动', 'sudo systemctl daemon-reload', 'sudo systemctl enable --now $unit', '', '# 3. 查看状态与最近日志', 'sudo systemctl status $short --no-pager', 'journalctl -u $short -n 50 --no-pager', '', '# 4. 修改配置后重新加载', 'sudo systemctl daemon-reload && sudo systemctl restart $short'].join('\n')}\n';
}
