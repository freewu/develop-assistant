// Swap 与 ulimit 规划: 按内存/场景估算 Swap 与 swappiness, 按并发连接推算 nofile/nproc 并生成配置
enum SwapScenario { general, database, redis, k8s, desktop }

enum SwapKind { swapfile, partition, lvm }

enum RiskLevel { high, medium, low }

class SwapUlimitInput {
  const SwapUlimitInput({
    required this.ramGb,
    required this.scenario,
    required this.swappiness,
    required this.customSwapGb,
    required this.currentSwapGb,
    required this.swapKind,
    required this.swapPath,
    required this.enableSwap,
    required this.hibernate,
    required this.concurrency,
    required this.fdPerConn,
    required this.fdRedundancy,
    required this.nprocTarget,
    required this.limitsTarget,
    required this.memlockUnlimited,
  });

  final double ramGb;
  final SwapScenario scenario;
  final double swappiness;
  final double customSwapGb;
  final double currentSwapGb;
  final SwapKind swapKind;
  final String swapPath;
  final bool enableSwap;
  final bool hibernate;
  final double concurrency;
  final double fdPerConn;
  final double fdRedundancy;
  final double nprocTarget;
  final String limitsTarget;
  final bool memlockUnlimited;

  SwapUlimitInput copyWith({
    double? ramGb,
    SwapScenario? scenario,
    double? swappiness,
    double? customSwapGb,
    double? currentSwapGb,
    SwapKind? swapKind,
    String? swapPath,
    bool? enableSwap,
    bool? hibernate,
    double? concurrency,
    double? fdPerConn,
    double? fdRedundancy,
    double? nprocTarget,
    String? limitsTarget,
    bool? memlockUnlimited,
  }) => SwapUlimitInput(
    ramGb: ramGb ?? this.ramGb,
    scenario: scenario ?? this.scenario,
    swappiness: swappiness ?? this.swappiness,
    customSwapGb: customSwapGb ?? this.customSwapGb,
    currentSwapGb: currentSwapGb ?? this.currentSwapGb,
    swapKind: swapKind ?? this.swapKind,
    swapPath: swapPath ?? this.swapPath,
    enableSwap: enableSwap ?? this.enableSwap,
    hibernate: hibernate ?? this.hibernate,
    concurrency: concurrency ?? this.concurrency,
    fdPerConn: fdPerConn ?? this.fdPerConn,
    fdRedundancy: fdRedundancy ?? this.fdRedundancy,
    nprocTarget: nprocTarget ?? this.nprocTarget,
    limitsTarget: limitsTarget ?? this.limitsTarget,
    memlockUnlimited: memlockUnlimited ?? this.memlockUnlimited,
  );
}

class SwapRisk {
  const SwapRisk(this.level, this.text, {this.vars});

  final RiskLevel level;
  final String text;
  final Map<String, String>? vars;
}

class SwapPlan {
  const SwapPlan({
    required this.recommendedSwapGb,
    required this.plannedSwapGb,
    required this.swapMb,
    required this.hibernateNeedGb,
    required this.fdRaw,
    required this.fdWithRedundancy,
    required this.fdTotal,
    required this.nofileSoft,
    required this.nofileHard,
    required this.nprocSoft,
    required this.nprocHard,
    required this.fsNrOpen,
    required this.fsFileMax,
    required this.currentSwapConfigured,
  });

  final double recommendedSwapGb;
  final double plannedSwapGb;
  final int swapMb;
  final double hibernateNeedGb;
  final double fdRaw;
  final double fdWithRedundancy;
  final double fdTotal;
  final int nofileSoft;
  final int nofileHard;
  final int nprocSoft;
  final int nprocHard;
  final int fsNrOpen;
  final int fsFileMax;
  final bool currentSwapConfigured;
}

const SwapUlimitInput kDefaultSwapInput = SwapUlimitInput(
  ramGb: 16,
  scenario: SwapScenario.general,
  swappiness: 10,
  customSwapGb: 0,
  currentSwapGb: 0,
  swapKind: SwapKind.swapfile,
  swapPath: '/swapfile',
  enableSwap: true,
  hibernate: false,
  concurrency: 10000,
  fdPerConn: 2,
  fdRedundancy: 20,
  nprocTarget: 4096,
  limitsTarget: '*',
  memlockUnlimited: false,
);

class SwapPreset {
  const SwapPreset({
    required this.key,
    required this.label,
    required this.desc,
    required this.patch,
  });

  final String key;
  final String label;
  final String desc;
  final SwapUlimitInput patch;
}

const List<SwapPreset> kSwapPresets = <SwapPreset>[
  SwapPreset(
    key: 'general',
    label: '通用应用服务器',
    desc: '16GB 内存 · 自动 Swap · 1 万并发连接',
    patch: SwapUlimitInput(
      ramGb: 16,
      scenario: SwapScenario.general,
      swappiness: 10,
      customSwapGb: 0,
      currentSwapGb: 0,
      swapKind: SwapKind.swapfile,
      swapPath: '/swapfile',
      enableSwap: true,
      hibernate: false,
      concurrency: 10000,
      fdPerConn: 2,
      fdRedundancy: 20,
      nprocTarget: 4096,
      limitsTarget: '*',
      memlockUnlimited: false,
    ),
  ),
  SwapPreset(
    key: 'database',
    label: '数据库服务器',
    desc: '64GB 内存 · 小 Swap + swappiness 1 · LVM 逻辑卷',
    patch: SwapUlimitInput(
      ramGb: 64,
      scenario: SwapScenario.database,
      swappiness: 1,
      customSwapGb: 0,
      currentSwapGb: 0,
      swapKind: SwapKind.lvm,
      swapPath: '/dev/vg0/swap_lv',
      enableSwap: true,
      hibernate: false,
      concurrency: 5000,
      fdPerConn: 1,
      fdRedundancy: 25,
      nprocTarget: 8192,
      limitsTarget: '*',
      memlockUnlimited: false,
    ),
  ),
  SwapPreset(
    key: 'redis',
    label: 'Redis / 缓存服务器',
    desc: '32GB 内存 · 小 Swap 兜底 · swappiness 1',
    patch: SwapUlimitInput(
      ramGb: 32,
      scenario: SwapScenario.redis,
      swappiness: 1,
      customSwapGb: 0,
      currentSwapGb: 0,
      swapKind: SwapKind.swapfile,
      swapPath: '/swapfile',
      enableSwap: true,
      hibernate: false,
      concurrency: 20000,
      fdPerConn: 1,
      fdRedundancy: 20,
      nprocTarget: 4096,
      limitsTarget: '*',
      memlockUnlimited: false,
    ),
  ),
  SwapPreset(
    key: 'k8s',
    label: 'Kubernetes 节点',
    desc: '64GB 内存 · 禁用 Swap · 高 fd 上限',
    patch: SwapUlimitInput(
      ramGb: 64,
      scenario: SwapScenario.k8s,
      swappiness: 0,
      customSwapGb: 0,
      currentSwapGb: 0,
      swapKind: SwapKind.swapfile,
      swapPath: '/swapfile',
      enableSwap: false,
      hibernate: false,
      concurrency: 50000,
      fdPerConn: 1,
      fdRedundancy: 20,
      nprocTarget: 8192,
      limitsTarget: '*',
      memlockUnlimited: false,
    ),
  ),
  SwapPreset(
    key: 'gateway',
    label: '高并发网关 / Nginx',
    desc: '32GB 内存 · 10 万并发连接 · nofile 自动选档',
    patch: SwapUlimitInput(
      ramGb: 32,
      scenario: SwapScenario.general,
      swappiness: 10,
      customSwapGb: 0,
      currentSwapGb: 0,
      swapKind: SwapKind.swapfile,
      swapPath: '/swapfile',
      enableSwap: true,
      hibernate: false,
      concurrency: 100000,
      fdPerConn: 2,
      fdRedundancy: 20,
      nprocTarget: 16384,
      limitsTarget: '*',
      memlockUnlimited: false,
    ),
  ),
  SwapPreset(
    key: 'desktop',
    label: '桌面 / 休眠开发机',
    desc: '32GB 内存 · 支持休眠 · 桌面 swappiness',
    patch: SwapUlimitInput(
      ramGb: 32,
      scenario: SwapScenario.desktop,
      swappiness: 60,
      customSwapGb: 0,
      currentSwapGb: 0,
      swapKind: SwapKind.swapfile,
      swapPath: '/swapfile',
      enableSwap: true,
      hibernate: true,
      concurrency: 2000,
      fdPerConn: 2,
      fdRedundancy: 20,
      nprocTarget: 4096,
      limitsTarget: '*',
      memlockUnlimited: false,
    ),
  ),
];

/// nofile 常见档位
const List<int> kNoFileTiers = <int>[
  1024,
  2048,
  4096,
  8192,
  16384,
  32768,
  65535,
  131072,
  262144,
  524288,
  1048576,
];

/// nproc 常见档位
const List<int> kNProcTiers = <int>[
  512,
  1024,
  2048,
  4096,
  8192,
  16384,
  32768,
  65536,
  131072,
  262144,
];

double _roundScaled(double v, int factor) {
  if (!v.isFinite) return v;
  return (v * factor).round() / factor;
}

String _jsNumString(double v) {
  if (v.isNaN) return 'NaN';
  if (v.isInfinite) return v > 0 ? 'Infinity' : '-Infinity';
  if (v == v.truncateToDouble()) return '${v.toInt()}';
  return v.toString();
}

String _groupThousands(String digits) =>
    digits.replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), ',');

/// 千分位格式化 (避免依赖运行环境 locale)
String fmtInt(num n) {
  if (n is double && !n.isFinite) {
    return n.isNaN ? 'NaN' : (n > 0 ? 'Infinity' : '-Infinity');
  }
  final rounded = n.round();
  final sign = rounded < 0 ? '-' : '';
  return '$sign${_groupThousands('${rounded.abs()}')}';
}

/// 千分位格式化小数/整数
String fmtNum(num n) {
  final v = n.toDouble();
  if (!v.isFinite) {
    return v.isNaN ? 'NaN' : (v > 0 ? 'Infinity' : '-Infinity');
  }
  final fixed = (v * 100).round() / 100;
  final s = _jsNumString(fixed);
  final parts = s.split('.');
  final head = _groupThousands(parts[0]);
  return parts.length > 1 && parts[1].isNotEmpty ? '$head.${parts[1]}' : head;
}

int _ceilTier(double value, List<int> tiers) {
  for (final t in tiers) {
    if (value <= t) return t;
  }
  return tiers[tiers.length - 1];
}

int _tierAbove(int value, List<int> tiers) {
  for (final t in tiers) {
    if (t > value) return t;
  }
  return tiers[tiers.length - 1];
}

/// 按场景与内存估算推荐 Swap 大小 (GB)
double recommendSwapGb(double ramGb, SwapScenario scenario, bool hibernate) {
  var base = 0.0;
  if (scenario == SwapScenario.k8s) {
    base = 0;
  } else if (scenario == SwapScenario.general) {
    if (ramGb <= 2) {
      base = ramGb * 2;
    } else if (ramGb <= 8) {
      base = ramGb;
    } else if (ramGb <= 64) {
      base = ramGb * 0.5;
    } else {
      final a = ramGb * 0.25;
      base = a < 32 ? a : 32;
    }
  } else if (scenario == SwapScenario.database) {
    final a = ramGb * 0.25;
    final b = a > 1 ? a : 1.0;
    base = b < 8 ? b : 8;
  } else if (scenario == SwapScenario.redis) {
    final a = ramGb * 0.125;
    final b = a > 1 ? a : 1.0;
    base = b < 4 ? b : 4;
  } else {
    final a = ramGb * 0.5;
    final b = a > 2 ? a : 2.0;
    base = b < 16 ? b : 16;
  }
  if (hibernate && scenario != SwapScenario.k8s) {
    final need = ramGb * 1.1;
    base = base > need ? base : need;
  }
  return _roundScaled(base, 10);
}

/// 推荐 vm.swappiness
double recommendSwappiness(SwapScenario scenario) {
  if (scenario == SwapScenario.database || scenario == SwapScenario.redis) {
    return 1;
  }
  if (scenario == SwapScenario.k8s) return 0;
  if (scenario == SwapScenario.desktop) return 60;
  return 10;
}

bool _isInteger(double v) => v.isFinite && v == v.truncateToDouble();

/// 校验输入, 返回中文错误列表 (空数组表示通过)
List<String> validateSwapInput(SwapUlimitInput inp) {
  final errors = <String>[];
  if (!inp.ramGb.isFinite || inp.ramGb <= 0) {
    errors.add('物理内存必须为大于 0 的数值');
  } else if (inp.ramGb > 4096) {
    errors.add('物理内存不应超过 4096 GB');
  }
  if (!inp.swappiness.isFinite ||
      inp.swappiness < 0 ||
      inp.swappiness > 100 ||
      !_isInteger(inp.swappiness)) {
    errors.add('swappiness 必须为 0–100 的整数');
  }
  if (!inp.customSwapGb.isFinite || inp.customSwapGb < 0) {
    errors.add('自定义 Swap 大小不能为负数（0 表示按推荐）');
  }
  if (!inp.currentSwapGb.isFinite || inp.currentSwapGb < 0) {
    errors.add('当前已配置 Swap 不能为负数（0 表示未填写）');
  }
  if (inp.enableSwap) {
    final path = inp.swapPath.trim();
    if (path.isEmpty) {
      errors.add('Swap 路径或设备不能为空');
    } else if (inp.swapKind == SwapKind.swapfile) {
      if (!RegExp(r'^/[A-Za-z0-9._/-]+$').hasMatch(path) ||
          path.endsWith('/')) {
        errors.add('swapfile 路径必须以 / 开头且为绝对路径（例如 /swapfile）');
      }
    } else if (inp.swapKind == SwapKind.partition) {
      if (!RegExp(r'^/dev/[A-Za-z0-9._/-]+$').hasMatch(path)) {
        errors.add('Swap 分区设备路径必须以 /dev/ 开头（例如 /dev/sdb1）');
      }
    } else if (!RegExp(r'^/dev/[A-Za-z0-9._/-]+/[A-Za-z0-9._-]+$')
        .hasMatch(path)) {
      errors.add('LVM 逻辑卷路径格式应为 /dev/<vg>/<lv> 或 /dev/mapper/<vg>-<lv>');
    }
  }
  if (inp.hibernate) {
    if (!inp.enableSwap) {
      errors.add('启用休眠时必须启用 Swap');
    } else {
      final planned = inp.customSwapGb > 0
          ? inp.customSwapGb
          : recommendSwapGb(inp.ramGb, inp.scenario, inp.hibernate);
      if (inp.ramGb.isFinite && planned < inp.ramGb * 1.1) {
        errors.add('休眠要求 Swap 容量不小于 1.1× 物理内存');
      }
    }
  }
  if (!inp.concurrency.isFinite ||
      inp.concurrency <= 0 ||
      !_isInteger(inp.concurrency)) {
    errors.add('最大并发连接数必须为大于 0 的整数');
  }
  if (!inp.fdPerConn.isFinite || inp.fdPerConn <= 0) {
    errors.add('每连接占用 FD 数必须大于 0');
  }
  if (!inp.fdRedundancy.isFinite ||
      inp.fdRedundancy < 0 ||
      inp.fdRedundancy > 300) {
    errors.add('FD 预留冗余必须为 0–300 之间的数值');
  }
  if (!inp.nprocTarget.isFinite ||
      inp.nprocTarget <= 0 ||
      !_isInteger(inp.nprocTarget)) {
    errors.add('进程 / 线程数目标必须为大于 0 的整数');
  }
  final target = inp.limitsTarget.trim();
  if (target.isEmpty) {
    errors.add('limits.conf 生效对象不能为空');
  } else if (target != '*' &&
      !RegExp(r'^@?[A-Za-z_][A-Za-z0-9_.-]*$').hasMatch(target)) {
    errors.add('limits.conf 生效对象格式无效（仅支持 *、用户名或 @组名）');
  }
  return errors;
}

/// 计算 Swap / nofile / nproc 规划结果
SwapPlan calcPlan(SwapUlimitInput inp) {
  final recommended = recommendSwapGb(inp.ramGb, inp.scenario, inp.hibernate);
  final planned = inp.enableSwap
      ? (inp.customSwapGb > 0 ? inp.customSwapGb : recommended)
      : 0.0;
  final fdRaw = inp.concurrency * inp.fdPerConn;
  final fdWithRedundancy = fdRaw * (1 + inp.fdRedundancy / 100);
  final fdTotal = fdWithRedundancy + 1024;
  final nofileSoft = _ceilTier(fdTotal, kNoFileTiers);
  final nofileHard = _tierAbove(nofileSoft, kNoFileTiers);
  final nprocSoft = _ceilTier(inp.nprocTarget, kNProcTiers);
  final nprocHard = _tierAbove(nprocSoft, kNProcTiers);
  final nrOpenTier = _ceilTier(nofileHard * 2.0, kNoFileTiers);
  final fsNrOpen = 1048576 > nrOpenTier ? 1048576 : nrOpenTier;
  final fsFileMax = 1048576 > fsNrOpen ? 1048576 : fsNrOpen;
  return SwapPlan(
    recommendedSwapGb: recommended,
    plannedSwapGb: planned,
    swapMb: planned.isFinite ? (planned * 1024).round() : 0,
    hibernateNeedGb: _roundScaled(inp.ramGb * 1.1, 10),
    fdRaw: fdRaw,
    fdWithRedundancy: fdWithRedundancy,
    fdTotal: fdTotal,
    nofileSoft: nofileSoft,
    nofileHard: nofileHard,
    nprocSoft: nprocSoft,
    nprocHard: nprocHard,
    fsNrOpen: fsNrOpen,
    fsFileMax: fsFileMax,
    currentSwapConfigured: inp.currentSwapGb > 0,
  );
}

/// 展示用 Swap 大小文本
String fmtGb(double n) {
  final r = _roundScaled(n, 100);
  return '${_jsNumString(r)} GB';
}

const String kSwapHeader = '# 由 MagicTools 极客在线工具箱「Swap / ulimit 规划器」生成';

const Map<RiskLevel, String> kSwapRiskLabel = <RiskLevel, String>{
  RiskLevel.high: '高',
  RiskLevel.medium: '中',
  RiskLevel.low: '低',
};

/// 注意事项与风险提示
List<SwapRisk> checkSwapRisks(SwapUlimitInput inp, SwapPlan plan) {
  final risks = <SwapRisk>[];
  if (inp.enableSwap && inp.swappiness == 0) {
    risks.add(
      const SwapRisk(
        RiskLevel.medium,
        'vm.swappiness=0 并不禁用 Swap，只是尽量避免换出；关闭 Swap 需要 swapoff -a 并清理持久化配置',
      ),
    );
  }
  if ((inp.scenario == SwapScenario.database ||
          inp.scenario == SwapScenario.redis) &&
      inp.swappiness > 10) {
    risks.add(
      SwapRisk(
        RiskLevel.medium,
        '数据库/缓存场景 swappiness 当前为 {n}，建议降至 1 左右，避免热数据被换出导致延迟升高',
        vars: <String, String>{'n': _jsNumString(inp.swappiness)},
      ),
    );
  }
  if ((inp.scenario == SwapScenario.database ||
          inp.scenario == SwapScenario.redis) &&
      inp.enableSwap &&
      plan.plannedSwapGb > 8) {
    risks.add(
      SwapRisk(
        RiskLevel.low,
        '数据库/缓存场景规划 Swap 为 {n} GB，偏大时需确认磁盘 IO 不会拖慢热数据访问',
        vars: <String, String>{'n': fmtGb(plan.plannedSwapGb)},
      ),
    );
  }
  if (inp.scenario == SwapScenario.k8s && inp.enableSwap) {
    risks.add(
      const SwapRisk(
        RiskLevel.high,
        'Kubernetes 节点通常建议禁用 Swap，启用后可能影响 kubelet 调度与内存隔离',
      ),
    );
  }
  if (inp.enableSwap && inp.swapKind == SwapKind.swapfile) {
    risks.add(
      SwapRisk(
        RiskLevel.medium,
        'swapfile 与所在分区共享磁盘空间，请确认 {path} 所在分区剩余空间大于规划 Swap 大小并留有余量',
        vars: <String, String>{'path': inp.swapPath.trim()},
      ),
    );
  }
  if (inp.enableSwap && inp.swapKind == SwapKind.partition) {
    risks.add(
      SwapRisk(
        RiskLevel.high,
        '独立分区执行 mkswap 会覆盖分区签名，请确认 {path} 路径无误并已备份数据',
        vars: <String, String>{'path': inp.swapPath.trim()},
      ),
    );
  }
  if (inp.hibernate) {
    risks.add(
      const SwapRisk(
        RiskLevel.medium,
        '启用休眠需配置 resume=UUID=... 或 resume_offset=... 内核参数并更新 initramfs，仅创建 Swap 不足以启用休眠',
      ),
    );
  }
  if (plan.nofileSoft > 262144) {
    risks.add(
      SwapRisk(
        RiskLevel.medium,
        'nofile soft 已达 {n}，过高上限会增加内核内存占用与滥用风险，请确认确有并发需求',
        vars: <String, String>{'n': fmtInt(plan.nofileSoft)},
      ),
    );
  }
  if (inp.nprocTarget > 65536) {
    risks.add(
      SwapRisk(
        RiskLevel.medium,
        'nproc 目标较高（{n}），请确认系统 pid_max 与内存可承载',
        vars: <String, String>{'n': fmtInt(inp.nprocTarget)},
      ),
    );
  }
  if (inp.memlockUnlimited) {
    risks.add(
      const SwapRisk(
        RiskLevel.medium,
        'memlock unlimited 仅建议授权给 Elasticsearch / Vault 等确实需要 mlock 的服务，避免普通用户锁定大量内存',
      ),
    );
  }
  if (inp.customSwapGb > 0 &&
      inp.enableSwap &&
      inp.customSwapGb != plan.recommendedSwapGb) {
    risks.add(
      SwapRisk(
        RiskLevel.low,
        '当前使用自定义 Swap {custom} GB（场景推荐 {rec} GB），请确认与磁盘容量和业务峰值匹配',
        vars: <String, String>{
          'custom': fmtGb(inp.customSwapGb),
          'rec': fmtGb(plan.recommendedSwapGb),
        },
      ),
    );
  }
  if (plan.currentSwapConfigured &&
      plan.plannedSwapGb > 0 &&
      inp.currentSwapGb != plan.plannedSwapGb) {
    risks.add(
      SwapRisk(
        RiskLevel.low,
        '当前已配置 Swap 为 {cur} GB，与规划值 {plan} GB 不一致，可按「Swap 操作」标签页调整',
        vars: <String, String>{
          'cur': fmtGb(inp.currentSwapGb),
          'plan': fmtGb(plan.plannedSwapGb),
        },
      ),
    );
  }
  return risks;
}

RiskLevel overallSwapRisk(List<SwapRisk> risks) {
  if (risks.any((x) => x.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((x) => x.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}

/// 生成「Swap 操作」脚本
String buildSwapScript(SwapUlimitInput inp, SwapPlan plan) {
  final swappiness = _jsNumString(inp.swappiness);
  final path = inp.swapPath.trim().isEmpty ? '/swapfile' : inp.swapPath.trim();
  if (!inp.enableSwap) {
    return <String>[
      '#!/usr/bin/env bash',
      kSwapHeader,
      '# 当前配置：禁用 Swap（Kubernetes 节点等场景建议禁用）',
      'set -euo pipefail',
      '# 1. 临时关闭全部 Swap',
      'sudo swapoff -a',
      '# 2. 注释 /etc/fstab 中的 Swap 持久化条目',
      'sudo cp -a /etc/fstab /root/fstab.bak.\$(date +%F-%H%M)',
      'sudo sed -i.bak -E \'s/^([^#].*[[:space:]]swap[[:space:]].*)\$/# \\1/\' /etc/fstab',
      '# 3. 如使用 swapfile，可按需删除（确认已不再使用）',
      '# sudo rm -f "$path"',
      '# 4. 验证',
      'swapon --show',
      'free -h',
      'grep -i swap /etc/fstab',
    ].join('\n');
  }
  final lines = <String>[
    '#!/usr/bin/env bash',
    kSwapHeader,
    '# 规划 Swap 大小：${fmtGb(plan.plannedSwapGb)}（${plan.swapMb} MB）',
    'set -euo pipefail',
  ];
  if (inp.swapKind == SwapKind.swapfile) {
    lines.addAll(<String>[
      '# 0. 确认目标分区剩余空间足够（swapfile 与所在分区共享磁盘空间）',
      'df -h "\$(dirname "$path")"',
      '# 1. 创建 swapfile（fallocate 失败时自动改用 dd）',
      'sudo fallocate -l ${plan.swapMb}M "$path" || { sudo rm -f "$path"; sudo dd if=/dev/zero of="$path" bs=1M count=${plan.swapMb} status=progress; }',
      'sudo chmod 600 "$path"',
      'sudo mkswap "$path"',
      'sudo swapon "$path"',
      '# 2. 写入 /etc/fstab（已存在则不重复添加）',
      'sudo cp -a /etc/fstab /root/fstab.bak.\$(date +%F-%H%M)',
      'grep -qE "^$path[[:space:]]" /etc/fstab || echo "$path none swap sw 0 0" | sudo tee -a /etc/fstab',
    ]);
  } else if (inp.swapKind == SwapKind.partition) {
    lines.addAll(<String>[
      '# 0. 确认设备路径无误（mkswap 会覆盖分区签名，请先备份数据）',
      'lsblk "$path"',
      '# 1. 将分区格式化为 Swap 并启用',
      'sudo mkswap "$path"',
      'sudo swapon "$path"',
      '# 2. 写入 /etc/fstab（使用 UUID 持久化）',
      'sudo cp -a /etc/fstab /root/fstab.bak.\$(date +%F-%H%M)',
      'SWAP_UUID=\$(sudo blkid -s UUID -o value "$path")',
      'grep -qE "^UUID=\${SWAP_UUID}[[:space:]]" /etc/fstab || echo "UUID=\${SWAP_UUID} none swap sw 0 0" | sudo tee -a /etc/fstab',
    ]);
  } else {
    final seg = path.split('/').where((s) => s.isNotEmpty).toList();
    final vg = seg.length >= 3 ? seg[1] : 'vg0';
    final lv = seg.length >= 3 ? seg[2] : 'swap_lv';
    lines.addAll(<String>[
      '# 0. 确认卷组剩余空间足够（swapfile 与所在分区共享磁盘空间同理，逻辑卷需留余量）',
      'sudo vgs',
      '# 1. 创建 Swap 逻辑卷（按需修改卷组与逻辑卷名称）',
      'sudo lvcreate -L ${plan.swapMb}M -n $lv $vg',
      'sudo mkswap "$path"',
      'sudo swapon "$path"',
      '# 2. 写入 /etc/fstab（已存在则不重复添加）',
      'sudo cp -a /etc/fstab /root/fstab.bak.\$(date +%F-%H%M)',
      'grep -qE "^$path[[:space:]]" /etc/fstab || echo "$path none swap sw 0 0" | sudo tee -a /etc/fstab',
    ]);
  }
  lines.addAll(<String>[
    '# 3. 调整 swappiness（持久化配置见 sysctl 标签页）',
    'sudo sysctl -w vm.swappiness=$swappiness',
    '# 4. 验证',
    'swapon --show',
    'free -h',
    'cat /proc/swaps',
    'grep -i swap /etc/fstab',
  ]);
  return lines.join('\n');
}

/// 生成 /etc/sysctl.d/99-swap-ulimit.conf
String buildSysctlConfig(SwapUlimitInput inp, SwapPlan plan) {
  return <String>[
    kSwapHeader,
    '# 保存为 /etc/sysctl.d/99-swap-ulimit.conf，执行 sudo sysctl --system 生效',
    'vm.swappiness = ${_jsNumString(inp.swappiness)}',
    'fs.nr_open = ${plan.fsNrOpen}',
    'fs.file-max = ${plan.fsFileMax}',
  ].join('\n');
}

/// 生成 /etc/security/limits.d/99-limits.conf
String buildLimitsConfig(SwapUlimitInput inp, SwapPlan plan) {
  final target = inp.limitsTarget.trim().isEmpty
      ? '*'
      : inp.limitsTarget.trim();
  final lines = <String>[
    kSwapHeader,
    '# 保存为 /etc/security/limits.d/99-limits.conf（仅影响 PAM 登录会话，systemd 服务需用 systemd 限制）',
    '$target soft nofile ${plan.nofileSoft}',
    '$target hard nofile ${plan.nofileHard}',
    '$target soft nproc ${plan.nprocSoft}',
    '$target hard nproc ${plan.nprocHard}',
  ];
  if (inp.memlockUnlimited) {
    lines.add('$target soft memlock unlimited');
    lines.add('$target hard memlock unlimited');
  }
  return lines.join('\n');
}

/// 生成 systemd 限制 (全局默认 + 服务 drop-in)
String buildSystemdConfig(SwapUlimitInput inp, SwapPlan plan) {
  final target = inp.limitsTarget.trim().isEmpty
      ? '*'
      : inp.limitsTarget.trim();
  final lines = <String>[
    kSwapHeader,
    '# 1) 全局默认限制：保存为 /etc/systemd/system.conf.d/99-limits.conf',
    '[Manager]',
    'DefaultLimitNOFILE=${plan.nofileHard}',
    'DefaultLimitNPROC=${plan.nprocHard}',
  ];
  if (inp.memlockUnlimited) lines.add('DefaultLimitMEMLOCK=infinity');
  lines.addAll(<String>[
    '',
    '# 2) 服务级 drop-in：/etc/systemd/system/<unit>.service.d/limits.conf',
    '#    systemd 服务不受 limits.conf 约束，需通过 drop-in 或 DefaultLimit* 设置',
    '[Service]',
    'LimitNOFILE=${plan.nofileHard}',
    'LimitNPROC=${plan.nprocHard}',
    '# TasksMax 可按需调整（接近 nproc 目标）',
    '# TasksMax=${plan.nprocHard}',
    '# 生效对象: $target（drop-in 对该服务生效，与 limits.conf 目标无关）',
  ]);
  return lines.join('\n');
}

/// 生成部署与验证步骤
String buildDeploySteps(SwapUlimitInput inp, SwapPlan plan) {
  final swappiness = _jsNumString(inp.swappiness);
  return <String>[
    '# 1. 备份现有配置（fstab / sysctl.d / limits.d / systemd）',
    'sudo cp -a /etc/fstab /root/fstab.bak.\$(date +%F-%H%M)',
    'sudo tar czf /root/swap-ulimit-backup-\$(date +%F-%H%M).tgz /etc/fstab /etc/sysctl.d /etc/security/limits.d /etc/systemd/system.conf.d 2>/dev/null || true',
    '# 2. 按各标签页内容写入对应文件后，先校验再应用',
    '#    /etc/sysctl.d/99-swap-ulimit.conf -> vm.swappiness=$swappiness 等',
    'sudo sysctl --system',
    '# 3. 使 systemd 全局配置生效，并重启相关服务',
    'sudo systemctl daemon-reexec',
    'sudo systemctl daemon-reload',
    'sudo systemctl restart <your-service>',
    '# 4. 验证',
    'sysctl vm.swappiness fs.file-max fs.nr_open',
    'ulimit -Sn; ulimit -Hn; ulimit -Su; ulimit -Hu',
    'swapon --show && free -h',
    '# 5. 回滚（将备份的时间戳替换为实际文件名）',
    '# sudo cp -a /root/fstab.bak.<时间戳> /etc/fstab && sudo sysctl --system && sudo systemctl daemon-reexec',
  ].join('\n');
}

/// 当前 Swap / 休眠 状态文本 (纯函数, 便于测试)
String currentSwapStatus(SwapUlimitInput inp, SwapPlan plan) {
  final cur = plan.currentSwapConfigured ? fmtGb(inp.currentSwapGb) : '未填写';
  final hib = inp.hibernate ? '需要（≥${fmtGb(plan.hibernateNeedGb)}）' : '不需要';
  return '$cur / $hib';
}
