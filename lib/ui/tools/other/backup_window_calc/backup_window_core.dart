import 'dart:math' as math;

/// 备份窗口与 RPO/RTO 计算：按数据量、备份策略、压缩去重与带宽
/// 估算备份耗时、RPO/RTO 与保留容量。
enum BackupMode { full, incremental, differential }

class BackupInput {
  const BackupInput({
    required this.dataTb,
    required this.compressRatio,
    required this.dedupPct,
    required this.mode,
    required this.freqPerDay,
    required this.fullCycleDays,
    required this.dailyChangePct,
    required this.retentionDays,
    required this.windowHours,
    required this.backupBandwidthMbps,
    required this.fixedOverheadMin,
    required this.restoreSpeedMbps,
    required this.restoreOverheadMin,
    required this.targetRpoHours,
    required this.targetRtoHours,
  });

  final double dataTb;
  final double compressRatio;
  final double dedupPct;
  final BackupMode mode;
  final double freqPerDay;
  final double fullCycleDays;
  final double dailyChangePct;
  final double retentionDays;
  final double windowHours;
  final double backupBandwidthMbps;
  final double fixedOverheadMin;
  final double restoreSpeedMbps;
  final double restoreOverheadMin;
  final double targetRpoHours;
  final double targetRtoHours;

  BackupInput copyWith({
    double? dataTb,
    double? compressRatio,
    double? dedupPct,
    BackupMode? mode,
    double? freqPerDay,
    double? fullCycleDays,
    double? dailyChangePct,
    double? retentionDays,
    double? windowHours,
    double? backupBandwidthMbps,
    double? fixedOverheadMin,
    double? restoreSpeedMbps,
    double? restoreOverheadMin,
    double? targetRpoHours,
    double? targetRtoHours,
  }) => BackupInput(
    dataTb: dataTb ?? this.dataTb,
    compressRatio: compressRatio ?? this.compressRatio,
    dedupPct: dedupPct ?? this.dedupPct,
    mode: mode ?? this.mode,
    freqPerDay: freqPerDay ?? this.freqPerDay,
    fullCycleDays: fullCycleDays ?? this.fullCycleDays,
    dailyChangePct: dailyChangePct ?? this.dailyChangePct,
    retentionDays: retentionDays ?? this.retentionDays,
    windowHours: windowHours ?? this.windowHours,
    backupBandwidthMbps: backupBandwidthMbps ?? this.backupBandwidthMbps,
    fixedOverheadMin: fixedOverheadMin ?? this.fixedOverheadMin,
    restoreSpeedMbps: restoreSpeedMbps ?? this.restoreSpeedMbps,
    restoreOverheadMin: restoreOverheadMin ?? this.restoreOverheadMin,
    targetRpoHours: targetRpoHours ?? this.targetRpoHours,
    targetRtoHours: targetRtoHours ?? this.targetRtoHours,
  );
}

const BackupInput kDefaultBackupInput = BackupInput(
  dataTb: 1,
  compressRatio: 2,
  dedupPct: 20,
  mode: BackupMode.incremental,
  freqPerDay: 1,
  fullCycleDays: 7,
  dailyChangePct: 5,
  retentionDays: 30,
  windowHours: 8,
  backupBandwidthMbps: 200,
  fixedOverheadMin: 15,
  restoreSpeedMbps: 300,
  restoreOverheadMin: 30,
  targetRpoHours: 24,
  targetRtoHours: 4,
);

class BackupPreset {
  const BackupPreset(this.key, this.patch);
  final String key;
  final Map<String, Object> patch;
}

const List<BackupPreset> kBackupPresets = <BackupPreset>[
  BackupPreset('core-db', <String, Object>{
    'dataTb': 1.0,
    'compressRatio': 2.0,
    'dedupPct': 20.0,
    'mode': BackupMode.incremental,
    'freqPerDay': 1.0,
    'fullCycleDays': 7.0,
    'dailyChangePct': 5.0,
    'retentionDays': 30.0,
    'windowHours': 8.0,
    'backupBandwidthMbps': 200.0,
    'fixedOverheadMin': 15.0,
    'restoreSpeedMbps': 300.0,
    'restoreOverheadMin': 30.0,
    'targetRpoHours': 24.0,
    'targetRtoHours': 4.0,
  }),
  BackupPreset('vm', <String, Object>{
    'dataTb': 10.0,
    'compressRatio': 2.5,
    'dedupPct': 35.0,
    'mode': BackupMode.incremental,
    'freqPerDay': 1.0,
    'fullCycleDays': 7.0,
    'dailyChangePct': 8.0,
    'retentionDays': 14.0,
    'windowHours': 6.0,
    'backupBandwidthMbps': 500.0,
    'fixedOverheadMin': 20.0,
    'restoreSpeedMbps': 400.0,
    'restoreOverheadMin': 45.0,
    'targetRpoHours': 24.0,
    'targetRtoHours': 8.0,
  }),
  BackupPreset('files', <String, Object>{
    'dataTb': 20.0,
    'compressRatio': 1.6,
    'dedupPct': 10.0,
    'mode': BackupMode.differential,
    'freqPerDay': 1.0,
    'fullCycleDays': 7.0,
    'dailyChangePct': 4.0,
    'retentionDays': 30.0,
    'windowHours': 8.0,
    'backupBandwidthMbps': 400.0,
    'fixedOverheadMin': 20.0,
    'restoreSpeedMbps': 250.0,
    'restoreOverheadMin': 60.0,
    'targetRpoHours': 24.0,
    'targetRtoHours': 12.0,
  }),
  BackupPreset('hot', <String, Object>{
    'dataTb': 0.5,
    'compressRatio': 2.0,
    'dedupPct': 15.0,
    'mode': BackupMode.incremental,
    'freqPerDay': 6.0,
    'fullCycleDays': 1.0,
    'dailyChangePct': 12.0,
    'retentionDays': 7.0,
    'windowHours': 2.0,
    'backupBandwidthMbps': 100.0,
    'fixedOverheadMin': 5.0,
    'restoreSpeedMbps': 200.0,
    'restoreOverheadMin': 15.0,
    'targetRpoHours': 4.0,
    'targetRtoHours': 1.0,
  }),
];

BackupInput applyBackupPreset(BackupPreset p) {
  final m = p.patch;
  return kDefaultBackupInput.copyWith(
    dataTb: m['dataTb'] as double?,
    compressRatio: m['compressRatio'] as double?,
    dedupPct: m['dedupPct'] as double?,
    mode: m['mode'] as BackupMode?,
    freqPerDay: m['freqPerDay'] as double?,
    fullCycleDays: m['fullCycleDays'] as double?,
    dailyChangePct: m['dailyChangePct'] as double?,
    retentionDays: m['retentionDays'] as double?,
    windowHours: m['windowHours'] as double?,
    backupBandwidthMbps: m['backupBandwidthMbps'] as double?,
    fixedOverheadMin: m['fixedOverheadMin'] as double?,
    restoreSpeedMbps: m['restoreSpeedMbps'] as double?,
    restoreOverheadMin: m['restoreOverheadMin'] as double?,
    targetRpoHours: m['targetRpoHours'] as double?,
    targetRtoHours: m['targetRtoHours'] as double?,
  );
}

class BackupModeInfo {
  const BackupModeInfo({
    required this.label,
    required this.chain,
    required this.feature,
    required this.scene,
  });
  final String label;
  final String chain;
  final String feature;
  final String scene;
}

const Map<BackupMode, BackupModeInfo> kBackupModeInfo =
    <BackupMode, BackupModeInfo>{
      BackupMode.full: BackupModeInfo(
        label: '每次全量',
        chain: '只需 1 份最新全量',
        feature: '备份最慢，恢复最快',
        scene: '数据量小、恢复时间敏感、备份窗口充足',
      ),
      BackupMode.incremental: BackupModeInfo(
        label: '全量 + 增量',
        chain: '1 份全量 + 多份增量',
        feature: '备份最快，恢复链最长',
        scene: '数据量大、备份窗口紧张',
      ),
      BackupMode.differential: BackupModeInfo(
        label: '全量 + 差异',
        chain: '1 份全量 + 1 份最新差异',
        feature: '备份与恢复速度折中',
        scene: '平衡备份窗口与恢复时间',
      ),
    };

class BackupResult {
  const BackupResult({
    required this.effectiveRatioPct,
    required this.fullDataGb,
    required this.fullDurationMin,
    required this.incDataGb,
    required this.incDurationMin,
    required this.backupIntervalHours,
    required this.actualRpoHours,
    required this.maxDataLossGb,
    required this.rpoOk,
    required this.restoreChainGb,
    required this.restoreChainFull,
    required this.restoreChainInc,
    required this.estimatedRtoMin,
    required this.rtoOk,
    required this.windowUsagePct,
    required this.windowOk,
    required this.minBandwidthMbps,
    required this.retentionFullCount,
    required this.retentionIncCount,
    required this.retentionTotalGb,
    required this.retentionWithBufferGb,
    required this.maxSingleBackupGb,
    required this.fullBackupCountPerCycle,
  });

  final double effectiveRatioPct;
  final double fullDataGb;
  final double fullDurationMin;
  final double incDataGb;
  final double incDurationMin;
  final double backupIntervalHours;
  final double actualRpoHours;
  final double maxDataLossGb;
  final bool rpoOk;
  final double restoreChainGb;
  final int restoreChainFull;
  final int restoreChainInc;
  final double estimatedRtoMin;
  final bool rtoOk;
  final double windowUsagePct;
  final bool windowOk;
  final double minBandwidthMbps;
  final int retentionFullCount;
  final int retentionIncCount;
  final double retentionTotalGb;
  final double retentionWithBufferGb;
  final double maxSingleBackupGb;
  final int fullBackupCountPerCycle;
}

List<String> validateBackup(BackupInput inp) {
  final errors = <String>[];
  if (!(inp.dataTb > 0)) errors.add('数据集大小必须大于 0');
  if (!(inp.compressRatio >= 1)) errors.add('压缩比不能小于 1');
  if (inp.dedupPct < 0 || inp.dedupPct > 99) errors.add('去重率需在 0-99% 之间');
  if (!(inp.freqPerDay > 0)) errors.add('备份频率必须大于 0');
  if (!(inp.fullCycleDays > 0)) errors.add('全量周期必须大于 0');
  if (inp.dailyChangePct < 0 || inp.dailyChangePct > 100) {
    errors.add('日均变化率需在 0-100% 之间');
  }
  if (!(inp.retentionDays > 0)) errors.add('保留天数必须大于 0');
  if (!(inp.windowHours > 0)) errors.add('可用备份窗口必须大于 0');
  if (!(inp.backupBandwidthMbps > 0)) errors.add('备份带宽必须大于 0');
  if (inp.fixedOverheadMin < 0) errors.add('单次固定开销不能为负');
  if (!(inp.restoreSpeedMbps > 0)) errors.add('恢复速度必须大于 0');
  if (inp.restoreOverheadMin < 0) errors.add('恢复验证与切换开销不能为负');
  if (!(inp.targetRpoHours > 0)) errors.add('目标 RPO 必须大于 0');
  if (!(inp.targetRtoHours > 0)) errors.add('目标 RTO 必须大于 0');
  return errors;
}

double _minutesFromGb(double gb, double mbps) => (gb * 1000) / mbps / 60;

BackupResult calcBackup(BackupInput inp) {
  final dataGb = math.max(0.0, inp.dataTb) * 1000;
  final compress = math.max(1.0, inp.compressRatio);
  final dedupFactor = 1 - math.min(99.0, math.max(0.0, inp.dedupPct)) / 100;
  final effFactor = dedupFactor / compress;

  final fullDataGb = dataGb * effFactor;
  final fullDurationMin =
      _minutesFromGb(fullDataGb, math.max(1.0, inp.backupBandwidthMbps)) +
      math.max(0.0, inp.fixedOverheadMin);

  final freq = math.max(1.0, inp.freqPerDay);
  final fullCycle = math.max(1.0, inp.fullCycleDays);
  final intervalHours = 24 / freq;
  final backupsPerCycle = math.max(1, (freq * fullCycle).round());

  late double incDataGb;
  late int restoreChainFull;
  late int restoreChainInc;
  if (inp.mode == BackupMode.full) {
    incDataGb = fullDataGb;
    restoreChainFull = 1;
    restoreChainInc = 0;
  } else if (inp.mode == BackupMode.incremental) {
    final changesPerBackup = (inp.dailyChangePct / 100) / freq;
    incDataGb =
        math.min(dataGb, dataGb * changesPerBackup) * effFactor;
    restoreChainFull = 1;
    restoreChainInc = math.max(0, backupsPerCycle - 1);
  } else {
    final changesPerCycle = (inp.dailyChangePct / 100) * fullCycle;
    incDataGb = math.min(dataGb, dataGb * changesPerCycle) * effFactor;
    restoreChainFull = 1;
    restoreChainInc = 1;
  }

  final incDurationMin =
      _minutesFromGb(incDataGb, math.max(1.0, inp.backupBandwidthMbps)) +
      math.max(0.0, inp.fixedOverheadMin);
  final longestBackupMin = math.max(fullDurationMin, incDurationMin);

  final actualRpoHours = math.max(intervalHours, longestBackupMin / 60);
  final maxDataLossGb = math.min(
    dataGb,
    dataGb * (inp.dailyChangePct / 100) * (actualRpoHours / 24),
  );
  final rpoOk = actualRpoHours <= inp.targetRpoHours + 1e-9;

  final restoreChainGb =
      fullDataGb * restoreChainFull + incDataGb * restoreChainInc;
  final estimatedRtoMin =
      _minutesFromGb(restoreChainGb, math.max(1.0, inp.restoreSpeedMbps)) +
      math.max(0.0, inp.restoreOverheadMin);
  final rtoOk = estimatedRtoMin <= inp.targetRtoHours * 60 + 1e-9;

  final windowMinutes = math.max(1.0, inp.windowHours * 60);
  final windowUsagePct = (fullDurationMin / windowMinutes) * 100;
  final windowOk = fullDurationMin <= windowMinutes + 1e-9;
  final windowSec = math.max(
    1.0,
    windowMinutes * 60 - math.max(0.0, inp.fixedOverheadMin) * 60,
  );
  final minBandwidthMbps = (fullDataGb * 1000) / windowSec;

  late int retentionFullCount;
  late int retentionIncCount;
  if (inp.mode == BackupMode.full) {
    retentionFullCount = math.max(
      1,
      (inp.retentionDays * freq).ceil(),
    );
    retentionIncCount = 0;
  } else {
    retentionFullCount = math.max(
      1,
      (inp.retentionDays / fullCycle).ceil(),
    );
    final totalBackups = math.max(
      1,
      (inp.retentionDays * freq).ceil(),
    );
    retentionIncCount = math.max(0, totalBackups - retentionFullCount);
  }
  final retentionTotalGb =
      retentionFullCount * fullDataGb + retentionIncCount * incDataGb;

  return BackupResult(
    effectiveRatioPct: effFactor * 100,
    fullDataGb: fullDataGb,
    fullDurationMin: fullDurationMin,
    incDataGb: incDataGb,
    incDurationMin: incDurationMin,
    backupIntervalHours: intervalHours,
    actualRpoHours: actualRpoHours,
    maxDataLossGb: maxDataLossGb,
    rpoOk: rpoOk,
    restoreChainGb: restoreChainGb,
    restoreChainFull: restoreChainFull,
    restoreChainInc: restoreChainInc,
    estimatedRtoMin: estimatedRtoMin,
    rtoOk: rtoOk,
    windowUsagePct: windowUsagePct,
    windowOk: windowOk,
    minBandwidthMbps: minBandwidthMbps,
    retentionFullCount: retentionFullCount,
    retentionIncCount: retentionIncCount,
    retentionTotalGb: retentionTotalGb,
    retentionWithBufferGb: retentionTotalGb * 1.2,
    maxSingleBackupGb: math.max(fullDataGb, incDataGb),
    fullBackupCountPerCycle: inp.mode == BackupMode.full ? 1 : 0,
  );
}

String formatBackupGb(double gb) {
  if (!gb.isFinite) return '—';
  if (gb >= 1000) return '${(gb / 1000).toStringAsFixed(2)} TB';
  return '${gb.toStringAsFixed(1)} GB';
}

String describeBackupChain(BackupInput inp, BackupResult r) {
  final chainParts = <String>[];
  if (r.restoreChainFull > 0) chainParts.add('${r.restoreChainFull} 份全量');
  if (r.restoreChainInc > 0) {
    chainParts.add(
      '${r.restoreChainInc} 份${inp.mode == BackupMode.differential ? '差异' : '增量'}',
    );
  }
  return '恢复链：${chainParts.join(' + ')}（最坏情况），共 ${formatBackupGb(r.restoreChainGb)}';
}
