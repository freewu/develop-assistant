import 'dart:math' as math;

enum UsedMode { percent, capacity }

enum RateUnit { gbPerDay, gbPerMonth, pctPerDay, pctPerMonth }

class DiskInput {
  const DiskInput({
    required this.totalGb,
    required this.usedMode,
    required this.usedValue,
    required this.rateUnit,
    required this.rateValue,
    required this.thresholdPercent,
    required this.sustainDays,
    this.baseDate = '',
  });

  final double totalGb;
  final UsedMode usedMode;
  final double usedValue;
  final RateUnit rateUnit;
  final double rateValue;
  final double thresholdPercent;
  final double sustainDays;
  final String baseDate;
}

class DiskResult {
  const DiskResult({
    required this.totalGb,
    required this.usedGb,
    required this.usedPercent,
    required this.dailyGb,
    required this.monthlyGb,
    required this.yearlyGb,
    required this.remainingGb,
    required this.thresholdGb,
    required this.daysToThreshold,
    required this.daysToFull,
    required this.thresholdDate,
    required this.fullDate,
    required this.maxDailyToSustain,
    required this.overBudget,
    required this.suggestedTotalGb,
    required this.extraGb,
  });

  final double totalGb;
  final double usedGb;
  final double usedPercent;
  final double dailyGb;
  final double monthlyGb;
  final double yearlyGb;
  final double remainingGb;
  final double thresholdGb;
  final double? daysToThreshold;
  final double? daysToFull;
  final String thresholdDate;
  final String fullDate;
  final double maxDailyToSustain;
  final bool overBudget;
  final double suggestedTotalGb;
  final double extraGb;
}

const DiskInput kDefaultDiskInput = DiskInput(
  totalGb: 2048,
  usedMode: UsedMode.percent,
  usedValue: 62,
  rateUnit: RateUnit.gbPerDay,
  rateValue: 5,
  thresholdPercent: 85,
  sustainDays: 180,
  baseDate: '',
);

DateTime? parseDiskDate(String? text) {
  if (text == null || text.trim().isEmpty) return null;
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text.trim());
  if (m == null) return null;
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final dt = DateTime(y, mo, d);
  if (dt.year != y || dt.month != mo || dt.day != d) return null;
  return dt;
}

String addDays(DateTime? base, double days) {
  if (base == null || !days.isFinite) return '';
  final d = DateTime(base.year, base.month, base.day).add(
    Duration(days: days.floor()),
  );
  String p2(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${p2(d.month)}-${p2(d.day)}';
}

DiskResult computeDiskWatermark(DiskInput input) {
  final totalGb = math.max(0.0, input.totalGb);
  final usedGb = input.usedMode == UsedMode.percent
      ? totalGb * math.max(0.0, input.usedValue) / 100
      : math.max(0.0, input.usedValue);
  final usedPercent = totalGb > 0 ? usedGb / totalGb * 100 : 0.0;

  final rateValue = math.max(0.0, input.rateValue);
  double dailyGb;
  switch (input.rateUnit) {
    case RateUnit.gbPerDay:
      dailyGb = rateValue;
    case RateUnit.gbPerMonth:
      dailyGb = rateValue / 30;
    case RateUnit.pctPerDay:
      dailyGb = totalGb * rateValue / 100;
    case RateUnit.pctPerMonth:
      dailyGb = totalGb * rateValue / 100 / 30;
  }

  final thresholdPercent = math.min(100.0, math.max(0.0, input.thresholdPercent));
  final thresholdGb = totalGb * thresholdPercent / 100;
  final remainingGb = math.max(0.0, totalGb - usedGb);
  final daysToThreshold = dailyGb > 0 && totalGb > 0
      ? math.max(0.0, (thresholdGb - usedGb) / dailyGb)
      : null;
  final daysToFull = dailyGb > 0 && totalGb > 0
      ? math.max(0.0, (totalGb - usedGb) / dailyGb)
      : null;

  final sustainDays = math.max(1.0, input.sustainDays);
  final maxDailyToSustain = (thresholdGb - usedGb) / sustainDays;
  final suggestedTotalGb = thresholdPercent > 0
      ? (usedGb + dailyGb * sustainDays) / (thresholdPercent / 100)
      : totalGb;
  final base = parseDiskDate(input.baseDate);

  return DiskResult(
    totalGb: totalGb,
    usedGb: usedGb,
    usedPercent: usedPercent,
    dailyGb: dailyGb,
    monthlyGb: dailyGb * 30,
    yearlyGb: dailyGb * 365,
    remainingGb: remainingGb,
    thresholdGb: thresholdGb,
    daysToThreshold: daysToThreshold,
    daysToFull: daysToFull,
    thresholdDate: daysToThreshold == null
        ? ''
        : addDays(base, daysToThreshold),
    fullDate: daysToFull == null ? '' : addDays(base, daysToFull),
    maxDailyToSustain: maxDailyToSustain,
    overBudget: dailyGb > maxDailyToSustain,
    suggestedTotalGb: suggestedTotalGb,
    extraGb: math.max(0.0, suggestedTotalGb - totalGb),
  );
}

String formatCapacity(double gb) {
  if (!gb.isFinite) return '—';
  if (gb.abs() >= 1024) return '${(gb / 1024).toStringAsFixed(2)} TB';
  return '${gb.toStringAsFixed(2)} GB';
}

({String months, int days}) splitDuration(double days) {
  final d = math.max(0, days.floor());
  if (d >= 30) return (months: (d / 30).toStringAsFixed(1), days: d);
  return (months: '', days: d);
}

const String kDiskCommands = '''# 1. 记录当前用量（建议每天定时执行，方便算真实增速）
df -hT /data
du -sh /data 2>/dev/null

# 2. 两次差值算日均增长：
#    例如 7 天增加 35G → 日均 5G
echo "\$(( (当前已用KB - 上次已用KB) / 1024 / 1024 / 天数 )) GB/天"

# 3. 只统计大目录，定位增长来源
du -h -d 1 /data | sort -hr | head -20
du -sh /data/* | sort -hr | head -20

# 4. 清理前的安全检查：先看被删除但仍被占用的文件
lsof +L1 | sort -k7 -nr | head -20

# 5. 长期监控：写进定时任务，超阈值告警
df -P /data | awk 'NR==2 && \$5+0 >= 85 {print "水位告警: "\$5}'
''';
