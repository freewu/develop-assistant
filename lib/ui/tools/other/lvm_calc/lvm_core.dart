import 'dart:math' as math;

enum LvmDiskUnit { gb, tb }

enum LvFs { xfs, ext4, swap }

class LvSpec {
  const LvSpec({required this.name, required this.sizeGb, required this.fs});

  final String name;
  final double sizeGb;
  final LvFs fs;

  LvSpec copyWith({String? name, double? sizeGb, LvFs? fs}) =>
      LvSpec(name: name ?? this.name, sizeGb: sizeGb ?? this.sizeGb, fs: fs ?? this.fs);
}

class LvmInput {
  const LvmInput({
    required this.diskCount,
    required this.diskSize,
    required this.diskUnit,
    required this.peSizeMb,
    required this.vgReservePercent,
    required this.vgName,
    required this.fsOverheadPercent,
    required this.lvs,
  });

  final double diskCount;
  final double diskSize;
  final LvmDiskUnit diskUnit;
  final double peSizeMb;
  final double vgReservePercent;
  final String vgName;
  final double fsOverheadPercent;
  final List<LvSpec> lvs;
}

class LvmError {
  const LvmError(this.code, [this.arg]);

  final String code;
  final double? arg;
}

class LvmResult {
  const LvmResult({
    required this.rawGb,
    required this.vgTotalGb,
    required this.peCount,
    required this.peAlignedGb,
    required this.metadataGb,
    required this.vgReserveGb,
    required this.allocatedGb,
    required this.remainingGb,
    required this.fsOverheadGb,
    required this.writableGb,
    required this.usagePercent,
    required this.error,
  });

  final double rawGb;
  final double vgTotalGb;
  final double peCount;
  final double peAlignedGb;
  final double metadataGb;
  final double vgReserveGb;
  final double allocatedGb;
  final double remainingGb;
  final double fsOverheadGb;
  final double writableGb;
  final double usagePercent;
  final LvmError? error;
}

const List<double> kPeOptions = <double>[1, 2, 4, 8, 16, 32, 64];

const LvmInput kDefaultLvmInput = LvmInput(
  diskCount: 4,
  diskSize: 2,
  diskUnit: LvmDiskUnit.tb,
  peSizeMb: 4,
  vgReservePercent: 10,
  vgName: 'vg_data',
  fsOverheadPercent: 2,
  lvs: <LvSpec>[
    LvSpec(name: 'lv_root', sizeGb: 50, fs: LvFs.xfs),
    LvSpec(name: 'lv_var', sizeGb: 100, fs: LvFs.xfs),
    LvSpec(name: 'lv_home', sizeGb: 200, fs: LvFs.xfs),
    LvSpec(name: 'lv_swap', sizeGb: 16, fs: LvFs.swap),
  ],
);

class LvmPreset {
  const LvmPreset(this.key, this.label, this.patch);

  final String key;
  final String label;
  final LvmInputPatch patch;
}

class LvmInputPatch {
  const LvmInputPatch({
    this.vgReservePercent,
    this.lvs,
  });

  final double? vgReservePercent;
  final List<LvSpec>? lvs;
}

const List<LvmPreset> kLvmPresets = <LvmPreset>[
  LvmPreset('general', '通用服务器', LvmInputPatch(lvs: <LvSpec>[
    LvSpec(name: 'lv_root', sizeGb: 50, fs: LvFs.xfs),
    LvSpec(name: 'lv_var', sizeGb: 100, fs: LvFs.xfs),
    LvSpec(name: 'lv_home', sizeGb: 200, fs: LvFs.xfs),
    LvSpec(name: 'lv_swap', sizeGb: 16, fs: LvFs.swap),
  ])),
  LvmPreset('database', '数据库服务器', LvmInputPatch(
    vgReservePercent: 20,
    lvs: <LvSpec>[
      LvSpec(name: 'lv_root', sizeGb: 50, fs: LvFs.xfs),
      LvSpec(name: 'lv_data', sizeGb: 500, fs: LvFs.xfs),
      LvSpec(name: 'lv_log', sizeGb: 100, fs: LvFs.xfs),
      LvSpec(name: 'lv_swap', sizeGb: 32, fs: LvFs.swap),
    ],
  )),
  LvmPreset('single-root', '只分一个根分区', LvmInputPatch(
    vgReservePercent: 10,
    lvs: <LvSpec>[LvSpec(name: 'lv_root', sizeGb: 0, fs: LvFs.xfs)],
  )),
];

double diskUnitToGb(double size, LvmDiskUnit unit) =>
    unit == LvmDiskUnit.tb ? size * 1024 : size;

List<String> deviceNames(int count) => <String>[
  for (var i = 0; i < count; i++) '/dev/sd${String.fromCharCode(98 + i)}',
];

double _clampPercent(double v) =>
    !v.isFinite ? 0 : math.min(99, math.max(0, v));

LvmResult computeLvm(LvmInput input) {
  final rawGb = math.max(0.0, input.diskCount) *
      math.max(0.0, diskUnitToGb(input.diskSize, input.diskUnit));
  final vgTotalGb = rawGb * (1 - _clampPercent(input.vgReservePercent) / 100);
  final peGb = math.max(1.0, input.peSizeMb) / 1024;
  final rawPes = vgTotalGb / peGb;
  final metadataGb = math.max(0.0, input.diskCount) * (1 / 1024);
  final usableForPes = math.max(0.0, vgTotalGb - metadataGb);
  final peCount = (usableForPes / peGb).floorToDouble();
  final peAlignedGb = peCount * peGb;
  final vgReserveGb = rawGb - vgTotalGb;
  final lvs = <LvSpec>[
    for (final lv in input.lvs)
      lv.sizeGb <= 0 ? lv.copyWith(sizeGb: peAlignedGb) : lv,
  ];
  final allocatedGb = lvs.fold<double>(0, (s, lv) => s + math.max(0.0, lv.sizeGb));
  final remainingGb = peAlignedGb - allocatedGb;
  final fsOverheadGb = lvs
      .where((lv) => lv.fs != LvFs.swap)
      .fold<double>(
        0,
        (s, lv) => s + math.max(0.0, lv.sizeGb) * _clampPercent(input.fsOverheadPercent) / 100,
      );
  final writableGb = math.max(0.0, allocatedGb - fsOverheadGb);
  final usagePercent = peAlignedGb > 0 ? (allocatedGb / peAlignedGb) * 100 : 0.0;

  LvmError? error;
  if (input.diskCount < 1) {
    error = const LvmError('count');
  } else if (rawGb <= 0) {
    error = const LvmError('size');
  } else if (input.lvs.isEmpty) {
    error = const LvmError('no-lv');
  } else if (remainingGb < 0) {
    error = LvmError('over', -remainingGb);
  } else if (rawPes < 1) {
    error = const LvmError('small');
  }

  return LvmResult(
    rawGb: rawGb,
    vgTotalGb: vgTotalGb,
    peCount: peCount,
    peAlignedGb: peAlignedGb,
    metadataGb: metadataGb,
    vgReserveGb: vgReserveGb,
    allocatedGb: allocatedGb,
    remainingGb: math.max(0.0, remainingGb),
    fsOverheadGb: fsOverheadGb,
    writableGb: writableGb,
    usagePercent: usagePercent,
    error: error,
  );
}

String formatGb(double gb) {
  if (!gb.isFinite) return '-';
  if (gb.abs() >= 1024) return '${_stripZero((gb / 1024).toStringAsFixed(2))} TB';
  return '${_stripZero(gb.toStringAsFixed(2))} GB';
}

String _stripZero(String s) =>
    s
        .replaceFirst(RegExp(r'\.0+$'), '')
        .replaceFirstMapped(RegExp(r'(\.\d*?)0+$'), (m) => m[1]!);

class LvmCommandLabels {
  const LvmCommandLabels({
    this.pv = '# 1. Create physical volumes',
    this.vg = '# 2. Create volume group (PE size {pe}MB)',
    this.lv = '# 3. Create logical volumes',
    this.dataWarning = '# Verify the disks hold no data to keep before running',
    this.format = '# 4. Format and mount',
    this.remaining = '# {size} stays in the VG for future growth or snapshots',
  });

  final String pv;
  final String vg;
  final String lv;
  final String dataWarning;
  final String format;
  final String remaining;

  String vgLine(double peMb) => vg.replaceAll('{pe}', opsFmt(peMb));
  String remainingLine(String size) => remaining.replaceAll('{size}', size);
}

String buildLvmCommands(
  LvmInput input,
  LvmResult result, [
  LvmCommandLabels labels = const LvmCommandLabels(),
]) {
  final devs = deviceNames(math.max(1, input.diskCount.round()));
  final vg = input.vgName.trim().isEmpty ? 'vg_data' : input.vgName.trim();
  final lines = <String>[];
  lines.add(labels.pv);
  lines.add('pvcreate ${devs.join(' ')}');
  lines.add('');
  lines.add(labels.vgLine(input.peSizeMb));
  lines.add('vgcreate -s ${opsFmt(input.peSizeMb)}M $vg ${devs.join(' ')}');
  lines.add('');
  lines.add(labels.lv);
  lines.add(labels.dataWarning);
  final lvs = <LvSpec>[
    for (final lv in input.lvs)
      lv.sizeGb <= 0
          ? lv.copyWith(sizeGb: result.peAlignedGb)
          : lv,
  ];
  for (final lv in lvs) {
    final name = lv.name.isEmpty ? 'lv' : lv.name;
    lines.add('lvcreate -L ${_lvmSize(lv.sizeGb)} -n $name $vg');
  }
  lines.add('');
  lines.add(labels.format);
  for (final lv in lvs) {
    final name = lv.name.isEmpty ? 'lv' : lv.name;
    final path = '/dev/$vg/$name';
    final mp = '/mnt/$name';
    if (lv.fs == LvFs.swap) {
      lines.add('mkswap $path && swapon $path');
    } else {
      lines.add('mkfs.${lv.fs.name} $path && mount $path $mp');
    }
  }
  if (result.remainingGb > 0) {
    lines.add('');
    lines.add(labels.remainingLine(formatGb(result.remainingGb)));
  }
  return lines.join('\n');
}

/// LVM 命令行容量写法：`512G` / `2T`（无空格）。
String _lvmSize(double gb) {
  if (!gb.isFinite) return '0G';
  if (gb.abs() >= 1024) {
    return '${_stripZero((gb / 1024).toStringAsFixed(2))}T';
  }
  return '${_stripZero(gb.toStringAsFixed(2))}G';
}

String opsFmt(double n) =>
    n == n.roundToDouble() ? '${n.round()}' : _stripZero(n.toString());
