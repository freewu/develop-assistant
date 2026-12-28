// 磁盘 IOPS / RAID 性能估算: 按磁盘类型、RAID 级别与读写比例估算随机 IOPS、顺序带宽、写惩罚与重建时间
import 'dart:math' as math;

enum RaidLevel { raid0, raid1, raid5, raid6, raid10, raid50, raid60 }

extension RaidLevelX on RaidLevel {
  String get label => switch (this) {
    RaidLevel.raid0 => 'RAID0',
    RaidLevel.raid1 => 'RAID1',
    RaidLevel.raid5 => 'RAID5',
    RaidLevel.raid6 => 'RAID6',
    RaidLevel.raid10 => 'RAID10',
    RaidLevel.raid50 => 'RAID50',
    RaidLevel.raid60 => 'RAID60',
  };
}

class DiskType {
  const DiskType({
    required this.key,
    required this.label,
    required this.randomIops,
    required this.seqMbps,
    required this.latencyMs,
    required this.scene,
  });

  final String key;
  final String label;
  final double randomIops;
  final double seqMbps;
  final double latencyMs;
  final String scene;
}

class RaidMeta {
  const RaidMeta({
    required this.writePenalty,
    required this.minDisks,
    this.groupMin,
    required this.parityPerGroup,
    required this.scene,
  });

  final double writePenalty;
  final int minDisks;
  final int? groupMin;
  final int parityPerGroup;
  final String scene;
}

class IopsInput {
  const IopsInput({
    required this.level,
    required this.disks,
    required this.capGb,
    required this.diskIops,
    required this.diskSeqMbps,
    required this.diskLatencyMs,
    required this.rebuildMbps,
    required this.readPct,
    required this.groupSize,
  });

  final RaidLevel level;
  final double disks;
  final double capGb;
  final double diskIops;
  final double diskSeqMbps;
  final double diskLatencyMs;
  final double rebuildMbps;
  final double readPct;
  final double groupSize;

  IopsInput copyWith({
    RaidLevel? level,
    double? disks,
    double? capGb,
    double? diskIops,
    double? diskSeqMbps,
    double? diskLatencyMs,
    double? rebuildMbps,
    double? readPct,
    double? groupSize,
  }) => IopsInput(
    level: level ?? this.level,
    disks: disks ?? this.disks,
    capGb: capGb ?? this.capGb,
    diskIops: diskIops ?? this.diskIops,
    diskSeqMbps: diskSeqMbps ?? this.diskSeqMbps,
    diskLatencyMs: diskLatencyMs ?? this.diskLatencyMs,
    rebuildMbps: rebuildMbps ?? this.rebuildMbps,
    readPct: readPct ?? this.readPct,
    groupSize: groupSize ?? this.groupSize,
  );
}

class ArrayLayout {
  const ArrayLayout({
    required this.groups,
    required this.dataDisks,
    required this.parityDisks,
    required this.spareDisks,
    required this.readParallel,
    required this.writeParallel,
    required this.writePenalty,
    required this.usableGb,
  });

  final int groups;
  final int dataDisks;
  final int parityDisks;
  final int spareDisks;
  final int readParallel;
  final int writeParallel;
  final double writePenalty;
  final double usableGb;
}

class IopsResult {
  const IopsResult({
    required this.layout,
    required this.maxReadIops,
    required this.maxWriteIops,
    required this.seqReadMbps,
    required this.seqWriteMbps,
    required this.mixedSeqMbps,
    required this.mixedIops,
    required this.random4kMbps,
    required this.readLatencyMs,
    required this.writeLatencyMs,
    required this.rebuildHours,
    required this.writePct,
  });

  final ArrayLayout layout;
  final double maxReadIops;
  final double maxWriteIops;
  final double seqReadMbps;
  final double seqWriteMbps;
  final double mixedSeqMbps;
  final double mixedIops;
  final double random4kMbps;
  final double readLatencyMs;
  final double writeLatencyMs;
  final double rebuildHours;
  final double writePct;
}

const List<DiskType> kDiskTypes = <DiskType>[
  DiskType(
    key: 'hdd7200',
    label: '7200 RPM HDD',
    randomIops: 90,
    seqMbps: 180,
    latencyMs: 8.3,
    scene: '大容量冷数据、备份归档、日志留存',
  ),
  DiskType(
    key: 'sas10k',
    label: '10K SAS HDD',
    randomIops: 140,
    seqMbps: 220,
    latencyMs: 5.5,
    scene: '传统数据库、轻量虚拟化',
  ),
  DiskType(
    key: 'sas15k',
    label: '15K SAS HDD',
    randomIops: 190,
    seqMbps: 250,
    latencyMs: 3.8,
    scene: '对延迟敏感的存量业务',
  ),
  DiskType(
    key: 'sataSsd',
    label: 'SATA SSD',
    randomIops: 20000,
    seqMbps: 550,
    latencyMs: 0.25,
    scene: '通用服务器系统盘、中小型数据库',
  ),
  DiskType(
    key: 'sasSsd',
    label: 'SAS SSD',
    randomIops: 60000,
    seqMbps: 1200,
    latencyMs: 0.15,
    scene: '企业级数据库、高频交易、虚拟化',
  ),
  DiskType(
    key: 'nvme',
    label: 'NVMe SSD (Gen4)',
    randomIops: 200000,
    seqMbps: 6500,
    latencyMs: 0.08,
    scene: '高性能数据库、缓存层、AI 训练',
  ),
];

const List<RaidLevel> kRaidLevels = RaidLevel.values;

const Map<RaidLevel, RaidMeta> kRaidMeta = <RaidLevel, RaidMeta>{
  RaidLevel.raid0: RaidMeta(
    writePenalty: 1,
    minDisks: 2,
    parityPerGroup: 0,
    scene: '读多写少的文件服务、备份存储',
  ),
  RaidLevel.raid1: RaidMeta(
    writePenalty: 2,
    minDisks: 2,
    parityPerGroup: 1,
    scene: '系统盘、小容量高可靠场景',
  ),
  RaidLevel.raid5: RaidMeta(
    writePenalty: 4,
    minDisks: 3,
    parityPerGroup: 1,
    scene: '读多写少的文件服务、备份存储',
  ),
  RaidLevel.raid6: RaidMeta(
    writePenalty: 6,
    minDisks: 4,
    parityPerGroup: 2,
    scene: '大容量归档、对可靠性要求高的存储',
  ),
  RaidLevel.raid10: RaidMeta(
    writePenalty: 2,
    minDisks: 4,
    parityPerGroup: 1,
    scene: '数据库、虚拟化等读写均衡场景',
  ),
  RaidLevel.raid50: RaidMeta(
    writePenalty: 4,
    minDisks: 6,
    groupMin: 3,
    parityPerGroup: 1,
    scene: '大容量且要求较高随机性能的场景',
  ),
  RaidLevel.raid60: RaidMeta(
    writePenalty: 6,
    minDisks: 8,
    groupMin: 4,
    parityPerGroup: 2,
    scene: '超大容量、高可靠与较好性能兼顾',
  ),
};

class IopsPreset {
  const IopsPreset(this.key, this.label, this.patch);

  final String key;
  final String label;
  final Map<String, Object> patch;
}

const List<IopsPreset> kIopsPresets = <IopsPreset>[
  IopsPreset('hdd4-r5', '4 盘 4TB HDD RAID5', <String, Object>{
    'level': RaidLevel.raid5,
    'disks': 4.0,
    'capGb': 4000.0,
    'diskIops': 90.0,
    'diskSeqMbps': 180.0,
    'diskLatencyMs': 8.3,
    'rebuildMbps': 80.0,
    'readPct': 70.0,
    'groupSize': 4.0,
  }),
  IopsPreset('hdd8-r6', '8 盘 8TB HDD RAID6', <String, Object>{
    'level': RaidLevel.raid6,
    'disks': 8.0,
    'capGb': 8000.0,
    'diskIops': 90.0,
    'diskSeqMbps': 180.0,
    'diskLatencyMs': 8.3,
    'rebuildMbps': 80.0,
    'readPct': 70.0,
    'groupSize': 4.0,
  }),
  IopsPreset('hdd10-r50', '10 盘 4TB HDD RAID50', <String, Object>{
    'level': RaidLevel.raid50,
    'disks': 10.0,
    'capGb': 4000.0,
    'diskIops': 90.0,
    'diskSeqMbps': 180.0,
    'diskLatencyMs': 8.3,
    'rebuildMbps': 80.0,
    'readPct': 70.0,
    'groupSize': 5.0,
  }),
  IopsPreset('sas12-r10', '12 盘 1.2TB SAS RAID10', <String, Object>{
    'level': RaidLevel.raid10,
    'disks': 12.0,
    'capGb': 1200.0,
    'diskIops': 140.0,
    'diskSeqMbps': 220.0,
    'diskLatencyMs': 5.5,
    'rebuildMbps': 150.0,
    'readPct': 70.0,
    'groupSize': 4.0,
  }),
  IopsPreset('ssd6-r5', '6 盘 1.92TB SATA SSD RAID5', <String, Object>{
    'level': RaidLevel.raid5,
    'disks': 6.0,
    'capGb': 1920.0,
    'diskIops': 20000.0,
    'diskSeqMbps': 550.0,
    'diskLatencyMs': 0.25,
    'rebuildMbps': 500.0,
    'readPct': 70.0,
    'groupSize': 4.0,
  }),
  IopsPreset('nvme8-r10', '8 盘 3.84TB NVMe RAID10', <String, Object>{
    'level': RaidLevel.raid10,
    'disks': 8.0,
    'capGb': 3840.0,
    'diskIops': 200000.0,
    'diskSeqMbps': 6500.0,
    'diskLatencyMs': 0.08,
    'rebuildMbps': 2000.0,
    'readPct': 70.0,
    'groupSize': 4.0,
  }),
];

const IopsInput kDefaultIopsInput = IopsInput(
  level: RaidLevel.raid5,
  disks: 4,
  capGb: 4000,
  diskIops: 90,
  diskSeqMbps: 180,
  diskLatencyMs: 8.3,
  rebuildMbps: 80,
  readPct: 70,
  groupSize: 4,
);

IopsInput applyIopsPreset(IopsPreset p) {
  var out = kDefaultIopsInput;
  final patch = p.patch;
  out = out.copyWith(
    level: patch['level'] as RaidLevel?,
    disks: patch['disks'] as double?,
    capGb: patch['capGb'] as double?,
    diskIops: patch['diskIops'] as double?,
    diskSeqMbps: patch['diskSeqMbps'] as double?,
    diskLatencyMs: patch['diskLatencyMs'] as double?,
    rebuildMbps: patch['rebuildMbps'] as double?,
    readPct: patch['readPct'] as double?,
    groupSize: patch['groupSize'] as double?,
  );
  return out;
}

/// 校验输入, 返回错误文案列表
List<String> validateIops(IopsInput inp) {
  final errors = <String>[];
  final meta = kRaidMeta[inp.level];
  if (meta == null) errors.add('RAID 级别不正确');
  if (!(inp.disks > 0)) {
    errors.add('阵列磁盘数必须大于 0');
  } else {
    if (meta != null && inp.disks < meta.minDisks) {
      errors.add('${inp.level.label} 至少需要 ${meta.minDisks} 块磁盘');
    }
    if (inp.level == RaidLevel.raid10 && inp.disks.round() % 2 != 0) {
      errors.add('RAID10 要求偶数块磁盘');
    }
    if (meta?.groupMin != null) {
      if (inp.groupSize < meta!.groupMin!) {
        errors.add('${inp.level.label} 每组至少需要 ${meta.groupMin} 块磁盘');
      }
      if (inp.groupSize > inp.disks) {
        errors.add('每组磁盘数不能大于阵列磁盘数');
      }
    }
  }
  if (!(inp.capGb > 0)) errors.add('单盘容量必须大于 0');
  if (!(inp.diskIops > 0)) errors.add('单盘随机 IOPS 必须大于 0');
  if (!(inp.diskSeqMbps > 0)) errors.add('单盘顺序带宽必须大于 0');
  if (!(inp.diskLatencyMs > 0)) errors.add('单盘平均延迟必须大于 0');
  if (!(inp.rebuildMbps > 0)) errors.add('重建速度必须大于 0');
  if (inp.readPct < 0 || inp.readPct > 100) errors.add('读写比例需在 0-100% 之间');
  if (inp.readPct > 100) errors.add('读比例不能大于 100%');
  return errors;
}

/// 计算阵列结构 (数据盘 / 校验盘 / 热备与并行度)
ArrayLayout calcLayout(RaidLevel level, double disks, double capGb, double groupSize) {
  final n = math.max(0, disks.floor());
  final g = math.max(1, groupSize.floor());
  final meta = kRaidMeta[level];
  var groups = 1;
  var dataDisks = 0;
  var parityDisks = 0;
  var spareDisks = 0;
  var readParallel = 0;
  var writeParallel = 0;

  switch (level) {
    case RaidLevel.raid0:
      dataDisks = n;
      parityDisks = 0;
      readParallel = n;
      writeParallel = n;
    case RaidLevel.raid1:
      groups = n ~/ 2;
      dataDisks = groups;
      parityDisks = groups;
      spareDisks = n - groups * 2;
      readParallel = n;
      writeParallel = groups;
    case RaidLevel.raid5:
      dataDisks = math.max(0, n - 1);
      parityDisks = 1;
      readParallel = dataDisks;
      writeParallel = dataDisks;
    case RaidLevel.raid6:
      dataDisks = math.max(0, n - 2);
      parityDisks = 2;
      readParallel = dataDisks;
      writeParallel = dataDisks;
    case RaidLevel.raid10:
      groups = n ~/ 2;
      dataDisks = groups;
      parityDisks = groups;
      spareDisks = n - groups * 2;
      readParallel = n;
      writeParallel = groups;
    case RaidLevel.raid50:
      groups = n ~/ g;
      dataDisks = groups * math.max(0, g - 1);
      parityDisks = groups;
      spareDisks = n - groups * g;
      readParallel = dataDisks;
      writeParallel = dataDisks;
    case RaidLevel.raid60:
      groups = n ~/ g;
      dataDisks = groups * math.max(0, g - 2);
      parityDisks = groups * 2;
      spareDisks = n - groups * g;
      readParallel = dataDisks;
      writeParallel = dataDisks;
  }
  return ArrayLayout(
    groups:
        level == RaidLevel.raid0 ||
            level == RaidLevel.raid5 ||
            level == RaidLevel.raid6
        ? 1
        : groups,
    dataDisks: dataDisks,
    parityDisks: parityDisks,
    spareDisks: spareDisks,
    readParallel: readParallel,
    writeParallel: writeParallel,
    writePenalty: meta?.writePenalty ?? 1,
    usableGb: dataDisks * math.max(0, capGb),
  );
}

double _harmonic(double pctA, double a, double pctB, double b) {
  final wA = pctA / 100;
  final wB = pctB / 100;
  if (wA > 0 && a <= 0) return 0;
  if (wB > 0 && b <= 0) return 0;
  if (wA > 0 && wB <= 0) return a;
  if (wB > 0 && wA <= 0) return b;
  return 1 / (wA / a + wB / b);
}

/// 计算性能指标
IopsResult calcIops(IopsInput inp) {
  final layout = calcLayout(inp.level, inp.disks, inp.capGb, inp.groupSize);
  final maxReadIops = inp.diskIops * layout.readParallel;
  final maxWriteIops = inp.diskIops * layout.writeParallel / layout.writePenalty;
  final seqReadMbps = inp.diskSeqMbps * layout.readParallel;
  final seqWriteMbps = inp.diskSeqMbps * layout.writeParallel;
  final readPct = math.min(100.0, math.max(0.0, inp.readPct));
  final writePct = 100 - readPct;
  final mixedIops = _harmonic(readPct, maxReadIops, writePct, maxWriteIops);
  final mixedSeqMbps = _harmonic(readPct, seqReadMbps, writePct, seqWriteMbps);
  final random4kMbps = mixedIops * 4 / 1024;

  final penalty = layout.writePenalty;
  final writeLatencyFactor = penalty == 1
      ? 1.0
      : math.max(1.0, math.log(penalty) / math.ln2);
  final writeLatencyMs = inp.diskLatencyMs * writeLatencyFactor;
  final effectiveRebuild = math.min(inp.rebuildMbps, inp.diskSeqMbps);
  final rebuildHours = effectiveRebuild > 0
      ? (inp.capGb * 1000) / effectiveRebuild / 3600
      : 0.0;

  return IopsResult(
    layout: layout,
    maxReadIops: maxReadIops,
    maxWriteIops: maxWriteIops,
    seqReadMbps: seqReadMbps,
    seqWriteMbps: seqWriteMbps,
    mixedSeqMbps: mixedSeqMbps,
    mixedIops: mixedIops,
    random4kMbps: random4kMbps,
    readLatencyMs: inp.diskLatencyMs,
    writeLatencyMs: writeLatencyMs,
    rebuildHours: rebuildHours,
    writePct: writePct,
  );
}

String formatNumber(double v, [int digits = 0]) {
  if (!v.isFinite) return '—';
  final fixed = v.toStringAsFixed(digits);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final neg = intPart.startsWith('-');
  final digitsOnly = neg ? intPart.substring(1) : intPart;
  final buf = StringBuffer();
  for (var i = 0; i < digitsOnly.length; i++) {
    if (i > 0 && (digitsOnly.length - i) % 3 == 0) buf.write(',');
    buf.write(digitsOnly[i]);
  }
  final grouped = '${neg ? '-' : ''}$buf';
  return parts.length > 1 ? '$grouped.${parts[1]}' : grouped;
}

String formatIops(double v) {
  if (!v.isFinite) return '—';
  if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
  return _trimZero(v.toStringAsFixed(1));
}

String formatLatency(double ms) {
  if (!ms.isFinite) return '—';
  if (ms < 1) return '${(ms * 1000).round()} μs';
  return '${ms.toStringAsFixed(1)} ms';
}

String formatHours(double h) {
  if (!h.isFinite) return '—';
  if (h >= 1) return '${h.toStringAsFixed(1)} h';
  return '${(h * 60).round()} min';
}

String formatCapGb(double gb) {
  if (!gb.isFinite) return '—';
  return gb >= 1000
      ? '${(gb / 1000).toStringAsFixed(2)} TB'
      : '${gb.toStringAsFixed(0)} GB';
}

String _trimZero(String s) =>
    s.contains('.') ? s.replaceFirst(RegExp(r'\.0$'), '') : s;
