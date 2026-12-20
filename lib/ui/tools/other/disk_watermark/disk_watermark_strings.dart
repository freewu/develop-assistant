import '../../../../l10n/app_language.dart';
import '../../../../l10n/app_i18n.dart';
import 'disk_watermark_core.dart';

class DiskWatermarkStrings {
  const DiskWatermarkStrings(this.language);

  final AppLanguage language;

  static DiskWatermarkStrings of(AppLanguage language) =>
      DiskWatermarkStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '按当前使用量与日均增长，推算达到水位线与彻底写满的时间，并反推扩容容量。',
    '依目前使用量與日均成長，推算達到水位線與徹底寫滿的時間，並反推擴充容量。',
    'Forecast when a volume reaches its watermark and fills up, and size the expansion needed.',
    '現在の使用量と日次増加から、しきい値到達と満杯の時期を予測し、拡張容量を逆算します。',
    'Estima cuándo se alcanza el umbral y se llena, y calcula la ampliación necesaria.',
  );
  String get capacityTitle => _t('容量与增速', '容量與增速', 'Capacity and growth', '容量と増加', 'Capacidad y crecimiento');
  String get total => _t('总容量', '總容量', 'Total capacity', '総容量', 'Capacidad total');
  String get used => _t('当前已用', '目前已用', 'Currently used', '使用量', 'Usado actual');
  String get byPercent => _t('按百分比', '按百分比', 'By percentage', '割合で', 'Por porcentaje');
  String get byCapacity => _t('按容量', '按容量', 'By capacity', '容量で', 'Por capacidad');
  String get rate => _t('增长速率', '成長速率', 'Growth rate', '増加速度', 'Tasa de crecimiento');
  String get threshold => _t('水位阈值（%）', '水位門檻（%）', 'Watermark threshold (%)', 'しきい値（%）', 'Umbral (%)');
  String get baseDate => _t('基准日期（可选，用于推算具体日期）', '基準日期（可選，用於推算具體日期）', 'Base date (optional, for actual dates)', '基準日（任意、日付予測用）', 'Fecha base (opcional)');
  String get rateHint => _t(
    '增长速率建议用「最近 7~30 天的实际增量 ÷ 天数」计算；如果业务有明显周期（如每月导出），取峰值周期更稳妥。',
    '成長速率建議用「最近 7~30 天的實際增量 ÷ 天數」計算；如果業務有明顯週期（如每月匯出），取峰值週期更穩妥。',
    'Estimate growth from the last 7–30 days actual increase ÷ days; for cyclical workloads use the peak period.',
    '増加速度は直近 7〜30 日の実増加 ÷ 日数で算出してください。周期的な業務ではピーク時の値が安全です。',
    'Calcula el crecimiento con el aumento real de los últimos 7–30 días ÷ días; en cargas cíclicas usa el pico.',
  );
  String get budgetTitle => _t('扩容预算', '擴充預算', 'Expansion budget', '拡張予算', 'Presupuesto de ampliación');
  String toThreshold(int p) => _t('距 $p% 水位线', '距 $p% 水位線', 'To $p% watermark', '$p% しきい値まで', 'Hasta el umbral $p%');
  String get full => _t('彻底写满', '徹底寫滿', 'Completely full', '満杯', 'Lleno total');
  String get current => _t('当前', '目前', 'Current', '現在', 'Actual');
  String get remaining => _t('剩余', '剩餘', 'Remaining', '残り', 'Restante');
  String get thresholdLabel => _t('阈值', '門檻', 'Threshold', 'しきい値', 'Umbral');
  String get daily => _t('日均增长', '日均成長', 'Daily growth', '日平均増加', 'Crecimiento diario');
  String get monthly => _t('月增用量', '月增用量', 'Monthly growth', '月間増加', 'Crecimiento mensual');
  String get yearly => _t('年增用量', '年增用量', 'Yearly growth', '年間増加', 'Crecimiento anual');
  String get freeSpace => _t('可用余量', '可用餘量', 'Free space', '空き容量', 'Espacio libre');
  String sustainLimit(int d) => _t(
    '要撑住 $d 天，日均增长上限',
    '要撐住 $d 天，日均成長上限',
    'To last $d days, daily growth must stay below',
    '$d 日持たせるには 1 日あたり上限',
    'Para aguantar $d días, el crecimiento diario debe ser menor que',
  );
  String get overBudget => _t('，已超出预算', '，已超出預算', ', over budget', '（予算超過）', ', fuera de presupuesto');
  String get withinBudget => _t('，仍在预算内', '，仍在預算內', ', within budget', '（予算内）', ', dentro del presupuesto');
  String suggested(int d) => _t(
    '按当前增速，$d 天后建议总容量',
    '按目前增速，$d 天後建議總容量',
    'At the current pace, recommended total capacity after $d days',
    '現在の増加が続く場合、$d 日後の推奨総容量',
    'Al ritmo actual, capacidad total recomendada en $d días',
  );
  String extra(double x, int d, int p) => _t(
    '需比现在多 ${formatCapacity(x)}，才能在 $d 天后仍低于 $p%',
    '需比現在多 ${formatCapacity(x)}，才能在 $d 天後仍低於 $p%',
    'Add ${formatCapacity(x)} to stay below $p% after $d days',
    '$d 日後に $p% 未満に保つには ${formatCapacity(x)} の追加が必要',
    'Añade ${formatCapacity(x)} para seguir bajo $p% dentro de $d días',
  );
  String get commands => _t('采集与排查命令', '採集與排查指令', 'Collection and troubleshooting commands', '収集・調査コマンド', 'Comandos de recogida y diagnóstico');
  String get copy => _t('复制', '複製', 'Copy', 'コピー', 'Copiar');
  String get copied => _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');
  String get months => _t('个月', '個月', 'months', 'か月', 'meses');
  String get days => _t('天', '天', 'days', '日', 'días');
  String get noGrowth => _t(
    '增长速度为零或未填写，无法推算时间。',
    '成長速度為零或未填寫，無法推算時間。',
    'Growth rate is zero or missing, cannot project time.',
    '増加速度が 0 または未入力のため時期を予測できません。',
    'La tasa de crecimiento es cero o falta; no se puede estimar el tiempo.',
  );
  String get dateInvalid => _t(
    '基准日期格式应为 yyyy-mm-dd',
    '基準日期格式應為 yyyy-mm-dd',
    'Base date must be yyyy-mm-dd',
    '基準日は yyyy-mm-dd 形式で入力してください',
    'La fecha base debe ser yyyy-mm-dd',
  );

  String get usedModeLabel => _t(
    '已用量的计算方式',
    '已用量的計算方式',
    'Used-value mode',
    '使用量の指定方法',
    'Modo del valor usado',
  );
  String get rateUnitLabel => _t('速率单位', '速率單位', 'Rate unit', '速度の単位', 'Unidad de tasa');
  String get sustainDays => _t(
    '要撑住的天数',
    '要撐住的天數',
    'Days to sustain',
    '維持したい日数',
    'Días a aguantar',
  );
  String get resultTitle => _t(
    '用量与时间预测',
    '用量與時間預測',
    'Usage and forecast',
    '使用量と時期予測',
    'Uso y pronóstico',
  );
  String rateUnitName(RateUnit unit) => switch (unit) {
    RateUnit.gbPerDay => _t('GB/天', 'GB/天', 'GB/day', 'GB/日', 'GB/día'),
    RateUnit.gbPerMonth => _t('GB/月', 'GB/月', 'GB/month', 'GB/月', 'GB/mes'),
    RateUnit.pctPerDay => _t('%/天', '%/天', '%/day', '%/日', '%/día'),
    RateUnit.pctPerMonth => _t('%/月', '%/月', '%/month', '%/月', '%/mes'),
  };

  String get commandsText => _t(
    kDiskCommands,
    r'''# 1. 記錄目前用量（建議每天定時執行，方便算真實增速）
df -hT /data
du -sh /data 2>/dev/null

# 2. 兩次差值算日均成長：
#    例如 7 天增加 35G → 日均 5G
echo "$(( (目前已用KB - 上次已用KB) / 1024 / 1024 / 天數 )) GB/天"

# 3. 只統計大目錄，定位成長來源
du -h -d 1 /data | sort -hr | head -20
du -sh /data/* | sort -hr | head -20

# 4. 清理前的安全檢查：先看被刪除但仍被佔用的檔案
lsof +L1 | sort -k7 -nr | head -20

# 5. 長期監控：寫進定時任務，超閾值告警
df -P /data | awk 'NR==2 && $5+0 >= 85 {print "水位告警: "$5}'
''',
    r'''# 1. Record current usage (run daily via cron for a real growth rate)
df -hT /data
du -sh /data 2>/dev/null

# 2. Daily growth from two samples:
#    e.g. +35G over 7 days -> 5G/day
echo "$(( (current_used_KB - previous_used_KB) / 1024 / 1024 / days )) GB/day"

# 3. Find what is growing
du -h -d 1 /data | sort -hr | head -20
du -sh /data/* | sort -hr | head -20

# 4. Check deleted but still-open files before cleanup
lsof +L1 | sort -k7 -nr | head -20

# 5. Long-term monitoring: cron + threshold alert
df -P /data | awk 'NR==2 && $5+0 >= 85 {print "watermark alert: "$5}'
''',
    r'''# 1. 現在の使用量を記録（実際の増加率を測るため毎日 cron 実行を推奨）
df -hT /data
du -sh /data 2>/dev/null

# 2. 2 回の差分から日次増加を算出：
#    例: 7 日で 35G 増加 → 5G/日
echo "$(( (current_used_KB - previous_used_KB) / 1024 / 1024 / days )) GB/day"

# 3. 増加しているディレクトリを特定
du -h -d 1 /data | sort -hr | head -20
du -sh /data/* | sort -hr | head -20

# 4. 掃除前の安全確認：削除済みだが使用中のファイルを確認
lsof +L1 | sort -k7 -nr | head -20

# 5. 長期監視：cron に登録ししきい値で警告
df -P /data | awk 'NR==2 && $5+0 >= 85 {print "watermark alert: "$5}'
''',
    r'''# 1. Registra el uso actual (ejecuta a diario por cron para una tasa real)
df -hT /data
du -sh /data 2>/dev/null

# 2. Crecimiento diario con dos muestras:
#    p. ej. +35G en 7 días -> 5G/día
echo "$(( (current_used_KB - previous_used_KB) / 1024 / 1024 / days )) GB/day"

# 3. Localiza qué está creciendo
du -h -d 1 /data | sort -hr | head -20
du -sh /data/* | sort -hr | head -20

# 4. Comprueba archivos borrados aún abiertos antes de limpiar
lsof +L1 | sort -k7 -nr | head -20

# 5. Monitorización a largo plazo: cron + alerta de umbral
df -P /data | awk 'NR==2 && $5+0 >= 85 {print "watermark alert: "$5}'
''',
  );
}

DiskWatermarkStrings get diskS => DiskWatermarkStrings.of(appLanguage);
