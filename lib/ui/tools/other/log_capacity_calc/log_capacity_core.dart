import 'dart:convert';
import 'dart:math' as math;

/// 日志容量与保留估算：估算日志存储需求、ES 分片与节点容量，
/// 并生成 ILM / logrotate / Loki 配置建议。
enum RiskLevel { high, medium, low }

class LogCapacityInput {
  const LogCapacityInput({
    required this.singleHostDailyGb,
    required this.hosts,
    required this.compressionRatio,
    required this.replicas,
    required this.overheadPct,
    required this.retentionDays,
    required this.nodeDiskTb,
    required this.nodeDiskCount,
    required this.watermarkPct,
    required this.shardTargetGb,
    required this.localRetentionDays,
    required this.rotateSizeMb,
  });

  final double singleHostDailyGb;
  final double hosts;
  final double compressionRatio;
  final double replicas;
  final double overheadPct;
  final double retentionDays;
  final double nodeDiskTb;
  final double nodeDiskCount;
  final double watermarkPct;
  final double shardTargetGb;
  final double localRetentionDays;
  final double rotateSizeMb;

  LogCapacityInput copyWith({
    double? singleHostDailyGb,
    double? hosts,
    double? compressionRatio,
    double? replicas,
    double? overheadPct,
    double? retentionDays,
    double? nodeDiskTb,
    double? nodeDiskCount,
    double? watermarkPct,
    double? shardTargetGb,
    double? localRetentionDays,
    double? rotateSizeMb,
  }) => LogCapacityInput(
    singleHostDailyGb: singleHostDailyGb ?? this.singleHostDailyGb,
    hosts: hosts ?? this.hosts,
    compressionRatio: compressionRatio ?? this.compressionRatio,
    replicas: replicas ?? this.replicas,
    overheadPct: overheadPct ?? this.overheadPct,
    retentionDays: retentionDays ?? this.retentionDays,
    nodeDiskTb: nodeDiskTb ?? this.nodeDiskTb,
    nodeDiskCount: nodeDiskCount ?? this.nodeDiskCount,
    watermarkPct: watermarkPct ?? this.watermarkPct,
    shardTargetGb: shardTargetGb ?? this.shardTargetGb,
    localRetentionDays: localRetentionDays ?? this.localRetentionDays,
    rotateSizeMb: rotateSizeMb ?? this.rotateSizeMb,
  );
}

const LogCapacityInput kDefaultLogCapacityInput = LogCapacityInput(
  singleHostDailyGb: 5,
  hosts: 10,
  compressionRatio: 4,
  replicas: 2,
  overheadPct: 10,
  retentionDays: 30,
  nodeDiskTb: 4,
  nodeDiskCount: 1,
  watermarkPct: 85,
  shardTargetGb: 30,
  localRetentionDays: 7,
  rotateSizeMb: 1000,
);

class LogCapacityPreset {
  const LogCapacityPreset(this.key, this.patch);
  final String key;
  final Map<String, double> patch;
}

const List<LogCapacityPreset> kLogCapacityPresets = <LogCapacityPreset>[
  LogCapacityPreset('p1', <String, double>{
    'hosts': 10,
    'singleHostDailyGb': 5,
    'retentionDays': 30,
  }),
  LogCapacityPreset('p2', <String, double>{
    'hosts': 50,
    'singleHostDailyGb': 20,
    'retentionDays': 15,
  }),
  LogCapacityPreset('p3', <String, double>{
    'hosts': 3,
    'singleHostDailyGb': 1,
    'retentionDays': 90,
  }),
  LogCapacityPreset('p4', <String, double>{
    'hosts': 100,
    'singleHostDailyGb': 50,
    'retentionDays': 7,
  }),
];

LogCapacityInput applyLogCapacityPreset(LogCapacityPreset preset) {
  const d = kDefaultLogCapacityInput;
  final p = preset.patch;
  return d.copyWith(
    hosts: p['hosts'],
    singleHostDailyGb: p['singleHostDailyGb'],
    retentionDays: p['retentionDays'],
  );
}

class LogCapacityResult {
  const LogCapacityResult({
    required this.dailyRawGb,
    required this.dailySingleStoredGb,
    required this.dailyTotalGb,
    required this.totalRawGb,
    required this.storageGb,
    required this.avgWriteMbps,
    required this.monthlyGb,
    required this.effectiveRatio,
    required this.shardsPerDay,
    required this.avgShardGb,
    required this.primaryShardsTotal,
    required this.totalShardsWithReplicas,
    required this.nodeBareTb,
    required this.nodeEffectiveTb,
    required this.storageTb,
    required this.minNodes,
    required this.clusterBareTb,
    required this.clusterEffectiveTb,
    required this.clusterUsagePct,
    required this.rotatePerDay,
    required this.rotateFiles,
    required this.localDiskGb,
  });

  final double dailyRawGb;
  final double dailySingleStoredGb;
  final double dailyTotalGb;
  final double totalRawGb;
  final double storageGb;
  final double avgWriteMbps;
  final double monthlyGb;
  final double effectiveRatio;
  final int shardsPerDay;
  final double avgShardGb;
  final int primaryShardsTotal;
  final int totalShardsWithReplicas;
  final double nodeBareTb;
  final double nodeEffectiveTb;
  final double storageTb;
  final int minNodes;
  final double clusterBareTb;
  final double clusterEffectiveTb;
  final double clusterUsagePct;
  final int rotatePerDay;
  final int rotateFiles;
  final double localDiskGb;
}

class LogRisk {
  const LogRisk(this.level, this.text);
  final RiskLevel level;
  final String text;
}

List<String> validateLogCapacity(LogCapacityInput inp) {
  final errors = <String>[];
  if (!(inp.singleHostDailyGb > 0)) errors.add('单机日均日志量必须大于 0');
  if (!(inp.hosts >= 1)) errors.add('主机数量必须 ≥ 1');
  if (!(inp.compressionRatio >= 1)) errors.add('压缩比必须 ≥ 1');
  if (!(inp.replicas >= 1)) errors.add('存储副本数必须 ≥ 1');
  if (inp.overheadPct < 0 || inp.overheadPct > 200) {
    errors.add('索引与元数据开销需在 0-200% 之间');
  }
  if (!(inp.retentionDays >= 1)) errors.add('日志保留天数必须 ≥ 1');
  if (!(inp.nodeDiskTb > 0)) errors.add('单节点磁盘容量必须大于 0');
  if (!(inp.nodeDiskCount >= 1)) errors.add('单节点磁盘数必须 ≥ 1');
  if (!(inp.watermarkPct > 0) || inp.watermarkPct > 100) {
    errors.add('水位上限需在 1-100% 之间');
  }
  if (!(inp.shardTargetGb > 0)) errors.add('ES 单分片目标大小必须大于 0');
  if (!(inp.localRetentionDays >= 1)) errors.add('本机保留天数必须 ≥ 1');
  if (!(inp.rotateSizeMb >= 1)) errors.add('单文件轮转阈值必须 ≥ 1');
  return errors;
}

LogCapacityResult calcLogCapacity(LogCapacityInput inp) {
  final dailyRawGb = inp.singleHostDailyGb * inp.hosts;
  final dailySingleStoredGb =
      dailyRawGb / inp.compressionRatio * (1 + inp.overheadPct / 100);
  final dailyTotalGb = dailySingleStoredGb * inp.replicas;
  final totalRawGb = dailyRawGb * inp.retentionDays;
  final storageGb = dailyTotalGb * inp.retentionDays;
  final avgWriteMbps = dailyRawGb * 1000 / 86400;
  final monthlyGb = dailyTotalGb * 30;
  final effectiveRatio = storageGb > 0 ? totalRawGb / storageGb : 0.0;
  final shardsPerDay = math.max(
    1,
    (dailySingleStoredGb / inp.shardTargetGb).ceil(),
  );
  final avgShardGb = dailySingleStoredGb / shardsPerDay;
  final primaryShardsTotal = (shardsPerDay * inp.retentionDays).round();
  final totalShardsWithReplicas = (primaryShardsTotal * inp.replicas).round();
  final nodeBareTb = inp.nodeDiskTb * inp.nodeDiskCount;
  final nodeEffectiveTb = nodeBareTb * inp.watermarkPct / 100;
  final storageTb = storageGb / 1000;
  final minNodes = nodeEffectiveTb > 0
      ? math.max(1, (storageTb / nodeEffectiveTb).ceil())
      : 1;
  final clusterBareTb = nodeBareTb * minNodes;
  final clusterEffectiveTb = nodeEffectiveTb * minNodes;
  final clusterUsagePct = clusterEffectiveTb > 0
      ? storageTb / clusterEffectiveTb * 100
      : 0.0;
  final rotatePerDay = math.max(
    1,
    (inp.singleHostDailyGb * 1024 / inp.rotateSizeMb).ceil(),
  );
  final rotateFiles = rotatePerDay * inp.localRetentionDays.round();
  final localDiskGb =
      inp.singleHostDailyGb +
      inp.singleHostDailyGb * inp.localRetentionDays / inp.compressionRatio;
  return LogCapacityResult(
    dailyRawGb: dailyRawGb,
    dailySingleStoredGb: dailySingleStoredGb,
    dailyTotalGb: dailyTotalGb,
    totalRawGb: totalRawGb,
    storageGb: storageGb,
    avgWriteMbps: avgWriteMbps,
    monthlyGb: monthlyGb,
    effectiveRatio: effectiveRatio,
    shardsPerDay: shardsPerDay,
    avgShardGb: avgShardGb,
    primaryShardsTotal: primaryShardsTotal,
    totalShardsWithReplicas: totalShardsWithReplicas,
    nodeBareTb: nodeBareTb,
    nodeEffectiveTb: nodeEffectiveTb,
    storageTb: storageTb,
    minNodes: minNodes,
    clusterBareTb: clusterBareTb,
    clusterEffectiveTb: clusterEffectiveTb,
    clusterUsagePct: clusterUsagePct,
    rotatePerDay: rotatePerDay,
    rotateFiles: rotateFiles,
    localDiskGb: localDiskGb,
  );
}

String _trimNum(num n, [int digits = 2]) {
  if (n is double && !n.isFinite) return '—';
  var s = n.toStringAsFixed(digits);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return s;
}

String formatGb(double gb) {
  if (!gb.isFinite) return '—';
  if (gb.abs() >= 1000) return '${_trimNum(gb / 1000, 2)} TB';
  return '${_trimNum(gb, 1)} GB';
}

String formatRate(double mbps) => '${_trimNum(mbps, 2)} MB/s';

/// 生成 ES ILM 策略 JSON。
String buildEsIlm(LogCapacityInput inp) {
  final warmAge = math.min(7, math.max(1, inp.retentionDays)).round();
  final policy = <String, dynamic>{
    'policy': {
      'phases': {
        'hot': {
          'actions': {
            'rollover': {
              'max_primary_shard_size': '${_trimNum(inp.shardTargetGb, 2)}gb',
              'max_age': '7d',
            },
          },
        },
        'warm': {
          'min_age': '${warmAge}d',
          'actions': {
            'forcemerge': {'max_num_segments': 1},
            'shrink': {'number_of_shards': 1},
          },
        },
        'delete': {
          'min_age': '${inp.retentionDays.round()}d',
          'actions': {'delete': <String, dynamic>{}},
        },
      },
    },
  };
  const encoder = JsonEncoder.withIndent('  ');
  return 'PUT _ilm/policy/app-logs\n${encoder.convert(policy)}';
}

/// 生成 logrotate 配置。
String buildLogrotate(LogCapacityInput inp, int rotateFiles) => <String>[
  '/var/log/app/*.log {',
  '  daily',
  '  maxsize ${inp.rotateSizeMb.round()}M',
  '  rotate $rotateFiles',
  '  compress',
  '  delaycompress',
  '  missingok',
  '  notifempty',
  '  copytruncate',
  '}',
].join('\n');

/// 生成 Loki 保留配置。
String buildLokiConfig(LogCapacityInput inp, double replicas) => <String>[
  'limits_config:',
  '  retention_period: ${(inp.retentionDays * 24).round()}h',
  'compactor:',
  '  retention_enabled: true',
  '  delete_request_store: s3   # 当前按 ${replicas.round()} 份副本估算，建议对象存储保存日志块',
].join('\n');

List<LogRisk> checkLogRisks(LogCapacityInput inp, LogCapacityResult r) {
  final risks = <LogRisk>[];
  if (r.dailySingleStoredGb < inp.shardTargetGb / 2) {
    risks.add(const LogRisk(
      RiskLevel.medium,
      '日均单副本存储量小于单分片目标的一半，按天建索引会产生偏小分片；建议使用 ILM rollover 按大小滚动，或改为每周索引',
    ));
  }
  if (r.shardsPerDay > 1) {
    risks.add(const LogRisk(
      RiskLevel.medium,
      '日均单副本存储量超过单分片目标，按天建索引会产生多个分片；建议用 ILM rollover 控制分片大小，避免分片数量过多',
    ));
  }
  if (inp.replicas < 2) {
    risks.add(const LogRisk(
      RiskLevel.medium,
      '副本数为 1：数据节点故障时可能丢失日志或导致索引不可用',
    ));
  }
  if (inp.watermarkPct > 90) {
    risks.add(const LogRisk(
      RiskLevel.medium,
      '水位上限高于 90% 容易因磁盘写满导致索引只读或节点异常，建议保留至少 15% 余量',
    ));
  }
  if (inp.compressionRatio < 2) {
    risks.add(const LogRisk(
      RiskLevel.low,
      '压缩比低于 2：建议确认日志类型是否可压缩（如 JSON / 纯文本通常可达 4:1 以上）',
    ));
  }
  if (inp.retentionDays > 90) {
    risks.add(const LogRisk(
      RiskLevel.low,
      '保留天数超过 90 天：建议将冷数据归档到对象存储或降副本 / 改用低频存储以降低成本',
    ));
  }
  if (r.clusterUsagePct > 80) {
    risks.add(const LogRisk(
      RiskLevel.high,
      '存储需求占用集群有效容量超过 80%，建议增加数据节点或缩短保留天数',
    ));
  } else if (r.clusterUsagePct > 60) {
    risks.add(const LogRisk(
      RiskLevel.medium,
      '存储需求占用集群有效容量超过 60%，请预留突增与合并缓冲',
    ));
  }
  if (r.rotateFiles > 100) {
    risks.add(const LogRisk(
      RiskLevel.low,
      'logrotate 保留文件数较多（超过 100 份），请确认磁盘空间与 inode 足够',
    ));
  }
  if (r.rotatePerDay > 24) {
    risks.add(const LogRisk(
      RiskLevel.low,
      '单机每天轮转次数超过 24 次，轮转过频可能影响性能，建议调大单文件轮转阈值',
    ));
  }
  return risks;
}

RiskLevel overallLogRisk(List<LogRisk> risks) {
  if (risks.any((x) => x.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((x) => x.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}

const Map<String, String> kLogRiskLabel = <String, String>{
  'high': '高',
  'medium': '中',
  'low': '低',
};
