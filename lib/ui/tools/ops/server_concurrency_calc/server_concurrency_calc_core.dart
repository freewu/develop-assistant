// 服务器并发与带宽估算: 按日均 PV、峰值系数、响应时间/大小与 Keep-Alive 参数
// 估算 QPS、并发、带宽与服务器台数，生成 Nginx / Tomcat 配置与压测命令。
// 纯 Dart 实现，不依赖 Flutter / UI 库。

import 'dart:math' as math;

enum Bottleneck { connections, bandwidth, balanced }

extension BottleneckWire on Bottleneck {
  /// 与 magic-tools 一致的原始字符串（connections / bandwidth / balanced）。
  String get wire => name;
}

enum CapacityRiskLevel { high, medium, low }

extension CapacityRiskLevelWire on CapacityRiskLevel {
  /// 与 magic-tools 一致的原始字符串（high / medium / low）。
  String get wire => name;
}

class CapacityInput {
  const CapacityInput({
    required this.dailyPv,
    required this.peakFactor,
    required this.responseTimeMs,
    required this.responseSizeKb,
    required this.requestBodyKb,
    required this.keepAlive,
    required this.keepAliveTimeoutSec,
    required this.requestsPerConnection,
    required this.safetyMarginPct,
    required this.instanceMaxConnections,
    required this.nicBandwidthMbps,
    required this.targetUtilizationPct,
    required this.cpuCores,
    required this.highAvailability,
  });

  /// 日均请求量（PV/天）
  final double dailyPv;

  /// 峰值系数（峰值 QPS ÷ 平均 QPS）
  final double peakFactor;

  /// 单请求平均响应时间（ms）
  final double responseTimeMs;

  /// 单请求响应大小（KB）
  final double responseSizeKb;

  /// 单请求请求体大小（KB）
  final double requestBodyKb;

  /// 是否启用 Keep-Alive 并计入空闲连接
  final bool keepAlive;

  /// Keep-Alive 空闲超时（秒）
  final double keepAliveTimeoutSec;

  /// 平均每连接请求数
  final double requestsPerConnection;

  /// 安全余量（%）
  final double safetyMarginPct;

  /// 单实例最大并发连接数
  final double instanceMaxConnections;

  /// 单机网卡带宽（Mbps）
  final double nicBandwidthMbps;

  /// 目标带宽利用率（%）
  final double targetUtilizationPct;

  /// 单机 CPU 核数（Nginx worker 估算）
  final double cpuCores;

  /// 高可用要求至少 2 台
  final bool highAvailability;

  CapacityInput copyWith({
    double? dailyPv,
    double? peakFactor,
    double? responseTimeMs,
    double? responseSizeKb,
    double? requestBodyKb,
    bool? keepAlive,
    double? keepAliveTimeoutSec,
    double? requestsPerConnection,
    double? safetyMarginPct,
    double? instanceMaxConnections,
    double? nicBandwidthMbps,
    double? targetUtilizationPct,
    double? cpuCores,
    bool? highAvailability,
  }) {
    return CapacityInput(
      dailyPv: dailyPv ?? this.dailyPv,
      peakFactor: peakFactor ?? this.peakFactor,
      responseTimeMs: responseTimeMs ?? this.responseTimeMs,
      responseSizeKb: responseSizeKb ?? this.responseSizeKb,
      requestBodyKb: requestBodyKb ?? this.requestBodyKb,
      keepAlive: keepAlive ?? this.keepAlive,
      keepAliveTimeoutSec: keepAliveTimeoutSec ?? this.keepAliveTimeoutSec,
      requestsPerConnection:
          requestsPerConnection ?? this.requestsPerConnection,
      safetyMarginPct: safetyMarginPct ?? this.safetyMarginPct,
      instanceMaxConnections:
          instanceMaxConnections ?? this.instanceMaxConnections,
      nicBandwidthMbps: nicBandwidthMbps ?? this.nicBandwidthMbps,
      targetUtilizationPct: targetUtilizationPct ?? this.targetUtilizationPct,
      cpuCores: cpuCores ?? this.cpuCores,
      highAvailability: highAvailability ?? this.highAvailability,
    );
  }
}

class CapacityResult {
  const CapacityResult({
    required this.avgQps,
    required this.peakQps,
    required this.activeConcurrency,
    required this.idleConnections,
    required this.totalConnections,
    required this.plannedConnections,
    required this.outboundMbps,
    required this.inboundMbps,
    required this.totalMbps,
    required this.plannedMbps,
    required this.effectiveBandwidthMbps,
    required this.connServers,
    required this.bwServers,
    required this.minServers,
    required this.servers,
    required this.bottleneck,
    required this.perServerConnections,
    required this.perServerPeakQps,
    required this.perServerMbps,
    required this.perServerActive,
    required this.maxQpsPerInstance,
    required this.connUtilPct,
    required this.bwUtilPct,
    required this.dailyOutGb,
    required this.dailyInGb,
    required this.dailyTotalGb,
    required this.monthlyOutTb,
    required this.monthlyInTb,
    required this.monthlyTotalTb,
  });

  final double avgQps;
  final double peakQps;
  final double activeConcurrency;
  final double idleConnections;
  final double totalConnections;
  final double plannedConnections;
  final double outboundMbps;
  final double inboundMbps;
  final double totalMbps;
  final double plannedMbps;
  final double effectiveBandwidthMbps;
  final int connServers;
  final int bwServers;
  final int minServers;
  final int servers;
  final Bottleneck bottleneck;
  final double perServerConnections;
  final double perServerPeakQps;
  final double perServerMbps;
  final double perServerActive;
  final double maxQpsPerInstance;
  final double connUtilPct;
  final double bwUtilPct;
  final double dailyOutGb;
  final double dailyInGb;
  final double dailyTotalGb;
  final double monthlyOutTb;
  final double monthlyInTb;
  final double monthlyTotalTb;
}

class CapacityRisk {
  const CapacityRisk({required this.level, required this.text, this.vars});

  final CapacityRiskLevel level;
  final String text;
  final Map<String, Object?>? vars;
}

class CapacityPreset {
  const CapacityPreset({
    required this.key,
    required this.label,
    required this.desc,
    required this.patch,
  });

  final String key;
  final String label;
  final String desc;

  /// 完整输入模板：应用预设时直接替换当前输入（等价于 `{ ...DEFAULT, ...patch }`）。
  final CapacityInput patch;
}

const CapacityInput kDefaultCapacityInput = CapacityInput(
  dailyPv: 1000000,
  peakFactor: 3,
  responseTimeMs: 200,
  responseSizeKb: 100,
  requestBodyKb: 2,
  keepAlive: true,
  keepAliveTimeoutSec: 5,
  requestsPerConnection: 10,
  safetyMarginPct: 30,
  instanceMaxConnections: 2000,
  nicBandwidthMbps: 1000,
  targetUtilizationPct: 70,
  cpuCores: 8,
  highAvailability: true,
);

const List<CapacityPreset> kCapacityPresets = <CapacityPreset>[
  CapacityPreset(
    key: 'web',
    label: '中小型 Web 站点',
    desc: '100 万 PV/天 · 1Gbps 网卡 · 单机 2000 并发',
    patch: kDefaultCapacityInput,
  ),
  CapacityPreset(
    key: 'seckill',
    label: '高并发电商 / 秒杀',
    desc: '5000 万 PV/天 · 峰值系数 10 · 10Gbps 网卡',
    patch: CapacityInput(
      dailyPv: 50000000,
      peakFactor: 10,
      responseTimeMs: 300,
      responseSizeKb: 120,
      requestBodyKb: 8,
      keepAlive: true,
      keepAliveTimeoutSec: 10,
      requestsPerConnection: 20,
      safetyMarginPct: 50,
      instanceMaxConnections: 10000,
      nicBandwidthMbps: 10000,
      targetUtilizationPct: 60,
      cpuCores: 16,
      highAvailability: true,
    ),
  ),
  CapacityPreset(
    key: 'api',
    label: 'API 微服务',
    desc: '1 亿 PV/天 · 50ms 响应 · 小包高频',
    patch: CapacityInput(
      dailyPv: 100000000,
      peakFactor: 4,
      responseTimeMs: 50,
      responseSizeKb: 4,
      requestBodyKb: 1,
      keepAlive: true,
      keepAliveTimeoutSec: 10,
      requestsPerConnection: 50,
      safetyMarginPct: 30,
      instanceMaxConnections: 5000,
      nicBandwidthMbps: 10000,
      targetUtilizationPct: 60,
      cpuCores: 8,
      highAvailability: true,
    ),
  ),
  CapacityPreset(
    key: 'video',
    label: '视频 / 文件下载服务',
    desc: '1000 万 PV/天 · 单响应 5MB · 带宽瓶颈',
    patch: CapacityInput(
      dailyPv: 10000000,
      peakFactor: 3,
      responseTimeMs: 800,
      responseSizeKb: 5120,
      requestBodyKb: 1,
      keepAlive: false,
      keepAliveTimeoutSec: 5,
      requestsPerConnection: 2,
      safetyMarginPct: 40,
      instanceMaxConnections: 5000,
      nicBandwidthMbps: 10000,
      targetUtilizationPct: 70,
      cpuCores: 8,
      highAvailability: true,
    ),
  ),
  CapacityPreset(
    key: 'internal',
    label: '内部低并发系统',
    desc: '10 万 PV/天 · 4 核 · 高可用至少 2 台',
    patch: CapacityInput(
      dailyPv: 100000,
      peakFactor: 2,
      responseTimeMs: 150,
      responseSizeKb: 50,
      requestBodyKb: 2,
      keepAlive: true,
      keepAliveTimeoutSec: 5,
      requestsPerConnection: 10,
      safetyMarginPct: 30,
      instanceMaxConnections: 1000,
      nicBandwidthMbps: 1000,
      targetUtilizationPct: 70,
      cpuCores: 4,
      highAvailability: true,
    ),
  ),
];

/// 保留 digits 位小数并去掉多余的 0
String fmtNum(double v, [int digits = 1]) {
  if (!v.isFinite) return '0';
  final s = v.toStringAsFixed(digits);
  var trimmed = s.contains('.')
      ? s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
      : s;
  if (trimmed.isEmpty || trimmed == '-') trimmed = '0';
  return trimmed;
}

/// 四位以上整数加千分位
String fmtInt(double v) {
  if (!v.isFinite) return '0';
  // JS Math.round：四舍五入到 +∞（-0.5 → -0）
  final n = (v + 0.5).floor();
  final neg = n < 0;
  final s = (neg ? -n : n).toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return neg ? '-$buf' : buf.toString();
}

/// 校验输入，返回中文错误列表（空表示合法）
List<String> validateInput(CapacityInput inp) {
  final errors = <String>[];
  if (!inp.dailyPv.isFinite || inp.dailyPv <= 0) {
    errors.add('日均请求量（PV/天）必须大于 0');
  }
  if (!inp.peakFactor.isFinite || inp.peakFactor < 1) {
    errors.add('峰值系数必须大于等于 1');
  }
  if (!inp.responseTimeMs.isFinite || inp.responseTimeMs <= 0) {
    errors.add('单请求平均响应时间必须大于 0');
  }
  if (!inp.responseSizeKb.isFinite || inp.responseSizeKb <= 0) {
    errors.add('单请求响应大小必须大于 0');
  }
  if (!inp.requestBodyKb.isFinite || inp.requestBodyKb < 0) {
    errors.add('单请求请求体大小不能小于 0');
  }
  if (!inp.safetyMarginPct.isFinite ||
      inp.safetyMarginPct < 0 ||
      inp.safetyMarginPct > 90) {
    errors.add('安全余量需在 0% 到 90% 之间');
  }
  if (!inp.instanceMaxConnections.isFinite || inp.instanceMaxConnections <= 0) {
    errors.add('单实例最大并发连接数必须大于 0');
  }
  if (!inp.nicBandwidthMbps.isFinite || inp.nicBandwidthMbps <= 0) {
    errors.add('单机网卡带宽必须大于 0');
  }
  if (!inp.targetUtilizationPct.isFinite ||
      inp.targetUtilizationPct <= 0 ||
      inp.targetUtilizationPct > 100) {
    errors.add('目标带宽利用率需在 0% 到 100% 之间');
  }
  if (!inp.cpuCores.isFinite ||
      inp.cpuCores < 1 ||
      !isIntNumber(inp.cpuCores)) {
    errors.add('单机 CPU 核数必须为大于等于 1 的整数');
  }
  if (inp.keepAlive) {
    if (!inp.keepAliveTimeoutSec.isFinite || inp.keepAliveTimeoutSec <= 0) {
      errors.add('Keep-Alive 空闲超时必须大于 0');
    }
    if (!inp.requestsPerConnection.isFinite || inp.requestsPerConnection < 1) {
      errors.add('平均每连接请求数必须大于等于 1');
    }
  }
  return errors;
}

/// JS `Number.isInteger` 的等价实现。
bool isIntNumber(double n) => n.isFinite && n == n.truncateToDouble();

/// 与 JS 模板字面量 / `String(number)` 一致的数值转字符串（整数不带 .0）。
String formatCapacityVar(Object? v) {
  if (v == null) return '';
  if (v is num) {
    if (v is double) {
      if (!v.isFinite) return v.toString();
      if (v == v.truncateToDouble() && v.abs() < 1e21) {
        return v.toInt().toString();
      }
    }
    return v.toString();
  }
  return v.toString();
}

/// 核心估算: Little's Law + 连接/带宽双线台数计算
CapacityResult calculate(CapacityInput inp) {
  final avgQps = inp.dailyPv / 86400;
  final peakQps = avgQps * inp.peakFactor;
  final responseSec = inp.responseTimeMs / 1000;
  final activeConcurrency = peakQps * responseSec;
  final idleConnections = inp.keepAlive
      ? (peakQps / math.max(inp.requestsPerConnection, 1)) *
            inp.keepAliveTimeoutSec
      : 0.0;
  final totalConnections = activeConcurrency + idleConnections;
  final margin = 1 + inp.safetyMarginPct / 100;
  final plannedConnections = totalConnections * margin;
  final outboundMbps = peakQps * inp.responseSizeKb * 1024 * 8 / 1e6;
  final inboundMbps = peakQps * inp.requestBodyKb * 1024 * 8 / 1e6;
  final totalMbps = outboundMbps + inboundMbps;
  final plannedMbps = totalMbps * margin;
  final effectiveBandwidthMbps =
      inp.nicBandwidthMbps * inp.targetUtilizationPct / 100;
  final connServers = math.max(
    1,
    (plannedConnections / math.max(inp.instanceMaxConnections, 1)).ceil(),
  );
  final bwServers = math.max(
    1,
    (plannedMbps / math.max(effectiveBandwidthMbps, 1)).ceil(),
  );
  final minServers = math.max(connServers, bwServers);
  final servers = inp.highAvailability ? math.max(minServers, 2) : minServers;
  final bottleneck = connServers > bwServers
      ? Bottleneck.connections
      : bwServers > connServers
      ? Bottleneck.bandwidth
      : Bottleneck.balanced;
  final perServerConnections = plannedConnections / servers;
  final perServerPeakQps = peakQps / servers;
  final perServerMbps = plannedMbps / servers;
  final perServerActive = activeConcurrency / servers;
  final maxQpsPerInstance =
      inp.instanceMaxConnections / math.max(responseSec, 0.001);
  final connUtilPct =
      perServerConnections / math.max(inp.instanceMaxConnections, 1) * 100;
  final bwUtilPct = perServerMbps / math.max(inp.nicBandwidthMbps, 1) * 100;
  final dailyOutGb = inp.dailyPv * inp.responseSizeKb * 1024 / 1e9;
  final dailyInGb = inp.dailyPv * inp.requestBodyKb * 1024 / 1e9;
  final dailyTotalGb = dailyOutGb + dailyInGb;
  final monthlyOutTb = dailyOutGb * 30 / 1000;
  final monthlyInTb = dailyInGb * 30 / 1000;
  final monthlyTotalTb = dailyTotalGb * 30 / 1000;
  return CapacityResult(
    avgQps: avgQps,
    peakQps: peakQps,
    activeConcurrency: activeConcurrency,
    idleConnections: idleConnections,
    totalConnections: totalConnections,
    plannedConnections: plannedConnections,
    outboundMbps: outboundMbps,
    inboundMbps: inboundMbps,
    totalMbps: totalMbps,
    plannedMbps: plannedMbps,
    effectiveBandwidthMbps: effectiveBandwidthMbps,
    connServers: connServers,
    bwServers: bwServers,
    minServers: minServers,
    servers: servers,
    bottleneck: bottleneck,
    perServerConnections: perServerConnections,
    perServerPeakQps: perServerPeakQps,
    perServerMbps: perServerMbps,
    perServerActive: perServerActive,
    maxQpsPerInstance: maxQpsPerInstance,
    connUtilPct: connUtilPct,
    bwUtilPct: bwUtilPct,
    dailyOutGb: dailyOutGb,
    dailyInGb: dailyInGb,
    dailyTotalGb: dailyTotalGb,
    monthlyOutTb: monthlyOutTb,
    monthlyInTb: monthlyInTb,
    monthlyTotalTb: monthlyTotalTb,
  );
}

int _nextPow2(int n) {
  var p = 1;
  while (p < n) {
    p *= 2;
  }
  return p;
}

/// 生成 Nginx 并发配置建议
String buildNginxConfig(CapacityInput inp, CapacityResult r) {
  final perServerConn = r.perServerConnections.ceil();
  final workerConnections = math.max(1024, _nextPow2(perServerConn * 2));
  final rlimit = workerConnections * 2;
  final timeout = inp.keepAlive ? fmtNum(inp.keepAliveTimeoutSec, 1) : '0';
  return <String>[
    '# Nginx 并发配置建议',
    '# 由 GeekIt 极客在线工具箱「服务器并发与带宽估算器」生成',
    '# 单机按 ${r.servers} 台分摊：规划连接约 ${fmtInt(perServerConn.toDouble())}，'
        '峰值 QPS 约 ${fmtNum(r.perServerPeakQps, 1)}，'
        '带宽约 ${fmtNum(r.perServerMbps, 1)} Mbps',
    '# 计算假设：单机 ${formatCapacityVar(inp.cpuCores)} 核，'
        '反向代理每客户端连接约占 2 个连接槽；纯静态站点可把 worker_connections 减半',
    'worker_processes auto;',
    'worker_rlimit_nofile $rlimit;   # 需同时确保 systemd LimitNOFILE 不小于该值',
    'events {',
    '  worker_connections $workerConnections;',
    '  multi_accept on;',
    '}',
    'http {',
    '  keepalive_timeout ${timeout}s;',
    '  # 建议同时开启 gzip/brotli、静态资源 CDN 与上游 keepalive，降低带宽与连接占用',
    '  # sendfile on; tcp_nopush on; tcp_nodelay on;',
    '}',
    '# 提示：worker_connections × worker_processes 应大于单机规划总连接数，并同步检查系统 ulimit -n 与 fs.file-max。',
  ].join('\n');
}

/// 生成 Spring Boot / Tomcat 并发配置建议
String buildTomcatConfig(CapacityInput inp, CapacityResult r) {
  final threadsMax = math.min(
    2000,
    math.max(200, (r.perServerActive * 4).ceil()),
  );
  final minSpare = math.max(20, (threadsMax * 0.1).ceil());
  final maxConnections = math.max(10000, (r.perServerConnections * 10).ceil());
  final acceptCount = math.max(100, math.min(1000, threadsMax));
  return <String>[
    '# Spring Boot / Tomcat 并发配置建议',
    '# 单机分摊：活跃并发约 ${fmtNum(r.perServerActive, 1)}，'
        '规划连接约 ${fmtInt(r.perServerConnections)}，'
        '单机 QPS 约 ${fmtNum(r.perServerPeakQps, 1)}',
    '# 当前按 ${r.servers} 台分摊、单机 ${formatCapacityVar(inp.cpuCores)} 核估算，'
        '实际线程数请以压测 P99 延迟与 CPU 使用率校准',
    'server.tomcat.threads.max=$threadsMax',
    'server.tomcat.threads.min-spare=$minSpare',
    'server.tomcat.max-connections=$maxConnections',
    'server.tomcat.accept-count=$acceptCount',
    'server.tomcat.connection-timeout=5s',
    '# 如使用连接池/下游依赖，请同时评估数据库连接池、HTTP 客户端连接池与 GC 停顿影响',
  ].join('\n');
}

/// 生成压测与观测命令
String buildBenchmarkCommands(CapacityInput inp, CapacityResult r) {
  final conc = math.max(
    16,
    math.min(2000, (r.perServerConnections * 4).ceil()),
  );
  final threads = math.max(1.0, math.min(8.0, inp.cpuCores));
  return <String>[
    '# 压测与观测命令',
    '# 峰值 QPS 约 ${fmtNum(r.peakQps, 1)}，'
        '单机峰值 QPS 约 ${fmtNum(r.perServerPeakQps, 1)}，'
        '建议先用较低并发摸底再逐步加压',
    '# 将 http://your-service.example.com 替换为实际地址',
    'wrk -t${formatCapacityVar(threads)} -c$conc -d60s --latency http://your-service.example.com/',
    'ab -n 100000 -c $conc -k http://your-service.example.com/',
    'hey -z 60s -c $conc -q 100 http://your-service.example.com/',
    '',
    '# 服务端 TCP 连接、重传与带宽观测',
    'ss -s',
    "ss -ant | awk '{print \$1}' | sort | uniq -c",
    'nstat -az TcpExtListenOverflows TcpExtListenDrops TcpRetransSegs',
    'sar -n DEV 1 10',
    'iftop -i eth0',
  ].join('\n');
}

/// 风险与优化建议
List<CapacityRisk> checkRisks(CapacityInput inp, CapacityResult r) {
  final risks = <CapacityRisk>[];
  if (r.idleConnections > r.activeConcurrency && r.idleConnections > 0) {
    risks.add(
      CapacityRisk(
        level: CapacityRiskLevel.medium,
        text: 'Keep-Alive 空闲连接约 {idle}，已超过活跃请求并发 {active}；注意连接数与文件描述符消耗，可适当降低 keepalive_timeout 或增加每连接请求数。',
        vars: <String, Object?>{
          'idle': fmtInt(r.idleConnections),
          'active': fmtInt(r.activeConcurrency),
        },
      ),
    );
  }
  if (inp.highAvailability && r.minServers < 2) {
    risks.add(
      CapacityRisk(
        level: CapacityRiskLevel.low,
        text: '按当前流量计算最少 {min} 台即可承载，但已启用高可用至少 2 台；可接受冗余成本以换取故障切换能力。',
        vars: <String, Object?>{'min': r.minServers},
      ),
    );
  }
  if (!inp.highAvailability && r.minServers < 2) {
    risks.add(
      const CapacityRisk(
        level: CapacityRiskLevel.medium,
        text: '未启用高可用至少 2 台：单台故障会导致服务中断，生产环境建议开启。',
      ),
    );
  }
  if (inp.safetyMarginPct < 20) {
    risks.add(
      CapacityRisk(
        level: CapacityRiskLevel.medium,
        text: '安全余量仅 {v}%，建议至少保留 20% 到 30% 余量应对流量突发与发布抖动。',
        vars: <String, Object?>{'v': fmtNum(inp.safetyMarginPct, 1)},
      ),
    );
  }
  if (inp.targetUtilizationPct > 80) {
    risks.add(
      CapacityRisk(
        level: CapacityRiskLevel.medium,
        text: '目标带宽利用率 {v}% 偏高，建议控制在 70% 以内，避免突发流量打满网卡。',
        vars: <String, Object?>{'v': fmtNum(inp.targetUtilizationPct, 1)},
      ),
    );
  }
  if (inp.responseTimeMs > 1000) {
    risks.add(
      CapacityRisk(
        level: CapacityRiskLevel.medium,
        text: '单请求响应时间 {v} ms 偏长，慢接口会显著放大并发与线程占用，建议排查慢查询或增加缓存。',
        vars: <String, Object?>{'v': fmtNum(inp.responseTimeMs, 0)},
      ),
    );
  }
  if (inp.responseSizeKb >= 1024) {
    risks.add(
      CapacityRisk(
        level: CapacityRiskLevel.medium,
        text: '单请求响应大小约 {v} KB（≥1MB），大响应体容易成为带宽瓶颈，建议启用压缩、CDN 或对象存储分片下载。',
        vars: <String, Object?>{'v': fmtNum(inp.responseSizeKb, 0)},
      ),
    );
  }
  if (inp.peakFactor >= 8) {
    risks.add(
      CapacityRisk(
        level: CapacityRiskLevel.medium,
        text: '峰值系数 {v} 偏高，请结合活动或秒杀流量曲线预留足够余量并提前压测。',
        vars: <String, Object?>{'v': fmtNum(inp.peakFactor, 1)},
      ),
    );
  }
  if (r.connUtilPct > 60) {
    risks.add(
      CapacityRisk(
        level: CapacityRiskLevel.medium,
        text: '单机连接利用率约 {v}%，接近单实例并发上限，建议增加服务器或提升单实例最大连接数。',
        vars: <String, Object?>{'v': fmtNum(r.connUtilPct, 1)},
      ),
    );
  }
  if (r.bottleneck == Bottleneck.connections) {
    risks.add(
      const CapacityRisk(
        level: CapacityRiskLevel.low,
        text: '当前瓶颈为并发连接与响应时间：连接需求高于带宽需求，优先优化响应时间、减少空闲连接或增加服务器。',
      ),
    );
  }
  if (r.bottleneck == Bottleneck.bandwidth) {
    risks.add(
      const CapacityRisk(
        level: CapacityRiskLevel.low,
        text: '当前瓶颈为带宽：建议启用 gzip/brotli 压缩、静态资源 CDN，或升级网卡/出口带宽。',
      ),
    );
  }
  if (!inp.keepAlive) {
    risks.add(
      const CapacityRisk(
        level: CapacityRiskLevel.low,
        text: '未启用 Keep-Alive：短连接会增加 TCP 握手开销，但可避免空闲连接占用，请结合业务实测取舍。',
      ),
    );
  }
  return risks;
}

const Map<CapacityRiskLevel, String> kCapacityRiskLabel =
    <CapacityRiskLevel, String>{
      CapacityRiskLevel.high: '高',
      CapacityRiskLevel.medium: '中',
      CapacityRiskLevel.low: '低',
    };

/// 复制估算结果用的纯文本摘要
String buildResultSummary(CapacityInput inp, CapacityResult r) {
  final bottleneckText = switch (r.bottleneck) {
    Bottleneck.balanced => '并发与带宽均衡',
    Bottleneck.connections => '并发连接/响应时间',
    Bottleneck.bandwidth => '带宽',
  };
  return <String>[
    '服务器并发与带宽估算结果',
    '日均 PV：${fmtInt(inp.dailyPv)}',
    '平均 QPS：${fmtNum(r.avgQps, 2)}',
    '峰值 QPS：${fmtNum(r.peakQps, 2)}',
    '活跃请求并发：${fmtNum(r.activeConcurrency, 2)}',
    'Keep-Alive 空闲连接：${fmtNum(r.idleConnections, 2)}（峰值总连接 ${fmtNum(r.totalConnections, 2)}）',
    '峰值带宽（双向）：${fmtNum(r.totalMbps, 2)} Mbps'
        '（出 ${fmtNum(r.outboundMbps, 1)} / 入 ${fmtNum(r.inboundMbps, 1)}）',
    '推荐服务器台数：${r.servers} 台（计算最少 ${r.minServers} 台，瓶颈：$bottleneckText）',
    '单机分摊：连接 ${fmtNum(r.perServerConnections, 1)} / 带宽 ${fmtNum(r.perServerMbps, 1)} Mbps / 峰值 QPS 约 ${fmtNum(r.perServerPeakQps, 1)}',
    '单机可承载 QPS：${fmtInt(r.maxQpsPerInstance)}',
    '日流量：${fmtNum(r.dailyTotalGb, 1)} GB（出 ${fmtNum(r.dailyOutGb, 1)} / 入 ${fmtNum(r.dailyInGb, 2)}）',
    '月流量：${fmtNum(r.monthlyTotalTb, 2)} TB（出 ${fmtNum(r.monthlyOutTb, 2)} / 入 ${fmtNum(r.monthlyInTb, 2)}）',
  ].join('\n');
}
