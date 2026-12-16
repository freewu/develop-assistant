// NVR 存储计算纯逻辑层（码率口径，1 TB = 1000 GB 十进制）。

class NvrInput {
  const NvrInput({
    this.cameras = 4,
    this.bitrateMbps = 4,
    this.hoursPerDay = 24,
    this.days = 30,
    this.overheadPct = 10,
  });

  final double cameras;
  final double bitrateMbps;
  final double hoursPerDay;
  final double days;
  final double overheadPct;

  NvrInput copyWith({
    double? cameras,
    double? bitrateMbps,
    double? hoursPerDay,
    double? days,
    double? overheadPct,
  }) => NvrInput(
    cameras: cameras ?? this.cameras,
    bitrateMbps: bitrateMbps ?? this.bitrateMbps,
    hoursPerDay: hoursPerDay ?? this.hoursPerDay,
    days: days ?? this.days,
    overheadPct: overheadPct ?? this.overheadPct,
  );
}

class NvrResult {
  const NvrResult({
    required this.gbPerCamPerHour,
    required this.gbPerCamPerDay,
    required this.gbPerDayTotal,
    required this.gbRaw,
    required this.gbTotal,
    required this.tbTotal,
  });

  final double gbPerCamPerHour;
  final double gbPerCamPerDay;
  final double gbPerDayTotal;
  final double gbRaw;
  final double gbTotal;
  final double tbTotal;
}

const kSecondsPerHour = 3600;
const kGbPerTb = 1000;

NvrResult? calcNvr(NvrInput input) {
  final c = input.cameras;
  final b = input.bitrateMbps;
  final h = input.hoursPerDay;
  final d = input.days;
  final o = input.overheadPct;
  if (!c.isFinite || c <= 0) return null;
  if (!b.isFinite || b <= 0) return null;
  if (!h.isFinite || h <= 0 || h > 24) return null;
  if (!d.isFinite || d <= 0) return null;
  if (!o.isFinite || o < 0 || o > 100) return null;
  final hourGb = b / 8 * kSecondsPerHour / 1000;
  final dayGb = hourGb * h;
  final dayTotal = dayGb * c;
  final raw = dayTotal * d;
  final total = raw * (1 + o / 100);
  if (!hourGb.isFinite ||
      hourGb <= 0 ||
      !raw.isFinite ||
      raw <= 0 ||
      !total.isFinite ||
      total <= 0) {
    return null;
  }
  return NvrResult(
    gbPerCamPerHour: hourGb,
    gbPerCamPerDay: dayGb,
    gbPerDayTotal: dayTotal,
    gbRaw: raw,
    gbTotal: total,
    tbTotal: total / kGbPerTb,
  );
}

const kDiskSizesTb = <int>[1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18, 20];

int diskCount(double gbNeeded, double diskTb) {
  if (!gbNeeded.isFinite || gbNeeded <= 0) return 0;
  final perDisk = diskTb * kGbPerTb;
  if (!perDisk.isFinite || perDisk <= 0) return 0;
  return (gbNeeded / perDisk).ceil();
}

String formatNvrInt(num n) {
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

/// 容量显示：≥ 1000 GB 时换算成 TB（十进制），小数末尾不带多余 0。
String formatCapacity(num gb) {
  if (!gb.isFinite || gb <= 0) return '0 GB';
  if (gb >= kGbPerTb) return '${_trimNum(gb / kGbPerTb, 2)} TB';
  if (gb >= 100) return '${_trimNum(gb, 1)} GB';
  return '${_trimNum(gb, 2)} GB';
}

class NvrPreset {
  const NvrPreset(this.id, this.input);
  final String id;
  final NvrInput input;
}

const kNvrPresets = <NvrPreset>[
  NvrPreset(
    'c4_1080',
    NvrInput(
      cameras: 4,
      bitrateMbps: 4,
      hoursPerDay: 24,
      days: 30,
      overheadPct: 10,
    ),
  ),
  NvrPreset(
    'c8_4mp',
    NvrInput(
      cameras: 8,
      bitrateMbps: 6,
      hoursPerDay: 24,
      days: 30,
      overheadPct: 10,
    ),
  ),
  NvrPreset(
    'c16_motion',
    NvrInput(
      cameras: 16,
      bitrateMbps: 4,
      hoursPerDay: 6,
      days: 30,
      overheadPct: 10,
    ),
  ),
  NvrPreset(
    'c4_4k_week',
    NvrInput(
      cameras: 4,
      bitrateMbps: 12,
      hoursPerDay: 24,
      days: 7,
      overheadPct: 10,
    ),
  ),
];

class BitrateRow {
  const BitrateRow(this.name, this.pixels, this.h264, this.h265);
  final String name;
  final String pixels;
  final double h264;
  final double h265;
}

const kBitrateReference = <BitrateRow>[
  BitrateRow('720P', '1 MP', 2, 1),
  BitrateRow('1080P', '2 MP', 4, 2),
  BitrateRow('3MP', '3 MP', 6, 3),
  BitrateRow('4MP', '4 MP', 8, 4),
  BitrateRow('5MP', '5 MP', 10, 5),
  BitrateRow('4K (8MP)', '8 MP', 16, 8),
];
