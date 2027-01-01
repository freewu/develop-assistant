// Prometheus 存储容量估算：按活跃序列数、采集间隔、每样本字节、保留天数与磁盘余量
// 估算 TSDB 磁盘需求、写入速率，生成启动参数、告警规则与分析命令，并给出风险提示。
// 纯 Dart 实现，不依赖 Flutter / UI 库。

enum PromRiskLevel { high, medium, low }

extension PromRiskLevelName on PromRiskLevel {
  /// 与 magic-tools 一致的原始字符串（high / medium / low）。
  String get wire => name;
}

class PromStorageInput {
  const PromStorageInput({
    required this.series,
    required this.scrapeInterval,
    required this.bytesPerSample,
    required this.retentionDays,
    required this.diskMargin,
    required this.tsdbPath,
    required this.diskCapacityGb,
    required this.instances,
  });

  /// 活跃时间序列数 (active series)
  final double series;

  /// 采集间隔 (秒)
  final double scrapeInterval;

  /// 每样本占用字节 (压缩后, 常见 1-2)
  final double bytesPerSample;

  /// 保留天数
  final double retentionDays;

  /// 磁盘安全余量 (%)
  final double diskMargin;

  /// TSDB 数据目录 (--storage.tsdb.path)
  final String tsdbPath;

  /// 单节点可用磁盘容量 (GB)
  final double diskCapacityGb;

  /// Prometheus 实例数 (HA 双副本填 2)
  final double instances;

  PromStorageInput copyWith({
    double? series,
    double? scrapeInterval,
    double? bytesPerSample,
    double? retentionDays,
    double? diskMargin,
    String? tsdbPath,
    double? diskCapacityGb,
    double? instances,
  }) {
    return PromStorageInput(
      series: series ?? this.series,
      scrapeInterval: scrapeInterval ?? this.scrapeInterval,
      bytesPerSample: bytesPerSample ?? this.bytesPerSample,
      retentionDays: retentionDays ?? this.retentionDays,
      diskMargin: diskMargin ?? this.diskMargin,
      tsdbPath: tsdbPath ?? this.tsdbPath,
      diskCapacityGb: diskCapacityGb ?? this.diskCapacityGb,
      instances: instances ?? this.instances,
    );
  }
}

class PromStorageResult {
  const PromStorageResult({
    required this.samplesPerSec,
    required this.dailySamples,
    required this.dailyBytes,
    required this.dailyGb,
    required this.retentionGb,
    required this.suggestedDiskGb,
    required this.diskUsagePct,
    required this.supportDays,
    required this.recommendedRetentionSizeGb,
    required this.writeRateMBps,
    required this.monthlyGb,
    required this.yearlyGb,
    required this.totalDiskGb,
    required this.headMemoryMb,
  });

  /// 每秒样本数
  final double samplesPerSec;

  /// 每日样本数
  final double dailySamples;

  /// 日增字节数
  final double dailyBytes;

  /// 日增数据量 (GB, 1 GB = 10^9 字节)
  final double dailyGb;

  /// 保留期单实例数据量 (GB)
  final double retentionGb;

  /// 单实例建议磁盘 (GB, 含磁盘余量)
  final double suggestedDiskGb;

  /// 单节点磁盘占用率 (%)
  final double diskUsagePct;

  /// 按当前磁盘容量可支撑天数
  final double supportDays;

  /// 推荐 --storage.tsdb.retention.size (GB, 磁盘容量 85%)
  final int recommendedRetentionSizeGb;

  /// 写入速率 (MB/s, 压缩后)
  final double writeRateMBps;

  /// 月增数据量 (GB)
  final double monthlyGb;

  /// 年增数据量 (GB)
  final double yearlyGb;

  /// 全部实例总磁盘需求 (GB)
  final double totalDiskGb;

  /// Head 内存粗估 (MB, 3 KB/序列)
  final double headMemoryMb;
}

class PromRisk {
  const PromRisk({required this.level, required this.text, this.vars});

  final PromRiskLevel level;
  final String text;
  final Map<String, Object?>? vars;
}

class PromStoragePatch {
  const PromStoragePatch({
    this.series,
    this.scrapeInterval,
    this.bytesPerSample,
    this.retentionDays,
    this.diskMargin,
    this.tsdbPath,
    this.diskCapacityGb,
    this.instances,
  });

  final double? series;
  final double? scrapeInterval;
  final double? bytesPerSample;
  final double? retentionDays;
  final double? diskMargin;
  final String? tsdbPath;
  final double? diskCapacityGb;
  final double? instances;

  /// 把补丁合并到给定输入上（等价于 JS 的 `{ ...base, ...patch }`）。
  PromStorageInput applyTo(PromStorageInput base) => base.copyWith(
    series: series,
    scrapeInterval: scrapeInterval,
    bytesPerSample: bytesPerSample,
    retentionDays: retentionDays,
    diskMargin: diskMargin,
    tsdbPath: tsdbPath,
    diskCapacityGb: diskCapacityGb,
    instances: instances,
  );
}

class PromStoragePreset {
  const PromStoragePreset({
    required this.key,
    required this.label,
    required this.desc,
    required this.patch,
  });

  final String key;
  final String label;
  final String desc;
  final PromStoragePatch patch;
}

/// 默认输入: 中小规模监控 (100,000 序列 / 15s / 15 天 / 200GB / 1 实例)
const PromStorageInput kDefaultPromStorageInput = PromStorageInput(
  series: 100000,
  scrapeInterval: 15,
  bytesPerSample: 1.5,
  retentionDays: 15,
  diskMargin: 25,
  tsdbPath: '/var/lib/prometheus',
  diskCapacityGb: 200,
  instances: 1,
);

const List<PromStoragePreset> kPromStoragePresets = <PromStoragePreset>[
  PromStoragePreset(
    key: 'small',
    label: '中小规模监控',
    desc: '100,000 序列 · 15 s · 15 天 · 200 GB × 1 实例',
    patch: PromStoragePatch(
      series: 100000,
      scrapeInterval: 15,
      retentionDays: 15,
      diskCapacityGb: 200,
      instances: 1,
      bytesPerSample: 1.5,
      diskMargin: 25,
      tsdbPath: '/var/lib/prometheus',
    ),
  ),
  PromStoragePreset(
    key: 'ha',
    label: '生产标准（HA 双实例）',
    desc: '500,000 序列 · 15 s · 30 天 · 500 GB × 2 实例',
    patch: PromStoragePatch(
      series: 500000,
      scrapeInterval: 15,
      retentionDays: 30,
      diskCapacityGb: 500,
      instances: 2,
      bytesPerSample: 1.5,
      diskMargin: 25,
      tsdbPath: '/var/lib/prometheus',
    ),
  ),
  PromStoragePreset(
    key: 'large',
    label: '大规模监控集群',
    desc: '2,000,000 序列 · 15 s · 30 天 · 2000 GB × 2 实例',
    patch: PromStoragePatch(
      series: 2000000,
      scrapeInterval: 15,
      retentionDays: 30,
      diskCapacityGb: 2000,
      instances: 2,
      bytesPerSample: 1.5,
      diskMargin: 25,
      tsdbPath: '/var/lib/prometheus',
    ),
  ),
  PromStoragePreset(
    key: 'fast',
    label: '高频采集（5s）',
    desc: '500,000 序列 · 5 s · 15 天 · 1000 GB × 1 实例',
    patch: PromStoragePatch(
      series: 500000,
      scrapeInterval: 5,
      retentionDays: 15,
      diskCapacityGb: 1000,
      instances: 1,
      bytesPerSample: 1.5,
      diskMargin: 25,
      tsdbPath: '/var/lib/prometheus',
    ),
  ),
  PromStoragePreset(
    key: 'long',
    label: '长期保留（90 天）',
    desc: '200,000 序列 · 30 s · 90 天 · 1000 GB × 1 实例',
    patch: PromStoragePatch(
      series: 200000,
      scrapeInterval: 30,
      retentionDays: 90,
      diskCapacityGb: 1000,
      instances: 1,
      bytesPerSample: 1.5,
      diskMargin: 25,
      tsdbPath: '/var/lib/prometheus',
    ),
  ),
];

bool _isPos(double n) => n.isFinite && n > 0;

bool _isInteger(double n) => n.isFinite && n == n.truncateToDouble();

/// 与 JS `String(number)` 一致的数值转字符串（整数不带 .0）。
String formatPromVar(Object? v) {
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

/// 校验输入, 返回中文错误列表 (空数组表示合法)
List<String> validatePromStorage(PromStorageInput inp) {
  final errors = <String>[];
  if (!_isPos(inp.series)) {
    errors.add('活跃时间序列数必须大于 0');
  } else if (!_isInteger(inp.series)) {
    errors.add('活跃时间序列数必须为整数');
  }
  if (!_isPos(inp.scrapeInterval)) {
    errors.add('采集间隔必须大于 0 秒');
  } else if (inp.scrapeInterval > 3600) {
    errors.add('采集间隔不应超过 3600 秒');
  }
  if (!_isPos(inp.bytesPerSample)) {
    errors.add('每样本占用字节数必须大于 0');
  } else if (inp.bytesPerSample > 10) {
    errors.add('每样本占用字节数不应超过 10（常见 1–2 字节）');
  }
  if (!_isPos(inp.retentionDays)) {
    errors.add('保留天数必须大于 0');
  }
  if (!inp.diskMargin.isFinite || inp.diskMargin < 0) {
    errors.add('磁盘安全余量不能小于 0');
  } else if (inp.diskMargin > 90) {
    errors.add('磁盘安全余量不应超过 90%');
  }
  final path = inp.tsdbPath.trim();
  if (path.isEmpty) {
    errors.add('TSDB 数据目录不能为空');
  } else if (!path.startsWith('/')) {
    errors.add('TSDB 数据目录必须为绝对路径（以 / 开头）');
  }
  if (!_isPos(inp.diskCapacityGb)) {
    errors.add('单节点可用磁盘容量必须大于 0');
  }
  if (!inp.instances.isFinite || inp.instances < 1) {
    errors.add('Prometheus 实例数不能小于 1');
  } else if (!_isInteger(inp.instances)) {
    errors.add('Prometheus 实例数必须为整数');
  }
  return errors;
}

/// 核心计算: 估算样本量、磁盘需求、占用率与各类派生指标
PromStorageResult calculatePromStorage(PromStorageInput inp) {
  final safeInterval = _isPos(inp.scrapeInterval) ? inp.scrapeInterval : 1.0;
  final safeSeries = _isPos(inp.series) ? inp.series : 0.0;
  final safeBytes = _isPos(inp.bytesPerSample) ? inp.bytesPerSample : 0.0;
  final safeDays = _isPos(inp.retentionDays) ? inp.retentionDays : 0.0;
  final safeMargin = inp.diskMargin.isFinite && inp.diskMargin >= 0
      ? inp.diskMargin
      : 0.0;
  final safeCapacity = _isPos(inp.diskCapacityGb) ? inp.diskCapacityGb : 0.0;
  final safeInstances = _isPos(inp.instances) ? inp.instances : 1.0;

  final samplesPerSec = safeSeries / safeInterval;
  final dailySamples = samplesPerSec * 86400;
  final dailyBytes = dailySamples * safeBytes;
  final dailyGb = dailyBytes / 1e9;
  final retentionGb = dailyGb * safeDays;
  final marginFactor = 1 + safeMargin / 100;
  final suggestedDiskGb = retentionGb * marginFactor;
  final diskUsagePct = safeCapacity > 0
      ? (suggestedDiskGb / safeCapacity) * 100
      : 0.0;
  final supportDays = dailyGb > 0
      ? safeCapacity / (dailyGb * marginFactor)
      : 0.0;
  final recommendedRetentionSizeGb = (safeCapacity * 0.85).floor();
  final writeRateMBps = dailyBytes / 86400 / 1e6;
  final monthlyGb = dailyGb * 30;
  final yearlyGb = dailyGb * 365;
  final totalDiskGb = suggestedDiskGb * safeInstances;
  final headMemoryMb = (safeSeries * 3 * 1024) / 1e6;

  return PromStorageResult(
    samplesPerSec: samplesPerSec,
    dailySamples: dailySamples,
    dailyBytes: dailyBytes,
    dailyGb: dailyGb,
    retentionGb: retentionGb,
    suggestedDiskGb: suggestedDiskGb,
    diskUsagePct: diskUsagePct,
    supportDays: supportDays,
    recommendedRetentionSizeGb: recommendedRetentionSizeGb,
    writeRateMBps: writeRateMBps,
    monthlyGb: monthlyGb,
    yearlyGb: yearlyGb,
    totalDiskGb: totalDiskGb,
    headMemoryMb: headMemoryMb,
  );
}

/// 千分位格式化, 固定小数位
String fmtNumber(double n, [int digits = 0]) {
  if (!n.isFinite) return '0';
  final fixed = n.toStringAsFixed(digits);
  if (fixed.contains('e') || fixed.contains('E')) return fixed;
  final negative = fixed.startsWith('-');
  final body = negative ? fixed.substring(1) : fixed;
  final dot = body.indexOf('.');
  final intPart = dot < 0 ? body : body.substring(0, dot);
  final fracPart = dot < 0 ? '' : body.substring(dot);
  final buf = StringBuffer();
  for (var i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) buf.write(',');
    buf.write(intPart[i]);
  }
  return '${negative ? '-' : ''}$buf$fracPart';
}

/// 每秒样本数, 例如 6,666.7
String fmtSampleRate(double n) => fmtNumber(n, 1);

/// 日增数据量: 小于 1 GB 时换算为 MB (按 1 GB = 1024 MB 展示), 否则显示 GB
String fmtDailySize(double dailyGb) {
  if (!dailyGb.isFinite || dailyGb <= 0) return '0 MB';
  if (dailyGb < 1) return '${(dailyGb * 1024).toStringAsFixed(1)} MB';
  return '${dailyGb.toStringAsFixed(2)} GB';
}

/// 磁盘占用百分比, 例如 8.1
String fmtPercent(double n) {
  if (!n.isFinite) return '0.0';
  return n.toStringAsFixed(1);
}

/// 依据输入与结果给出风险与建议
List<PromRisk> checkPromStorageRisks(
  PromStorageInput inp,
  PromStorageResult result,
) {
  final risks = <PromRisk>[];
  final instances = inp.instances.isFinite && inp.instances >= 1
      ? inp.instances
      : 1.0;

  if (instances < 2) {
    risks.add(
      PromRisk(
        level: PromRiskLevel.medium,
        text: '当前按 {n} 个 Prometheus 实例估算；Prometheus 本身无高可用能力，生产环境建议部署双实例采集相同目标（存储按 2 份计算）或使用支持多副本的远程存储。',
        vars: <String, Object?>{'n': instances},
      ),
    );
  }
  if (inp.series >= 1000000) {
    risks.add(
      PromRisk(
        level: PromRiskLevel.medium,
        text: '活跃时间序列数达到 {series}，属于高基数场景：TSDB 内存与磁盘开销会快速上升，建议控制标签基数或拆分采集。',
        vars: <String, Object?>{'series': fmtNumber(inp.series)},
      ),
    );
  }
  if (_isPos(inp.scrapeInterval) && inp.scrapeInterval < 10) {
    risks.add(
      PromRisk(
        level: PromRiskLevel.medium,
        text: '采集间隔仅 {interval} 秒，过短的采集间隔会显著放大样本量、磁盘与内存占用，建议不低于 15 秒。',
        vars: <String, Object?>{'interval': inp.scrapeInterval},
      ),
    );
  }
  if (_isPos(inp.bytesPerSample) &&
      (inp.bytesPerSample < 1 || inp.bytesPerSample > 2)) {
    risks.add(
      PromRisk(
        level: PromRiskLevel.medium,
        text: '每样本占用字节数 {bytes} 偏离常见经验范围（1–2 字节/样本），估算结果可能偏差较大，建议用 promtool tsdb analyze 校准。',
        vars: <String, Object?>{'bytes': inp.bytesPerSample},
      ),
    );
  }
  if (inp.diskMargin.isFinite && inp.diskMargin < 20) {
    risks.add(
      PromRisk(
        level: PromRiskLevel.high,
        text: '磁盘安全余量仅 {margin}%，低于建议的 20%，WAL 与 compaction 峰值可能写满磁盘，建议提高到 20%–30%。',
        vars: <String, Object?>{'margin': inp.diskMargin},
      ),
    );
  }
  if (_isPos(inp.retentionDays) && inp.retentionDays > 90) {
    risks.add(
      PromRisk(
        level: PromRiskLevel.low,
        text: '保留天数达到 {days} 天，长期保留会显著增加磁盘需求，建议配合 remote_write / Thanos / Mimir 等长期存储方案。',
        vars: <String, Object?>{'days': inp.retentionDays},
      ),
    );
  }
  if (_isPos(inp.diskCapacityGb) &&
      result.suggestedDiskGb > inp.diskCapacityGb) {
    risks.add(
      PromRisk(
        level: PromRiskLevel.high,
        text: '预计单实例需要 {need} GB 磁盘，已超过单节点可用容量 {cap} GB，请扩容磁盘或缩短保留天数 / 降低序列规模。',
        vars: <String, Object?>{
          'need': result.suggestedDiskGb.toStringAsFixed(1),
          'cap': inp.diskCapacityGb,
        },
      ),
    );
  } else if (result.diskUsagePct > 85) {
    risks.add(
      PromRisk(
        level: PromRiskLevel.high,
        text: '单节点磁盘占用率约 {pct}%，已超过 85% 安全阈值，建议扩容或调整 retention.size 与保留策略。',
        vars: <String, Object?>{'pct': fmtPercent(result.diskUsagePct)},
      ),
    );
  }
  return risks;
}

PromRiskLevel overallPromRisk(List<PromRisk> risks) {
  if (risks.any((x) => x.level == PromRiskLevel.high)) {
    return PromRiskLevel.high;
  }
  if (risks.any((x) => x.level == PromRiskLevel.medium)) {
    return PromRiskLevel.medium;
  }
  return PromRiskLevel.low;
}

const Map<PromRiskLevel, String> kPromRiskLabel = <PromRiskLevel, String>{
  PromRiskLevel.high: '高',
  PromRiskLevel.medium: '中',
  PromRiskLevel.low: '低',
};

/// 生成 Prometheus 启动参数建议
String buildPromStartupArgs(PromStorageInput inp, PromStorageResult result) {
  final path = inp.tsdbPath.trim().isEmpty
      ? '/var/lib/prometheus'
      : inp.tsdbPath.trim();
  final retentionDays = _isPos(inp.retentionDays) ? inp.retentionDays : 0.0;
  final retentionSize = result.recommendedRetentionSizeGb;
  final daysText = formatPromVar(retentionDays);
  return <String>[
    '# Prometheus 启动参数建议（systemd ExecStart 或容器 args 均可参考）',
    'prometheus \\',
    '  --config.file=/etc/prometheus/prometheus.yml \\',
    '  --storage.tsdb.path=$path \\',
    '  --storage.tsdb.retention.time=${daysText}d \\',
    '  --storage.tsdb.retention.size=${retentionSize}GB \\',
    '  --storage.tsdb.wal-compression \\',
    '  --web.enable-lifecycle',
    '# 说明：',
    '# - retention.time 按 $daysText 天保留；retention.size=${retentionSize}GB 为单节点磁盘 85% 安全上限',
    '# - 两者同时生效，任一条件先达到都会触发清理；若预计保留期数据 ${result.suggestedDiskGb.toStringAsFixed(1)} GB 超过磁盘，请优先扩容或缩短保留时间',
    '# - 数据目录建议独立分区或独立磁盘，文件系统预留至少 20% 空间给 WAL 与 compaction 峰值',
  ].join('\n');
}

/// 生成告警规则 (node_exporter 磁盘预测 + TSDB 指标)
String buildPromAlertRules(PromStorageInput inp, PromStorageResult result) {
  final path = inp.tsdbPath.trim().isEmpty
      ? '/var/lib/prometheus'
      : inp.tsdbPath.trim();
  final days = _isPos(inp.retentionDays) ? inp.retentionDays : 0.0;
  final daysText = formatPromVar(days);
  return <String>[
    '# Prometheus 磁盘与 TSDB 告警规则建议（保存为 /etc/prometheus/rules/tsdb-storage.yml）',
    'groups:',
    '  - name: prometheus-tsdb-storage',
    '    rules:',
    '      - alert: PrometheusTSDBDiskFullIn7Days',
    '        expr: |',
    '          predict_linear(node_filesystem_avail_bytes{mountpoint="$path"}[6h], 7 * 86400) < 0',
    '        for: 30m',
    '        labels:',
    '          severity: critical',
    '        annotations:',
    '          summary: "Prometheus TSDB 磁盘预计 7 天内写满"',
    '          description: "按当前增长趋势，{{ \$labels.instance }} 的数据目录将在 7 天内写满（目标保留 $daysText 天，预计需要 ${result.suggestedDiskGb.toStringAsFixed(1)} GB），请扩容或缩短 --storage.tsdb.retention.time。"',
    '      - alert: PrometheusTSDBDiskUsageHigh',
    '        expr: |',
    '          (1 - node_filesystem_avail_bytes{mountpoint="$path"} / node_filesystem_size_bytes{mountpoint="$path"}) * 100 > 85',
    '        for: 15m',
    '        labels:',
    '          severity: warning',
    '        annotations:',
    '          summary: "Prometheus TSDB 磁盘使用率超过 85%"',
    '          description: "{{ \$labels.instance }} 磁盘使用率 {{ \$value | printf \\"%.1f\\" }}%，请检查 retention.size 与磁盘容量。"',
    '      - alert: PrometheusTSDBHighSeriesGrowth',
    '        expr: |',
    '          (prometheus_tsdb_head_series - prometheus_tsdb_head_series offset 1h) / prometheus_tsdb_head_series * 100 > 20',
    '        for: 30m',
    '        labels:',
    '          severity: warning',
    '        annotations:',
    '          summary: "Prometheus 活跃序列数 1 小时内增长超过 20%"',
    '          description: "{{ \$labels.instance }} 活跃序列增长异常，请排查高基数指标或新接入目标。"',
    '      - alert: PrometheusTSDBCompactionFailed',
    '        expr: |',
    '          increase(prometheus_tsdb_compactions_failed_total[1h]) > 0',
    '        for: 10m',
    '        labels:',
    '          severity: critical',
    '        annotations:',
    '          summary: "Prometheus TSDB compaction 失败"',
    '          description: "{{ \$labels.instance }} 最近 1 小时出现 compaction 失败，请检查磁盘空间与 promtool tsdb analyze 结果。"',
  ].join('\n');
}

/// 生成分析排查命令 (promtool / du / PromQL)
String buildPromAnalysisCommands(
  PromStorageInput inp,
  PromStorageResult result,
) {
  final path = inp.tsdbPath.trim().isEmpty
      ? '/var/lib/prometheus'
      : inp.tsdbPath.trim();
  final series = _isPos(inp.series) ? fmtNumber(inp.series) : '0';
  return <String>[
    '# 1. 分析 TSDB 块与标签基数（在 Prometheus 数据目录本机执行）',
    'promtool tsdb analyze $path',
    '# 2. 查看数据目录占用与各 block 大小',
    'du -sh $path',
    'du -sh $path/*',
    '# 3. 查看活跃序列数、样本写入量、block 占用与 compaction 失败次数',
    "curl -s 'http://localhost:9090/api/v1/query?query=prometheus_tsdb_head_series'",
    "curl -s 'http://localhost:9090/api/v1/query?query=prometheus_tsdb_head_samples_appended_total'",
    "curl -s 'http://localhost:9090/api/v1/query?query=prometheus_tsdb_storage_blocks_bytes'",
    "curl -s 'http://localhost:9090/api/v1/query?query=prometheus_tsdb_compactions_failed_total'",
    '# 4. 按指标名统计序列基数 Top 20（定位高基数指标；当前估算活跃序列数 $series）',
    'topk(20, count by (__name__) ({__name__=~".+"}))',
    '# 5. 按 job 汇总抓取样本数 Top 20，定位采集规模增长来源',
    'topk(20, sum by (job) (scrape_samples_scraped))',
    '# 6. 对比估算值与实际磁盘占用，回填每样本字节数进行校准',
    'du -sb $path',
  ].join('\n');
}

/// 生成可复制的估算结果摘要文本
String buildPromSummary(PromStorageInput inp, PromStorageResult result) {
  final recommendedSize = result.recommendedRetentionSizeGb;
  return <String>[
    'Prometheus 存储容量估算结果',
    '每秒样本数: ${fmtSampleRate(result.samplesPerSec)} samples/s',
    '日增数据量: ${fmtDailySize(result.dailyGb)} / 天',
    '保留期单实例数据: ${result.retentionGb.toStringAsFixed(2)} GB',
    '单实例建议磁盘: ${result.suggestedDiskGb.toStringAsFixed(1)} GB',
    '单节点磁盘占用: ${result.suggestedDiskGb.toStringAsFixed(1)} GB / ${formatPromVar(inp.diskCapacityGb)} GB (${fmtPercent(result.diskUsagePct)}%)',
    '按当前磁盘容量约可支撑: ${result.supportDays.toStringAsFixed(1)} 天（目标保留 ${formatPromVar(inp.retentionDays)} 天，含 ${formatPromVar(inp.diskMargin)}% 余量）',
    '推荐 --storage.tsdb.retention.size=${recommendedSize}GB',
    '每日样本数: ${fmtNumber(result.dailySamples)}',
    '写入速率（压缩后）: ${result.writeRateMBps.toStringAsFixed(2)} MB/s',
    '月增 / 年增数据量: ${result.monthlyGb.toStringAsFixed(2)} GB / ${result.yearlyGb.toStringAsFixed(2)} GB',
    '全部 ${formatPromVar(inp.instances)} 个实例总磁盘需求: ${result.totalDiskGb.toStringAsFixed(1)} GB',
    'Head 内存粗估（3 KB/序列）: ${result.headMemoryMb.toStringAsFixed(1)} MB',
  ].join('\n');
}
