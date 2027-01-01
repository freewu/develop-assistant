// Docker daemon.json 生成器：纯 Dart 逻辑层（输入类型、预设、校验、配置 / 命令生成、风险检查）。
import 'dart:convert';

enum RiskLevel { high, medium, low }

enum StorageDriver {
  unset(''),
  overlay2('overlay2'),
  btrfs('btrfs'),
  zfs('zfs'),
  vfs('vfs');

  const StorageDriver(this.wire);

  /// 写入 daemon.json 的原始字符串（未指定为空串）。
  final String wire;
}

enum CgroupDriver {
  unset(''),
  systemd('systemd'),
  cgroupfs('cgroupfs');

  const CgroupDriver(this.wire);

  final String wire;
}

enum LogDriver {
  jsonFile('json-file'),
  local('local'),
  journald('journald'),
  syslog('syslog'),
  none('none');

  const LogDriver(this.wire);

  final String wire;
}

class DockerDaemonInput {
  const DockerDaemonInput({
    required this.dataRoot,
    required this.storageDriver,
    required this.cgroupDriver,
    required this.logDriver,
    required this.maxSize,
    required this.maxFile,
    required this.liveRestore,
    required this.bip,
    required this.fixedCidr,
    required this.addressPoolBase,
    required this.addressPoolSize,
    required this.disableBridge,
    required this.iptables,
    required this.ipForward,
    required this.ipMasq,
    required this.userlandProxy,
    required this.registryMirrors,
    required this.insecureRegistries,
    required this.dns,
    required this.dnsSearch,
    required this.maxConcurrentDownloads,
    required this.maxConcurrentUploads,
    required this.metricsAddr,
    required this.noNewPrivileges,
    required this.enableUlimits,
    required this.ulimits,
    required this.experimental,
  });

  final String dataRoot;
  final StorageDriver storageDriver;
  final CgroupDriver cgroupDriver;
  final LogDriver logDriver;
  final String maxSize;
  final String maxFile;
  final bool liveRestore;
  final String bip;
  final String fixedCidr;
  final String addressPoolBase;
  final String addressPoolSize;
  final bool disableBridge;
  final bool iptables;
  final bool ipForward;
  final bool ipMasq;
  final bool userlandProxy;
  final String registryMirrors;
  final String insecureRegistries;
  final String dns;
  final String dnsSearch;
  final String maxConcurrentDownloads;
  final String maxConcurrentUploads;
  final String metricsAddr;
  final bool noNewPrivileges;
  final bool enableUlimits;
  final String ulimits;
  final bool experimental;

  DockerDaemonInput copyWith({
    String? dataRoot,
    StorageDriver? storageDriver,
    CgroupDriver? cgroupDriver,
    LogDriver? logDriver,
    String? maxSize,
    String? maxFile,
    bool? liveRestore,
    String? bip,
    String? fixedCidr,
    String? addressPoolBase,
    String? addressPoolSize,
    bool? disableBridge,
    bool? iptables,
    bool? ipForward,
    bool? ipMasq,
    bool? userlandProxy,
    String? registryMirrors,
    String? insecureRegistries,
    String? dns,
    String? dnsSearch,
    String? maxConcurrentDownloads,
    String? maxConcurrentUploads,
    String? metricsAddr,
    bool? noNewPrivileges,
    bool? enableUlimits,
    String? ulimits,
    bool? experimental,
  }) {
    return DockerDaemonInput(
      dataRoot: dataRoot ?? this.dataRoot,
      storageDriver: storageDriver ?? this.storageDriver,
      cgroupDriver: cgroupDriver ?? this.cgroupDriver,
      logDriver: logDriver ?? this.logDriver,
      maxSize: maxSize ?? this.maxSize,
      maxFile: maxFile ?? this.maxFile,
      liveRestore: liveRestore ?? this.liveRestore,
      bip: bip ?? this.bip,
      fixedCidr: fixedCidr ?? this.fixedCidr,
      addressPoolBase: addressPoolBase ?? this.addressPoolBase,
      addressPoolSize: addressPoolSize ?? this.addressPoolSize,
      disableBridge: disableBridge ?? this.disableBridge,
      iptables: iptables ?? this.iptables,
      ipForward: ipForward ?? this.ipForward,
      ipMasq: ipMasq ?? this.ipMasq,
      userlandProxy: userlandProxy ?? this.userlandProxy,
      registryMirrors: registryMirrors ?? this.registryMirrors,
      insecureRegistries: insecureRegistries ?? this.insecureRegistries,
      dns: dns ?? this.dns,
      dnsSearch: dnsSearch ?? this.dnsSearch,
      maxConcurrentDownloads:
          maxConcurrentDownloads ?? this.maxConcurrentDownloads,
      maxConcurrentUploads: maxConcurrentUploads ?? this.maxConcurrentUploads,
      metricsAddr: metricsAddr ?? this.metricsAddr,
      noNewPrivileges: noNewPrivileges ?? this.noNewPrivileges,
      enableUlimits: enableUlimits ?? this.enableUlimits,
      ulimits: ulimits ?? this.ulimits,
      experimental: experimental ?? this.experimental,
    );
  }
}

class DockerRisk {
  const DockerRisk({required this.level, required this.text, this.vars});

  final RiskLevel level;
  final String text;
  final Map<String, String>? vars;
}

class DockerPreset {
  const DockerPreset({
    required this.key,
    required this.label,
    required this.desc,
    required this.patch,
  });

  final String key;
  final String label;
  final String desc;

  /// 已合并默认值的完整输入（对应原 lib.ts 的 Partial patch 叠加到默认值）。
  final DockerDaemonInput patch;
}

class ParsedCidr {
  const ParsedCidr({
    required this.ip,
    required this.prefix,
    required this.start,
    required this.end,
  });

  final String ip;
  final int prefix;
  final int start;
  final int end;
}

class Ulimit {
  const Ulimit({required this.soft, required this.hard});

  final int soft;
  final int hard;

  @override
  bool operator ==(Object other) =>
      other is Ulimit && other.soft == soft && other.hard == hard;

  @override
  int get hashCode => Object.hash(soft, hard);

  @override
  String toString() => 'Ulimit(soft: $soft, hard: $hard)';
}

const String kDaemonJsonPath = '/etc/docker/daemon.json';
const String kDefaultDataRoot = '/var/lib/docker';

/// 默认输入：对应原站默认输出（overlay2 + json-file 100m x 3 + live-restore）。
const DockerDaemonInput kDefaultDockerDaemonInput = DockerDaemonInput(
  dataRoot: '/var/lib/docker',
  storageDriver: StorageDriver.overlay2,
  cgroupDriver: CgroupDriver.unset,
  logDriver: LogDriver.jsonFile,
  maxSize: '100m',
  maxFile: '3',
  liveRestore: true,
  bip: '',
  fixedCidr: '',
  addressPoolBase: '',
  addressPoolSize: '',
  disableBridge: false,
  iptables: true,
  ipForward: true,
  ipMasq: true,
  userlandProxy: true,
  registryMirrors: '',
  insecureRegistries: '',
  dns: '',
  dnsSearch: '',
  maxConcurrentDownloads: '',
  maxConcurrentUploads: '',
  metricsAddr: '',
  noNewPrivileges: false,
  enableUlimits: false,
  ulimits: '65535:65535',
  experimental: false,
);

/// 五套场景预设。
final List<DockerPreset> kDockerDaemonPresets = <DockerPreset>[
  DockerPreset(
    key: 'prod',
    label: '生产推荐',
    desc: 'overlay2 + 日志轮转 + live-restore',
    patch: kDefaultDockerDaemonInput,
  ),
  DockerPreset(
    key: 'logrotate',
    label: '日志轮转与磁盘保护',
    desc: 'json-file 100m × 5 + live-restore',
    patch: kDefaultDockerDaemonInput.copyWith(
      logDriver: LogDriver.jsonFile,
      maxSize: '100m',
      maxFile: '5',
      liveRestore: true,
    ),
  ),
  DockerPreset(
    key: 'k8s',
    label: 'K8s 节点',
    desc: 'systemd cgroup + userland-proxy 关闭 + 地址池规划',
    patch: kDefaultDockerDaemonInput.copyWith(
      storageDriver: StorageDriver.overlay2,
      cgroupDriver: CgroupDriver.systemd,
      userlandProxy: false,
      addressPoolBase: '10.20.0.0/16',
      addressPoolSize: '24',
    ),
  ),
  DockerPreset(
    key: 'mirror',
    label: '镜像加速与日志轮转',
    desc: 'registry-mirrors + DNS + 日志轮转',
    patch: kDefaultDockerDaemonInput.copyWith(
      registryMirrors: 'https://docker.m.daocloud.io\nhttps://dockerproxy.com',
      dns: '223.5.5.5, 119.29.29.29',
      dnsSearch: 'example.internal',
    ),
  ),
  DockerPreset(
    key: 'security',
    label: '安全加固',
    desc: 'no-new-privileges + 本地日志驱动 + 指标端口',
    patch: kDefaultDockerDaemonInput.copyWith(
      logDriver: LogDriver.local,
      maxSize: '100m',
      maxFile: '5',
      noNewPrivileges: true,
      enableUlimits: true,
      ulimits: '65535:65535',
      metricsAddr: '127.0.0.1:9323',
      experimental: true,
    ),
  ),
];

const List<(StorageDriver, String)> kStorageDriverOptions =
    <(StorageDriver, String)>[
      (StorageDriver.unset, '不指定（默认 overlay2）'),
      (StorageDriver.overlay2, 'overlay2（推荐）'),
      (StorageDriver.btrfs, 'btrfs'),
      (StorageDriver.zfs, 'zfs'),
      (StorageDriver.vfs, 'vfs（无 CoW，性能差）'),
    ];

const List<(CgroupDriver, String)> kCgroupDriverOptions =
    <(CgroupDriver, String)>[
      (CgroupDriver.unset, '不指定'),
      (CgroupDriver.systemd, 'systemd（K8s / systemd 主机推荐）'),
      (CgroupDriver.cgroupfs, 'cgroupfs'),
    ];

const List<(LogDriver, String)> kLogDriverOptions = <(LogDriver, String)>[
  (LogDriver.jsonFile, 'json-file（默认）'),
  (LogDriver.local, 'local（推荐，结构化小体积）'),
  (LogDriver.journald, 'journald（写入 systemd-journald）'),
  (LogDriver.syslog, 'syslog（转发 syslog）'),
  (LogDriver.none, 'none（丢弃日志，不建议）'),
];

// ---------- 解析与地址计算辅助 ----------

final RegExp _lineBreakRe = RegExp(r'\r?\n');
final RegExp _tokenSepRe = RegExp(r'[,\s]+');

/// 按行拆分，去掉空行与首尾空白。
List<String> parseLines(String text) => text
    .split(_lineBreakRe)
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

/// 按逗号或空白拆分（DNS / 搜索域）。
List<String> parseTokens(String text) => text
    .split(_tokenSepRe)
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

final RegExp _ipv4Re = RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$');

bool isValidIPv4(String ip) {
  final m = _ipv4Re.firstMatch(ip);
  if (m == null) return false;
  for (var i = 1; i <= 4; i++) {
    final p = m.group(i)!;
    final n = int.parse(p);
    if (n < 0 || n > 255 || n.toString() != p) return false;
  }
  return true;
}

int? _ipToInt(String ip) {
  if (!isValidIPv4(ip)) return null;
  final parts = ip.split('.').map(int.parse).toList();
  return (((parts[0] << 24) & 0xffffffff) +
          (parts[1] << 16) +
          (parts[2] << 8) +
          parts[3]) &
      0xffffffff;
}

final RegExp _cidrRe = RegExp(r'^([^/]+)/(\d{1,2})$');

/// 解析 CIDR（如 172.17.0.1/16 或 10.20.0.0/16），非法返回 null。
ParsedCidr? parseCidr(String text) {
  final m = _cidrRe.firstMatch(text);
  if (m == null) return null;
  final ipText = m.group(1)!;
  final ipInt = _ipToInt(ipText);
  final prefix = int.parse(m.group(2)!);
  if (ipInt == null || prefix < 0 || prefix > 32) return null;
  final mask = prefix == 0 ? 0 : ((0xffffffff << (32 - prefix)) & 0xffffffff);
  final start = (ipInt & mask) & 0xffffffff;
  final size = prefix == 32 ? 1 : (1 << (32 - prefix));
  return ParsedCidr(
    ip: ipText,
    prefix: prefix,
    start: start,
    end: start + size - 1,
  );
}

/// inner 网段是否完全包含在 outer 网段内。
bool cidrContains(String outer, String inner) {
  final a = parseCidr(outer);
  final b = parseCidr(inner);
  if (a == null || b == null) return false;
  return b.start >= a.start && b.end <= a.end;
}

bool _rangesOverlap(ParsedCidr a, ParsedCidr b) =>
    a.start <= b.end && b.start <= a.end;

bool supportsLogRotation(LogDriver driver) =>
    driver == LogDriver.jsonFile || driver == LogDriver.local;

final RegExp _ulimitRe = RegExp(r'^(\d+)(?::(\d+))?$');

Ulimit? parseUlimit(String raw) {
  final m = _ulimitRe.firstMatch(raw.trim());
  if (m == null) return null;
  final soft = int.parse(m.group(1)!);
  final hard = m.group(2) == null ? soft : int.parse(m.group(2)!);
  if (soft > hard) return null;
  return Ulimit(soft: soft, hard: hard);
}

// ---------- 参数校验 ----------

final RegExp _maxSizeRe = RegExp(r'^\d+[kmg]$', caseSensitive: false);
final RegExp _metricsRe = RegExp(r'^[A-Za-z0-9.\-\[\]:]+:(\d{1,5})$');
final RegExp _insecureRe = RegExp(r'^[A-Za-z0-9.\-\[\]:]+(/\d{1,2})?$');
final RegExp _domainRe = RegExp(
  r'^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)*$',
);
final RegExp _httpUrlRe = RegExp(r'^https?://[^\s/]+', caseSensitive: false);
final RegExp _httpPrefixRe = RegExp(r'^https?://', caseSensitive: false);
final RegExp _positiveIntRe = RegExp(r'^[1-9]\d*$');
final RegExp _digitsOnlyRe = RegExp(r'^\d+$');
final RegExp _whitespaceRe = RegExp(r'\s');
final RegExp _ulimitsRawRe = RegExp(r'^\d+(?::\d+)?$');

/// 返回阻塞性校验错误（有错误时界面不渲染生成结果）。
List<String> validateDockerDaemon(DockerDaemonInput inp) {
  final errors = <String>[];
  final dataRoot = inp.dataRoot.trim();
  if (dataRoot.isEmpty) {
    errors.add('数据目录（data-root）不能为空');
  } else if (!dataRoot.startsWith('/')) {
    errors.add('数据目录（data-root）必须是绝对路径（以 / 开头）');
  } else if (_whitespaceRe.hasMatch(dataRoot)) {
    errors.add('数据目录（data-root）不能包含空白字符');
  }

  if (supportsLogRotation(inp.logDriver)) {
    final size = inp.maxSize.trim();
    final file = inp.maxFile.trim();
    if (size.isNotEmpty && !_maxSizeRe.hasMatch(size)) {
      errors.add('日志单文件上限 max-size 格式无效，示例：100m 或 1g');
    }
    if (file.isNotEmpty && !_positiveIntRe.hasMatch(file)) {
      errors.add('日志保留文件数 max-file 必须为正整数');
    }
  }

  final bip = inp.bip.trim();
  final fixed = inp.fixedCidr.trim();
  if (inp.disableBridge && (bip.isNotEmpty || fixed.isNotEmpty)) {
    errors.add('已禁用默认网桥（bridge: none），不能再配置 bip 与 fixed-cidr');
  }
  final bipParsed = bip.isNotEmpty ? parseCidr(bip) : null;
  if (bip.isNotEmpty && bipParsed == null) {
    errors.add('默认网桥网关（bip）格式无效，示例：172.17.0.1/16');
  }
  if (fixed.isNotEmpty) {
    final fixedParsed = parseCidr(fixed);
    if (fixedParsed == null) {
      errors.add('默认网桥容器网段（fixed-cidr）格式无效，示例：172.17.0.0/16');
    } else if (bipParsed != null && !cidrContains(bip, fixed)) {
      errors.add('fixed-cidr 必须包含在 bip 指定的网段内');
    }
  }

  final poolBase = inp.addressPoolBase.trim();
  final poolSize = inp.addressPoolSize.trim();
  if (poolBase.isNotEmpty) {
    final baseParsed = parseCidr(poolBase);
    if (baseParsed == null) {
      errors.add('默认地址池 base 格式无效，示例：10.20.0.0/16');
    } else if (poolSize.isEmpty) {
      errors.add('填写默认地址池 base 后需同时填写子网大小 size（16~32）');
    } else if (!_digitsOnlyRe.hasMatch(poolSize) ||
        int.parse(poolSize) < 16 ||
        int.parse(poolSize) > 32) {
      errors.add('默认地址池子网大小 size 必须为 16 到 32 之间的整数');
    } else if (int.parse(poolSize) < baseParsed.prefix) {
      errors.add('默认地址池 size 不能小于 base 的前缀长度');
    } else if (bipParsed != null && _rangesOverlap(bipParsed, baseParsed)) {
      errors.add('默认地址池与默认网桥 bip 网段重叠，请更换地址池');
    }
  } else if (poolSize.isNotEmpty) {
    errors.add('填写默认地址池 size 前需先填写 base 网段');
  }

  for (final m in parseLines(inp.registryMirrors)) {
    if (!_httpUrlRe.hasMatch(m)) {
      errors.add('镜像加速地址必须以 http:// 或 https:// 开头');
    }
  }
  for (final r in parseLines(inp.insecureRegistries)) {
    final ok = _httpPrefixRe.hasMatch(r)
        ? false
        : _insecureRe.hasMatch(r) && (!r.contains('/') || parseCidr(r) != null);
    if (!ok) {
      errors.add('不安全仓库格式无效（仅填 host、IP 或 CIDR，不要带 http://）');
    }
  }
  for (final d in parseTokens(inp.dns)) {
    if (!isValidIPv4(d)) {
      errors.add('DNS 服务器格式无效（逗号或空格分隔的 IPv4 地址）');
    }
  }
  for (final s in parseTokens(inp.dnsSearch)) {
    if (!_domainRe.hasMatch(s)) {
      errors.add('DNS 搜索域格式无效（逗号或空格分隔的域名）');
    }
  }
  if (inp.maxConcurrentDownloads.trim().isNotEmpty &&
      !_positiveIntRe.hasMatch(inp.maxConcurrentDownloads.trim())) {
    errors.add('最大并发下载必须为正整数');
  }
  if (inp.maxConcurrentUploads.trim().isNotEmpty &&
      !_positiveIntRe.hasMatch(inp.maxConcurrentUploads.trim())) {
    errors.add('最大并发上传必须为正整数');
  }
  final metrics = inp.metricsAddr.trim();
  if (metrics.isNotEmpty) {
    final m = _metricsRe.firstMatch(metrics);
    final port = m != null ? int.parse(m.group(1)!) : 0;
    if (m == null || port < 1 || port > 65535) {
      errors.add('metrics-addr 格式无效，示例：127.0.0.1:9323');
    }
  }
  if (inp.enableUlimits) {
    final raw = inp.ulimits.trim();
    if (raw.isEmpty) {
      errors.add('default-ulimits 的值不能为空，格式为 Soft:Hard（如 65535:65535）');
    } else if (!_ulimitsRawRe.hasMatch(raw)) {
      errors.add('default-ulimits 格式无效，示例：65535:65535');
    } else if (parseUlimit(raw) == null) {
      errors.add('default-ulimits 的 Soft 不能大于 Hard');
    }
  }
  return errors;
}

// ---------- 配置生成 ----------

/// 构建 daemon.json 对象（键顺序与原站默认输出一致）。
Map<String, Object?> buildDaemonConfig(DockerDaemonInput inp) {
  final cfg = <String, Object?>{};
  cfg['data-root'] = inp.dataRoot.trim();
  if (inp.storageDriver.wire.isNotEmpty) {
    cfg['storage-driver'] = inp.storageDriver.wire;
  }
  if (inp.cgroupDriver.wire.isNotEmpty) {
    cfg['exec-opts'] = <String>['native.cgroupdriver=${inp.cgroupDriver.wire}'];
  }
  cfg['log-driver'] = inp.logDriver.wire;
  if (supportsLogRotation(inp.logDriver)) {
    final logOpts = <String, String>{};
    if (inp.maxSize.trim().isNotEmpty) {
      logOpts['max-size'] = inp.maxSize.trim();
    }
    if (inp.maxFile.trim().isNotEmpty) {
      logOpts['max-file'] = inp.maxFile.trim();
    }
    if (logOpts.isNotEmpty) cfg['log-opts'] = logOpts;
  }
  if (inp.liveRestore) cfg['live-restore'] = true;
  if (inp.disableBridge) cfg['bridge'] = 'none';
  if (inp.bip.trim().isNotEmpty) cfg['bip'] = inp.bip.trim();
  if (inp.fixedCidr.trim().isNotEmpty) cfg['fixed-cidr'] = inp.fixedCidr.trim();
  if (inp.addressPoolBase.trim().isNotEmpty) {
    final poolSize = inp.addressPoolSize.trim();
    cfg['default-address-pools'] = <Map<String, Object?>>[
      <String, Object?>{
        'base': inp.addressPoolBase.trim(),
        'size': num.tryParse(poolSize.isEmpty ? '24' : poolSize),
      },
    ];
  }
  if (!inp.iptables) cfg['iptables'] = false;
  if (!inp.ipForward) cfg['ip-forward'] = false;
  if (!inp.ipMasq) cfg['ip-masq'] = false;
  if (!inp.userlandProxy) cfg['userland-proxy'] = false;
  final mirrors = parseLines(inp.registryMirrors);
  if (mirrors.isNotEmpty) cfg['registry-mirrors'] = mirrors;
  final insecure = parseLines(inp.insecureRegistries);
  if (insecure.isNotEmpty) cfg['insecure-registries'] = insecure;
  final dns = parseTokens(inp.dns);
  if (dns.isNotEmpty) cfg['dns'] = dns;
  final search = parseTokens(inp.dnsSearch);
  if (search.isNotEmpty) cfg['dns-search'] = search;
  if (inp.maxConcurrentDownloads.trim().isNotEmpty) {
    cfg['max-concurrent-downloads'] = num.tryParse(
      inp.maxConcurrentDownloads.trim(),
    );
  }
  if (inp.maxConcurrentUploads.trim().isNotEmpty) {
    cfg['max-concurrent-uploads'] = num.tryParse(
      inp.maxConcurrentUploads.trim(),
    );
  }
  if (inp.metricsAddr.trim().isNotEmpty) {
    cfg['metrics-addr'] = inp.metricsAddr.trim();
  }
  if (inp.noNewPrivileges) cfg['no-new-privileges'] = true;
  if (inp.enableUlimits) {
    final lim =
        parseUlimit(inp.ulimits) ?? const Ulimit(soft: 65535, hard: 65535);
    cfg['default-ulimits'] = <String, Object?>{
      'nofile': <String, Object?>{
        'Name': 'nofile',
        'Hard': lim.hard,
        'Soft': lim.soft,
      },
    };
  }
  if (inp.experimental) cfg['experimental'] = true;
  return cfg;
}

/// 生成格式化 daemon.json 文本。
String buildDaemonJson(DockerDaemonInput inp) {
  return const JsonEncoder.withIndent('  ').convert(buildDaemonConfig(inp));
}

// ---------- 部署与排查命令 ----------

/// 生成备份、写入、校验、迁移、重启、验证与回滚步骤。
String buildDaemonDeployCommands(DockerDaemonInput inp) {
  final root = inp.dataRoot.trim().isEmpty
      ? kDefaultDataRoot
      : inp.dataRoot.trim();
  final lines = <String>[];
  lines.add('# 1. 备份现有 daemon.json（不存在时忽略）');
  lines.add(
    'sudo cp $kDaemonJsonPath $kDaemonJsonPath.bak 2>/dev/null || true',
  );
  lines.add('# 2. 将上方生成的 JSON 保存为 ./daemon.json 后写入目标路径（权限 0644）');
  lines.add(
    'sudo mkdir -p /etc/docker && sudo install -m 0644 ./daemon.json $kDaemonJsonPath',
  );
  lines.add('# 3. 校验 JSON 与 Docker 配置（Docker 20.10+ 支持 --validate）');
  lines.add('sudo dockerd --validate --config-file $kDaemonJsonPath');
  if (root != kDefaultDataRoot) {
    lines.add('# 4. 修改了 data-root（$root）：先停 Docker 再同步旧数据，确认新目录磁盘空间充足');
    lines.add('sudo systemctl stop docker docker.socket');
    lines.add(
      'sudo mkdir -p $root && sudo rsync -aP $kDefaultDataRoot/ $root/',
    );
  } else {
    lines.add('# 4. data-root 未修改，无需迁移数据目录');
  }
  lines.add('# 5. 重启 Docker 使配置生效（会中断容器，建议在可中断窗口执行）');
  lines.add('sudo systemctl daemon-reload && sudo systemctl restart docker');
  lines.add('# 6. 验证配置生效');
  lines.add(
    "docker info --format '{{.DockerRootDir}} {{.Driver}} {{.LoggingDriver}}'",
  );
  lines.add('# 7. 回滚（启动失败时恢复备份并重启）');
  lines.add(
    'sudo cp $kDaemonJsonPath.bak $kDaemonJsonPath && sudo systemctl restart docker',
  );
  return lines.join('\n');
}

/// 生成配置生效、存储占用与 systemd drop-in 冲突排查命令。
String buildDaemonCheckCommands([DockerDaemonInput? inp]) {
  final trimmed = inp?.dataRoot.trim() ?? '';
  final root = trimmed.isEmpty ? kDefaultDataRoot : trimmed;
  return <String>[
    '# 查看配置是否生效（数据目录 / 存储驱动 / 日志驱动 / 镜像加速）',
    "docker info --format '{{.DockerRootDir}} {{.Driver}} {{.LoggingDriver}}'",
    "docker info --format '{{json .RegistryConfig.Mirrors}}'",
    '# 查看存储占用与最大的容器日志文件',
    'sudo du -sh $root',
    "sudo find $root/containers -name '*-json.log' -exec du -h {} + 2>/dev/null | sort -h | tail -10",
    '# 排查 systemd drop-in 与 daemon.json 的冲突参数',
    'grep -R "ExecStart" /etc/systemd/system/docker.service.d/ /lib/systemd/system/docker.service /etc/systemd/system/docker.service 2>/dev/null',
    '# 查看 dockerd 启动日志与报错',
    'sudo journalctl -u docker -n 100 --no-pager',
    '# 查看默认网桥与地址池占用',
    "docker network inspect bridge --format '{{json .IPAM.Config}}'",
  ].join('\n');
}

// ---------- 风险与建议 ----------

final RegExp _trailingPortRe = RegExp(r':\d+$');
final RegExp _httpPlainRe = RegExp(r'^http://', caseSensitive: false);

bool _isLoopback(String addr) {
  final host = addr.replaceFirst(_trailingPortRe, '');
  return host == 'localhost' ||
      host == '127.0.0.1' ||
      host == '[::1]' ||
      host == '::1' ||
      host.startsWith('127.');
}

List<DockerRisk> checkDockerRisks(DockerDaemonInput inp) {
  final risks = <DockerRisk>[];
  final root = inp.dataRoot.trim();
  if (root.isNotEmpty && root != kDefaultDataRoot) {
    risks.add(
      DockerRisk(
        level: RiskLevel.medium,
        text: '修改了数据目录 data-root（{path}）：Docker 不会自动迁移旧数据目录，需停止服务后同步原有镜像与容器数据，并确认新目录空间充足',
        vars: <String, String>{'path': root},
      ),
    );
  }
  if (inp.storageDriver == StorageDriver.vfs) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.medium,
        text: '使用 vfs 存储驱动：无写时复制（CoW），性能与磁盘占用表现差，仅建议用于测试环境',
      ),
    );
  }
  if (inp.cgroupDriver == CgroupDriver.cgroupfs) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.low,
        text: '显式指定 cgroupfs：K8s / systemd 主机建议使用 native.cgroupdriver=systemd，与 kubelet 保持一致',
      ),
    );
  }
  if (inp.logDriver == LogDriver.none) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.high,
        text: '日志驱动 none 会丢弃全部容器日志，不建议用于生产环境',
      ),
    );
  }
  if (!supportsLogRotation(inp.logDriver)) {
    risks.add(
      DockerRisk(
        level: RiskLevel.low,
        text: '当前日志驱动 {driver} 不写入本地文件，max-size 与 max-file 不会写入配置',
        vars: <String, String>{'driver': inp.logDriver.wire},
      ),
    );
  } else if (inp.maxSize.trim().isEmpty || inp.maxFile.trim().isEmpty) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.medium,
        text: '未完整配置日志轮转（max-size 与 max-file）：容器日志可能写满磁盘，建议两者同时设置',
      ),
    );
  }
  if (inp.liveRestore) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.low,
        text: '已启用 live-restore：重启 dockerd 时可保持容器运行，但与 Docker Swarm 模式不兼容，单机 / Compose 场景更适用',
      ),
    );
  }
  if (inp.disableBridge) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.medium,
        text: '禁用了默认 docker0 网桥（bridge: none）：未指定自定义网络的容器将无法使用默认网桥',
      ),
    );
  }
  if (!inp.iptables && !inp.userlandProxy) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.high,
        text: '同时关闭 iptables 与 userland-proxy：容器 -p 端口发布将失效，只能依赖 host 网络或外部转发',
      ),
    );
  } else if (!inp.iptables) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.medium,
        text: '关闭 iptables：Docker 不再管理防火墙规则，端口发布与容器网络隔离需自行维护',
      ),
    );
  } else if (!inp.userlandProxy) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.low,
        text: '关闭 userland-proxy：减少 docker-proxy 进程并提升端口转发性能，依赖 iptables 开启',
      ),
    );
  }
  if (!inp.ipForward) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.medium,
        text: '关闭 ip-forward：容器访问外部网络与端口转发可能失效',
      ),
    );
  }
  if (!inp.ipMasq) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.low,
        text: '关闭 ip-masq：容器访问外部地址时不做源地址转换，需自行配置 SNAT',
      ),
    );
  }
  if (parseLines(inp.registryMirrors).any(_httpPlainRe.hasMatch)) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.medium,
        text: '镜像加速地址使用 http:// 明文：存在被中继篡改的风险，优先使用 HTTPS 地址',
      ),
    );
  }
  if (parseLines(inp.insecureRegistries).isNotEmpty) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.medium,
        text: '配置了 insecure-registries：允许 HTTP 或跳过 TLS 校验，存在中间人风险，仅用于受信内网',
      ),
    );
  }
  if (inp.noNewPrivileges) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.low,
        text: '已启用 no-new-privileges：适合安全基线，但可能影响依赖 sudo/su 或 setuid 的容器镜像',
      ),
    );
  }
  if (inp.enableUlimits) {
    risks.add(
      DockerRisk(
        level: RiskLevel.low,
        text: '已配置 default-ulimits（nofile {value}）：容器内文件描述符上限会继承该值，默认继承 dockerd 的限制',
        vars: <String, String>{'value': inp.ulimits.trim()},
      ),
    );
  }
  final metrics = inp.metricsAddr.trim();
  if (metrics.isNotEmpty) {
    if (_isLoopback(metrics)) {
      risks.add(
        DockerRisk(
          level: RiskLevel.low,
          text: '已开启 metrics-addr（{addr}）：指标通过 http://{addr}/metrics 暴露，建议用防火墙或反向代理限制访问',
          vars: <String, String>{'addr': metrics},
        ),
      );
    } else {
      risks.add(
        DockerRisk(
          level: RiskLevel.medium,
          text: 'metrics-addr 监听了非回环地址（{addr}）：Prometheus 指标会暴露到外部网络，建议绑定 127.0.0.1 并限制访问',
          vars: <String, String>{'addr': metrics},
        ),
      );
    }
  }
  if (inp.experimental) {
    risks.add(
      const DockerRisk(
        level: RiskLevel.low,
        text: '已写入 experimental: true：部分 Docker 版本开启 metrics-addr 等特性需要 experimental',
      ),
    );
  }
  return risks;
}

RiskLevel overallDockerRisk(List<DockerRisk> risks) {
  if (risks.any((x) => x.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((x) => x.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}

const Map<RiskLevel, String> kDockerRiskLabel = <RiskLevel, String>{
  RiskLevel.high: '高',
  RiskLevel.medium: '中',
  RiskLevel.low: '低',
};
