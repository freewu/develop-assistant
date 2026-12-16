// RAID 容量计算纯逻辑层（容量按十进制 GB：1 TB = 1000 GB 计算）。

enum RaidLevel { raid0, raid1, raid5, raid6, raid10, raid50, raid60, jbod }

const kRaidLevels = <RaidLevel>[
  RaidLevel.raid0,
  RaidLevel.raid1,
  RaidLevel.raid5,
  RaidLevel.raid6,
  RaidLevel.raid10,
  RaidLevel.raid50,
  RaidLevel.raid60,
  RaidLevel.jbod,
];

String raidLevelName(RaidLevel level) => switch (level) {
  RaidLevel.raid0 => 'RAID0',
  RaidLevel.raid1 => 'RAID1',
  RaidLevel.raid5 => 'RAID5',
  RaidLevel.raid6 => 'RAID6',
  RaidLevel.raid10 => 'RAID10',
  RaidLevel.raid50 => 'RAID50',
  RaidLevel.raid60 => 'RAID60',
  RaidLevel.jbod => 'JBOD',
};

class RaidLevelInfo {
  const RaidLevelInfo({
    required this.minDisks,
    this.evenOnly = false,
    this.groupMin,
    required this.formula,
  });

  final int minDisks;
  final bool evenOnly;
  final int? groupMin;
  final String formula;
}

const kRaidLevelInfo = <RaidLevel, RaidLevelInfo>{
  RaidLevel.raid0: RaidLevelInfo(minDisks: 2, formula: 'n × capacity'),
  RaidLevel.raid1: RaidLevelInfo(minDisks: 2, formula: '⌊n ÷ 2⌋ × capacity'),
  RaidLevel.raid5: RaidLevelInfo(minDisks: 3, formula: '(n − 1) × capacity'),
  RaidLevel.raid6: RaidLevelInfo(minDisks: 4, formula: '(n − 2) × capacity'),
  RaidLevel.raid10: RaidLevelInfo(
    minDisks: 4,
    evenOnly: true,
    formula: '(n ÷ 2) × capacity',
  ),
  RaidLevel.raid50: RaidLevelInfo(
    minDisks: 6,
    groupMin: 3,
    formula: 'groups × (disks per group − 1) × capacity',
  ),
  RaidLevel.raid60: RaidLevelInfo(
    minDisks: 8,
    groupMin: 4,
    formula: 'groups × (disks per group − 2) × capacity',
  ),
  RaidLevel.jbod: RaidLevelInfo(minDisks: 1, formula: 'n × capacity'),
};

const kGbPerTb = 1000;
const kGbToTib = 1e9 / (1024 * 1024 * 1024 * 1024);

class RaidInput {
  const RaidInput({
    this.level = RaidLevel.raid5,
    this.disks = 4,
    this.capGb = 4000,
    this.spare = 0,
    this.groupSize = 4,
  });

  final RaidLevel level;
  final double disks;
  final double capGb;
  final double spare;
  final double groupSize;

  RaidInput copyWith({
    RaidLevel? level,
    double? disks,
    double? capGb,
    double? spare,
    double? groupSize,
  }) => RaidInput(
    level: level ?? this.level,
    disks: disks ?? this.disks,
    capGb: capGb ?? this.capGb,
    spare: spare ?? this.spare,
    groupSize: groupSize ?? this.groupSize,
  );
}

class RaidResult {
  const RaidResult({
    required this.level,
    required this.arrayDisks,
    required this.spare,
    required this.groupSize,
    required this.groups,
    required this.usedDisks,
    required this.leftoverDisks,
    required this.dataDisks,
    required this.parityDisks,
    required this.rawGb,
    required this.usableGb,
    required this.overheadGb,
    required this.usableTiB,
    required this.utilizationPct,
    required this.tolerance,
  });

  final RaidLevel level;
  final int arrayDisks;
  final int spare;
  final int groupSize;
  final int groups;
  final int usedDisks;
  final int leftoverDisks;
  final int dataDisks;
  final int parityDisks;
  final double rawGb;
  final double usableGb;
  final double overheadGb;
  final double usableTiB;
  final double utilizationPct;
  final int tolerance;
}

class RaidError {
  const RaidError(this.code, [this.arg]);
  final String code;
  final int? arg;
}

class RaidOutcome {
  const RaidOutcome.ok(RaidResult this.result) : error = null;
  const RaidOutcome.err(RaidError this.error) : result = null;

  final RaidResult? result;
  final RaidError? error;

  bool get ok => result != null;
}

int autoGroupSize(RaidLevel level, double disks) {
  final info = kRaidLevelInfo[level]!;
  final gmin = info.groupMin;
  if (gmin == null) return 0;
  final half = disks / 2;
  final v = half < gmin ? gmin : half.floor();
  return v;
}

RaidOutcome calcRaid(RaidInput input) {
  final info = kRaidLevelInfo[input.level];
  if (info == null) return const RaidOutcome.err(RaidError('level'));
  final disks = input.disks;
  final capGb = input.capGb;
  final spare = input.spare;
  final groupSize = input.groupSize;
  if (!disks.isFinite || disks <= 0) {
    return const RaidOutcome.err(RaidError('disks'));
  }
  if (!capGb.isFinite || capGb <= 0) {
    return const RaidOutcome.err(RaidError('cap'));
  }
  if (!spare.isFinite || spare < 0) {
    return const RaidOutcome.err(RaidError('spare-negative'));
  }
  if (spare >= disks) return const RaidOutcome.err(RaidError('spare-too-big'));

  final arrayDisks = disks.floor() - spare.floor();
  if (arrayDisks < info.minDisks) {
    return RaidOutcome.err(RaidError('min-disks', info.minDisks));
  }
  if (info.evenOnly && arrayDisks % 2 != 0) {
    return const RaidOutcome.err(RaidError('even-disks'));
  }

  var usedDisks = arrayDisks;
  var groups = 0;
  var groupSizeUsed = 0;
  final groupMin = info.groupMin;
  if (groupMin != null) {
    groupSizeUsed = groupSize.floor();
    if (!groupSize.isFinite || groupSizeUsed < groupMin) {
      return RaidOutcome.err(RaidError('group-min', groupMin));
    }
    if (groupSizeUsed > arrayDisks) {
      return const RaidOutcome.err(RaidError('group-too-big'));
    }
    groups = arrayDisks ~/ groupSizeUsed;
    if (groups < 2) return const RaidOutcome.err(RaidError('groups-min'));
    usedDisks = groups * groupSizeUsed;
  }
  final leftoverDisks = arrayDisks - usedDisks;

  var dataDisks = 0;
  var parityDisks = 0;
  switch (input.level) {
    case RaidLevel.raid0:
    case RaidLevel.jbod:
      dataDisks = usedDisks;
    case RaidLevel.raid1:
      dataDisks = usedDisks ~/ 2;
      parityDisks = usedDisks - dataDisks;
    case RaidLevel.raid5:
      dataDisks = usedDisks - 1;
      parityDisks = 1;
    case RaidLevel.raid6:
      dataDisks = usedDisks - 2;
      parityDisks = 2;
    case RaidLevel.raid10:
      dataDisks = usedDisks ~/ 2;
      parityDisks = usedDisks ~/ 2;
    case RaidLevel.raid50:
      dataDisks = groups * (groupSizeUsed - 1);
      parityDisks = groups;
    case RaidLevel.raid60:
      dataDisks = groups * (groupSizeUsed - 2);
      parityDisks = groups * 2;
  }
  if (dataDisks <= 0) return const RaidOutcome.err(RaidError('no-data'));

  final rawGb = disks.floor() * capGb;
  final usableGb = dataDisks * capGb;
  final overheadGb = rawGb - usableGb;
  var tolerance = 0;
  switch (input.level) {
    case RaidLevel.raid0:
    case RaidLevel.jbod:
      tolerance = 0;
    case RaidLevel.raid1:
    case RaidLevel.raid10:
      tolerance = dataDisks;
    case RaidLevel.raid5:
      tolerance = 1;
    case RaidLevel.raid6:
      tolerance = 2;
    case RaidLevel.raid50:
      tolerance = groups;
    case RaidLevel.raid60:
      tolerance = groups * 2;
  }
  return RaidOutcome.ok(
    RaidResult(
      level: input.level,
      arrayDisks: arrayDisks,
      spare: spare.floor(),
      groupSize: groupSizeUsed,
      groups: groups,
      usedDisks: usedDisks,
      leftoverDisks: leftoverDisks,
      dataDisks: dataDisks,
      parityDisks: parityDisks,
      rawGb: rawGb,
      usableGb: usableGb,
      overheadGb: overheadGb,
      usableTiB: usableGb * kGbToTib,
      utilizationPct: rawGb > 0 ? usableGb / rawGb * 100 : 0,
      tolerance: tolerance,
    ),
  );
}

String formatRaidInt(num n) {
  if (!n.isFinite) return '0';
  final neg = n < 0;
  final s = n.abs().round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return neg ? '-$buf' : buf.toString();
}

String _trimNum(num n, int digits) {
  final s = n.toStringAsFixed(digits);
  if (!s.contains('.')) return s;
  return s.replaceFirst(RegExp(r'\.?0+$'), '');
}

String formatRaidCapacity(num gb) {
  if (!gb.isFinite || gb <= 0) return '0 GB';
  if (gb >= kGbPerTb) return '${_trimNum(gb / kGbPerTb, 2)} TB';
  if (gb >= 100) return '${_trimNum(gb, 1)} GB';
  return '${_trimNum(gb, 2)} GB';
}

String formatRaidPercent(num pct) => '${_trimNum(pct, 1)}%';

class RaidPreset {
  const RaidPreset(this.id, this.input);
  final String id;
  final RaidInput input;
}

const kRaidPresets = <RaidPreset>[
  RaidPreset(
    'r5_4x4',
    RaidInput(level: RaidLevel.raid5, disks: 4, capGb: 4000),
  ),
  RaidPreset(
    'r6_8x8',
    RaidInput(level: RaidLevel.raid6, disks: 8, capGb: 8000, groupSize: 4),
  ),
  RaidPreset(
    'r10_12x12',
    RaidInput(level: RaidLevel.raid10, disks: 12, capGb: 1200),
  ),
  RaidPreset(
    'r60_24x16',
    RaidInput(
      level: RaidLevel.raid60,
      disks: 24,
      capGb: 16000,
      spare: 2,
      groupSize: 6,
    ),
  ),
];
