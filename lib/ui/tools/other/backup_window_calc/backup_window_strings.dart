import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import 'backup_window_core.dart';

class BackupStrings {
  const BackupStrings(this.language);

  final AppLanguage language;

  static BackupStrings of(AppLanguage language) => BackupStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '按数据量、备份策略、压缩去重与带宽，估算备份窗口、实际 RPO/RTO、恢复链与保留容量',
    '依資料量、備份策略、壓縮去重與頻寬，估算備份視窗、實際 RPO/RTO、復原鏈與保留容量',
    'Estimate backup window, actual RPO/RTO, restore chain and retention capacity from data size, policy, compression/dedup and bandwidth',
    'データ量・バックアップ方針・圧縮/重複排除・帯域から、バックアップウィンドウ、実際の RPO/RTO、復元チェーン、保持容量を見積もります',
    'Estima la ventana de respaldo, RPO/RTO real, cadena de restauración y retención según volumen, política, compresión/deduplicación y ancho de banda',
  );
  String get presetsTitle => _t('常用场景', '常用情境', 'Common scenarios', 'よくあるシナリオ', 'Escenarios comunes');
  String presetLabel(String key) => switch (key) {
    'core-db' => _t('1TB 核心库 每日增量', '1TB 核心庫 每日增量', '1TB core DB daily incremental', '1TB コア DB 日次増分', 'BD central 1TB incremental diario'),
    'vm' => _t('10TB 虚拟化 周全量+日增量', '10TB 虛擬化 週全量+日增量', '10TB virtualization weekly full + daily incremental', '10TB 仮想化 週次フル+日次増分', 'Virtualización 10TB full semanal + incremental diario'),
    'files' => _t('20TB 文件服务器 每日差异', '20TB 檔案伺服器 每日差異', '20TB file server daily differential', '20TB ファイルサーバー 日次差分', 'Servidor de archivos 20TB diferencial diario'),
    _ => _t('500GB 高频业务 每4小时备份', '500GB 高頻業務 每4小時備份', '500GB high-frequency workload every 4 hours', '500GB 高頻度業務 4 時間ごと', 'Negocio de alta frecuencia 500GB cada 4 horas'),
  };
  String presetDesc(String key) => switch (key) {
    'core-db' => _t('每日增量 + 每周全量，保留 30 天', '每日增量 + 每週全量，保留 30 天', 'Daily incremental + weekly full, 30-day retention', '日次増分 + 週次フル、30 日保持', 'Incremental diario + full semanal, retención 30 días'),
    'vm' => _t('10 TB 数据，每天一次增量，保留 14 天', '10 TB 資料，每天一次增量，保留 14 天', '10 TB data, one incremental per day, 14-day retention', '10 TB データ、1 日 1 回増分、14 日保持', '10 TB, un incremental diario, retención 14 días'),
    'files' => _t('每天差异 + 每周全量，保留 30 天', '每天差異 + 每週全量，保留 30 天', 'Daily differential + weekly full, 30-day retention', '日次差分 + 週次フル、30 日保持', 'Diferencial diario + full semanal, retención 30 días'),
    _ => _t('每 4 小时增量，保留 7 天', '每 4 小時增量，保留 7 天', 'Incremental every 4 hours, 7-day retention', '4 時間ごと増分、7 日保持', 'Incremental cada 4 horas, retención 7 días'),
  };
  String get dataTitle => _t('数据量与缩减', '資料量與縮減', 'Data size & reduction', 'データ量と削減', 'Volumen y reducción');
  String get dataTb => _t('数据集大小', '資料集大小', 'Dataset size', 'データセットサイズ', 'Tamaño del conjunto');
  String get compressRatio => _t('压缩比（原始 : 压缩后）', '壓縮比（原始 : 壓縮後）', 'Compression ratio (raw : compressed)', '圧縮率（元 : 圧縮後）', 'Relación de compresión (original : comprimido)');
  String get dedupPct => _t('去重率（%）', '去重率（%）', 'Dedup ratio (%)', '重複排除率（%）', 'Tasa de deduplicación (%)');
  String effectiveText(String p) => _t(
    '有效数据量 = 原始数据 × (1 − 去重率) ÷ 压缩比，当前有效比例约 $p%',
    '有效資料量 = 原始資料 × (1 − 去重率) ÷ 壓縮比，目前有效比例約 $p%',
    'Effective data = raw × (1 − dedup) ÷ compression; current effective ratio ≈ $p%',
    '有効データ量 = 元データ × (1 − 重複排除率) ÷ 圧縮率。現在の有効割合は約 $p%',
    'Datos efectivos = original × (1 − dedup) ÷ compresión; relación efectiva actual ≈ $p%',
  );
  String get policyTitle => _t('备份策略', '備份策略', 'Backup policy', 'バックアップ方針', 'Política de respaldo');
  String get modeLabel => _t('备份策略', '備份策略', 'Backup policy', 'バックアップ方針', 'Política de respaldo');
  String get freqPerDay => _t('备份频率（次/天）', '備份頻率（次/天）', 'Backup frequency (per day)', 'バックアップ頻度（回/日）', 'Frecuencia (por día)');
  String get fullCycleDays => _t('全量周期（天）', '全量週期（天）', 'Full backup cycle (days)', 'フル周期（日）', 'Ciclo de full (días)');
  String get dailyChangePct => _t('日均变化率（%）', '日均變化率（%）', 'Average daily change (%)', '日次変化率（%）', 'Cambio diario medio (%)');
  String get retentionDays => _t('备份保留天数（天）', '備份保留天數（天）', 'Retention (days)', '保持日数（日）', 'Retención (días)');
  String get windowTitle => _t('窗口、性能与目标', '視窗、效能與目標', 'Window, performance & targets', 'ウィンドウ・性能・目標', 'Ventana, rendimiento y objetivos');
  String get windowHours => _t('可用备份窗口（小时）', '可用備份視窗（小時）', 'Available backup window (hours)', '利用可能なウィンドウ（時間）', 'Ventana disponible (horas)');
  String get backupBandwidthMbps => _t('备份带宽（MB/s）', '備份頻寬（MB/s）', 'Backup bandwidth (MB/s)', 'バックアップ帯域（MB/s）', 'Ancho de banda (MB/s)');
  String get fixedOverheadMin => _t('单次固定开销（分钟）', '單次固定開銷（分鐘）', 'Fixed per-run overhead (minutes)', '1 回の固定オーバーヘッド（分）', 'Sobrecarga fija por ejecución (min)');
  String get restoreSpeedMbps => _t('恢复速度（MB/s）', '復原速度（MB/s）', 'Restore speed (MB/s)', '復元速度（MB/s）', 'Velocidad de restauración (MB/s)');
  String get restoreOverheadMin => _t('恢复验证与切换开销（分钟）', '復原驗證與切換開銷（分鐘）', 'Restore verification & switchover overhead (minutes)', '復元検証・切替の固定時間（分）', 'Sobrecarga de verificación y conmutación (min)');
  String get targetRpoHours => _t('目标 RPO（小时）', '目標 RPO（小時）', 'Target RPO (hours)', '目標 RPO（時間）', 'RPO objetivo (horas)');
  String get targetRtoHours => _t('目标 RTO（小时）', '目標 RTO（小時）', 'Target RTO (hours)', '目標 RTO（時間）', 'RTO objetivo (horas)');
  String get checklistTitle => _t('3-2-1 备份原则自查', '3-2-1 備份原則自查', '3-2-1 backup rule checklist', '3-2-1 バックアップ原則チェック', 'Lista 3-2-1 de respaldos');
  String get checkCopies => _t('至少 3 份副本（含生产数据）', '至少 3 份副本（含生產資料）', 'At least 3 copies (including production)', '最低 3 重のコピー（本番データ含む）', 'Al menos 3 copias (incluidos datos de producción)');
  String get checkCopiesTip => _t('生产之外保留至少 2 份独立备份', '生產之外保留至少 2 份獨立備份', 'Keep at least 2 independent copies besides production', '本番以外に独立したバックアップを 2 重以上', 'Mantenga al menos 2 copias independientes además de producción');
  String get checkMedia => _t('至少 2 种不同介质或设备', '至少 2 種不同媒體或裝置', 'At least 2 different media or devices', '最低 2 種類のメディアまたは装置', 'Al menos 2 medios o dispositivos distintos');
  String get checkMediaTip => _t('备份不依赖单一存储设备', '備份不依賴單一儲存裝置', 'Backups do not rely on a single storage device', '単一のストレージ装置に依存しない', 'Los respaldos no dependen de un solo dispositivo');
  String get checkOffsite => _t('至少 1 份异地或离线副本', '至少 1 份異地或離線副本', 'At least 1 off-site or offline copy', '最低 1 重の遠隔地またはオフラインコピー', 'Al menos 1 copia externa o sin conexión');
  String get checkOffsiteTip => _t('缺少异地/离线或不可变（WORM）副本，建议补齐', '缺少異地/離線或不可變（WORM）副本，建議補齊', 'Missing off-site/offline or immutable (WORM) copy — add one', '遠隔地/オフラインまたは不変（WORM）コピーがありません。追加を推奨', 'Falta copia externa/sin conexión o inmutable (WORM); añádala');
  String get met => _t('满足', '滿足', 'Met', '充足', 'Cumple');
  String get missing => _t('待补齐', '待補齊', 'Missing', '不足', 'Falta');
  String get recheckTip => _t('建议补齐后重新自查', '建議補齊後重新自查', 'Add it and recheck', '追加後に再チェックしてください', 'Añádalo y vuelva a comprobar');
  String get errorsTitle => _t('参数有误', '參數有誤', 'Invalid parameters', 'パラメータが不正です', 'Parámetros no válidos');
  String errorText(String zh) => switch (zh) {
    '数据集大小必须大于 0' => _t('数据集大小必须大于 0', '資料集大小必須大於 0', 'Dataset size must be greater than 0', 'データセットサイズは 0 より大きい必要があります', 'El tamaño del conjunto debe ser > 0'),
    '压缩比不能小于 1' => _t('压缩比不能小于 1', '壓縮比不能小於 1', 'Compression ratio cannot be less than 1', '圧縮率は 1 未満にできません', 'La compresión no puede ser < 1'),
    '去重率需在 0-99% 之间' => _t('去重率需在 0-99% 之间', '去重率需在 0-99% 之間', 'Dedup ratio must be between 0 and 99%', '重複排除率は 0〜99%', 'La deduplicación debe estar entre 0–99%'),
    '备份频率必须大于 0' => _t('备份频率必须大于 0', '備份頻率必須大於 0', 'Backup frequency must be greater than 0', 'バックアップ頻度は 0 より大きい必要があります', 'La frecuencia debe ser > 0'),
    '全量周期必须大于 0' => _t('全量周期必须大于 0', '全量週期必須大於 0', 'Full cycle must be greater than 0', 'フル周期は 0 より大きい必要があります', 'El ciclo de full debe ser > 0'),
    '日均变化率需在 0-100% 之间' => _t('日均变化率需在 0-100% 之间', '日均變化率需在 0-100% 之間', 'Daily change must be between 0 and 100%', '日次変化率は 0〜100%', 'El cambio diario debe estar entre 0–100%'),
    '保留天数必须大于 0' => _t('保留天数必须大于 0', '保留天數必須大於 0', 'Retention days must be greater than 0', '保持日数は 0 より大きい必要があります', 'La retención debe ser > 0'),
    '可用备份窗口必须大于 0' => _t('可用备份窗口必须大于 0', '可用備份視窗必須大於 0', 'Backup window must be greater than 0', 'バックアップウィンドウは 0 より大きい必要があります', 'La ventana debe ser > 0'),
    '备份带宽必须大于 0' => _t('备份带宽必须大于 0', '備份頻寬必須大於 0', 'Backup bandwidth must be greater than 0', 'バックアップ帯域は 0 より大きい必要があります', 'El ancho de banda debe ser > 0'),
    '单次固定开销不能为负' => _t('单次固定开销不能为负', '單次固定開銷不能為負', 'Fixed overhead cannot be negative', '固定オーバーヘッドは負にできません', 'La sobrecarga fija no puede ser negativa'),
    '恢复速度必须大于 0' => _t('恢复速度必须大于 0', '復原速度必須大於 0', 'Restore speed must be greater than 0', '復元速度は 0 より大きい必要があります', 'La velocidad de restauración debe ser > 0'),
    '恢复验证与切换开销不能为负' => _t('恢复验证与切换开销不能为负', '復原驗證與切換開銷不能為負', 'Restore verification/switchover overhead cannot be negative', '復元検証・切替時間は負にできません', 'La sobrecarga de verificación no puede ser negativa'),
    '目标 RPO 必须大于 0' => _t('目标 RPO 必须大于 0', '目標 RPO 必須大於 0', 'Target RPO must be greater than 0', '目標 RPO は 0 より大きい必要があります', 'El RPO objetivo debe ser > 0'),
    '目标 RTO 必须大于 0' => _t('目标 RTO 必须大于 0', '目標 RTO 必須大於 0', 'Target RTO must be greater than 0', '目標 RTO は 0 より大きい必要があります', 'El RTO objetivo debe ser > 0'),
    _ => zh,
  };
  String get resultTitle => _t('计算结果', '計算結果', 'Results', '計算結果', 'Resultados');
  String get actualRpo => _t('实际 RPO（最多可丢失数据的时间）', '實際 RPO（最多可遺失資料的時間）', 'Actual RPO (max tolerable data loss window)', '実際の RPO（最大データ損失時間）', 'RPO real (ventana máxima de pérdida)');
  String rpoTarget(String x, String gb) => _t(
    '目标 $x 小时 · 最多丢失约 $gb 原始数据',
    '目標 $x 小時 · 最多遺失約 $gb 原始資料',
    'Target ${x}h · up to $gb raw data lost',
    '目標 $x 時間・最大約 $gb の元データ損失',
    'Objetivo $x h · hasta $gb de datos brutos perdidos',
  );
  String get ok => _t('达标', '達標', 'OK', '達成', 'Cumple');
  String get missed => _t('未达标', '未達標', 'Missed', '未達', 'No cumple');
  String get estimatedRto => _t('估算 RTO（从故障到恢复业务）', '估算 RTO（從故障到復原業務）', 'Estimated RTO (failure to service restored)', '推定 RTO（障害から業務復旧まで）', 'RTO estimado (del fallo al servicio restaurado)');
  String rtoTarget(String x, String gb) => _t(
    '目标 $x 小时 · 恢复数据量 $gb',
    '目標 $x 小時 · 復原資料量 $gb',
    'Target ${x}h · restore volume $gb',
    '目標 $x 時間・復元データ量 $gb',
    'Objetivo $x h · volumen a restaurar $gb',
  );
  String get backupWindow => _t('备份窗口', '備份視窗', 'Backup window', 'バックアップウィンドウ', 'Ventana de respaldo');
  String windowOk(String p) => _t('满足（占用 $p%）', '滿足（佔用 $p%）', 'Met ($p% used)', '充足（使用率 $p%）', 'Cumple ($p% usado)');
  String windowBad(String p) => _t('超出（占用 $p%）', '超出（佔用 $p%）', 'Exceeded ($p% used)', '超過（使用率 $p%）', 'Superada ($p% usado)');
  String minBwHint(String bw) => _t(
    '满足窗口最低带宽 $bw MB/s',
    '滿足視窗最低頻寬 $bw MB/s',
    'Min bandwidth to fit window: $bw MB/s',
    'ウィンドウ内に収める最低帯域 $bw MB/s',
    'Ancho de banda mínimo para la ventana: $bw MB/s',
  );
  String get fullDataLabel => _t('单次全量有效数据量', '單次全量有效資料量', 'Effective full backup size', '1 回のフル有効データ量', 'Tamaño efectivo del full');
  String get fullDurationLabel => _t('全量备份耗时', '全量備份耗時', 'Full backup duration', 'フルバックアップ時間', 'Duración del full');
  String get incDataLabel => _t('单次增量数据量', '單次增量資料量', 'Incremental size per run', '1 回の増分データ量', 'Tamaño incremental por ejecución');
  String get incDurationLabel => _t('单次增量耗时', '單次增量耗時', 'Incremental duration per run', '1 回の増分時間', 'Duración incremental por ejecución');
  String get restoreChainLabel => _t('恢复链数据量', '復原鏈資料量', 'Restore chain volume', '復元チェーン容量', 'Volumen de la cadena');
  String get retentionEstLabel => _t('保留期存储估算', '保留期儲存估算', 'Retention storage estimate', '保持期間の保存量見積もり', 'Estimación de retención');
  String retentionBreak(String f, String i) => _t(
    '含全量 $f 份 + 增量/差异 $i 份',
    '含全量 $f 份 + 增量/差異 $i 份',
    '$f full + $i incremental/differential',
    'フル $f 份 + 増分/差分 $i 份',
    '$f full + $i incremental/diferencial',
  );
  String get withBufferLabel => _t('建议预留（1.2 倍）', '建議預留（1.2 倍）', 'Recommended reserve (×1.2)', '推奨予備（1.2 倍）', 'Reserva recomendada (×1.2)');
  String get minBwLabel => _t('满足窗口最低带宽', '滿足視窗最低頻寬', 'Min bandwidth to fit window', 'ウィンドウ内の最低帯域', 'Ancho de banda mínimo');
  String get windowEvalTitle => _t('备份窗口评估', '備份視窗評估', 'Backup window assessment', 'バックアップウィンドウ評価', 'Evaluación de la ventana');
  String windowEvalText({
    required String gb,
    required String bw,
    required String dur,
    required String win,
    required String left,
    required String inc,
    required String incDur,
  }) => _t(
    '全量 $gb 以 $bw MB/s 备份约需 $dur，可用窗口 $win 小时，余量约 $left 小时；单次增量约 $inc，耗时 $incDur。',
    '全量 $gb 以 $bw MB/s 備份約需 $dur，可用視窗 $win 小時，餘量約 $left 小時；單次增量約 $inc，耗時 $incDur。',
    'Full $gb at $bw MB/s takes about $dur; window ${win}h leaves ~${left}h; incremental ~$inc takes $incDur.',
    'フル $gb を $bw MB/s で約 $dur、ウィンドウ $win 時間で余裕約 $left 時間。増分は約 $inc で $incDur。',
    'Full $gb a $bw MB/s tarda ~$dur; ventana ${win}h deja ~${left}h; incremental ~$inc tarda $incDur.',
  );
  String restoreEvalText({required String sp, required String dur, required String ov}) => _t(
    '按 $sp MB/s 恢复约 $dur（含 $ov 分钟验证切换开销）。',
    '按 $sp MB/s 復原約 $dur（含 $ov 分鐘驗證切換開銷）。',
    'Restore at $sp MB/s takes about $dur (including $ov min verification/switchover).',
    '$sp MB/s で復元すると約 $dur（検証・切替 $ov 分を含む）。',
    'Restaurar a $sp MB/s tarda ~$dur (incluye $ov min de verificación/conmutación).',
  );
  String retentionEvalText({
    required String d,
    required String f,
    required String i,
    required String total,
    required String buf,
  }) => _t(
    '保留 $d 天约需 $f 份全量 + $i 份增量/差异，共 $total，建议预留 1.2 倍约 $buf。',
    '保留 $d 天約需 $f 份全量 + $i 份增量/差異，共 $total，建議預留 1.2 倍約 $buf。',
    'Retaining $d days needs about $f full + $i incremental/differential, $total total; reserve ×1.2 ≈ $buf.',
    '$d 日保持にはフル $f 份 + 増分/差分 $i 份、合計 $total。1.2 倍の予備として約 $buf を推奨。',
    'Retener $d días necesita ~$f full + $i incremental/diferencial, $total total; reserve ×1.2 ≈ $buf.',
  );
  String get checklistResultTitle => _t('3-2-1 备份原则自查结果', '3-2-1 備份原則自查結果', '3-2-1 backup rule result', '3-2-1 チェック結果', 'Resultado de la regla 3-2-1');
  String get modeCompareTitle => _t('备份模式对照', '備份模式對照', 'Backup mode comparison', 'バックアップモード比較', 'Comparación de modos');
  String get modeCol => _t('模式', '模式', 'Mode', 'モード', 'Modo');
  String get current => _t('当前', '目前', 'Current', '現在', 'Actual');
  String get dataPerRun => _t('单次备份数据', '單次備份資料', 'Data per run', '1 回のバックアップデータ', 'Datos por ejecución');
  String modeDataDesc(BackupMode m) => switch (m) {
    BackupMode.full => _t('每次都是全量数据', '每次都是全量資料', 'Full data every time', '毎回フルデータ', 'Datos completos cada vez'),
    BackupMode.incremental => _t('首次全量，之后仅备份变化数据', '首次全量，之後僅備份變化資料', 'First full, then changes only', '初回フルの後は変更データのみ', 'Primer full, luego solo cambios'),
    BackupMode.differential => _t('首次全量，之后备份相对上次全量的变化', '首次全量，之後備份相對上次全量的變化', 'First full, then changes since last full', '初回フルの後、前回フルからの変更分', 'Primer full, luego cambios desde el último full'),
  };
  String get chainCol => _t('恢复链', '復原鏈', 'Restore chain', '復元チェーン', 'Cadena de restauración');
  String get traitsCol => _t('特点', '特點', 'Traits', '特徴', 'Características');
  String get sceneCol => _t('适用场景', '適用情境', 'Use cases', '用途', 'Casos de uso');
  String modeLabelOf(BackupMode m) => switch (m) {
    BackupMode.full => _t('每次全量', '每次全量', 'Full every run', '毎回フル', 'Full cada vez'),
    BackupMode.incremental => _t('全量 + 增量', '全量 + 增量', 'Full + incremental', 'フル + 増分', 'Full + incremental'),
    BackupMode.differential => _t('全量 + 差异', '全量 + 差異', 'Full + differential', 'フル + 差分', 'Full + diferencial'),
  };
  String modeChainOf(BackupMode m) => switch (m) {
    BackupMode.full => _t('只需 1 份最新全量', '只需 1 份最新全量', 'Only the latest full copy', '最新フル 1 份のみ', 'Solo la última copia full'),
    BackupMode.incremental => _t('1 份全量 + 多份增量', '1 份全量 + 多份增量', '1 full + multiple incrementals', 'フル 1 份 + 増分複数', '1 full + varios incrementales'),
    BackupMode.differential => _t('1 份全量 + 1 份最新差异', '1 份全量 + 1 份最新差異', '1 full + latest differential', 'フル 1 份 + 最新差分 1 份', '1 full + último diferencial'),
  };
  String modeFeatureOf(BackupMode m) => switch (m) {
    BackupMode.full => _t('备份最慢，恢复最快', '備份最慢，復原最快', 'Slowest backup, fastest restore', 'バックアップ最遅、復元最速', 'Respaldo más lento, restauración más rápida'),
    BackupMode.incremental => _t('备份最快，恢复链最长', '備份最快，復原鏈最長', 'Fastest backup, longest restore chain', 'バックアップ最速、復元チェーン最長', 'Respaldo más rápido, cadena más larga'),
    BackupMode.differential => _t('备份与恢复速度折中', '備份與復原速度折中', 'Balanced backup and restore speed', 'バックアップと復元のバランス型', 'Equilibrio entre respaldo y restauración'),
  };
  String modeSceneOf(BackupMode m) => switch (m) {
    BackupMode.full => _t('数据量小、恢复时间敏感、备份窗口充足', '資料量小、復原時間敏感、備份視窗充足', 'Small data, tight RTO, ample backup window', 'データ量が少なく復元時間に厳しく、ウィンドウに余裕', 'Poco dato, RTO estricto, ventana amplia'),
    BackupMode.incremental => _t('数据量大、备份窗口紧张', '資料量大、備份視窗緊張', 'Large data, tight backup window', 'データ量が多くウィンドウが厳しい', 'Muchos datos, ventana ajustada'),
    BackupMode.differential => _t('平衡备份窗口与恢复时间', '平衡備份視窗與復原時間', 'Balance backup window and restore time', 'ウィンドウと復元時間のバランス', 'Equilibra ventana y tiempo de restauración'),
  };
  String get notesTitle => _t('计算说明', '計算說明', 'Calculation notes', '計算の説明', 'Notas de cálculo');
  List<String> get notes => <String>[
    _t(
      '有效数据量 = 原始数据 × (1 − 去重率) ÷ 压缩比；实际缩减效果受数据类型、备份软件与去重粒度影响，请以实测缩减率为准。',
      '有效資料量 = 原始資料 × (1 − 去重率) ÷ 壓縮比；實際縮減效果受資料類型、備份軟體與去重粒度影響，請以實測縮減率為準。',
      'Effective data = raw × (1 − dedup) ÷ compression; actual reduction depends on data type, backup software and dedup granularity — measure it.',
      '有効データ量 = 元データ × (1 − 重複排除率) ÷ 圧縮率。実際の削減率はデータ種別・バックアップ製品・重複排除粒度に左右されるため、実測値を基準にしてください。',
      'Datos efectivos = original × (1 − dedup) ÷ compresión; la reducción real depende del tipo de dato, software y granularidad; mida su propia cifra.',
    ),
    _t(
      '备份耗时 = 有效数据量 ÷ 备份带宽 + 单次固定开销；全量周期内增量按「日变化率 ÷ 每天备份次数」估算，差异按「日变化率 × 距上次全量天数」估算，最坏情况取完整周期。',
      '備份耗時 = 有效資料量 ÷ 備份頻寬 + 單次固定開銷；全量週期內增量按「日變化率 ÷ 每天備份次數」估算，差異按「日變化率 × 距上次全量天數」估算，最壞情況取完整週期。',
      'Backup time = effective data ÷ bandwidth + fixed overhead; incrementals use daily change ÷ backups per day, differentials use daily change × days since last full, worst case over a full cycle.',
      'バックアップ時間 = 有効データ量 ÷ 帯域 + 固定オーバーヘッド。増分は「日次変化率 ÷ 1 日の回数」、差分は「日次変化率 × フルからの日数」で見積もり、最悪ケースはフル周期全体です。',
      'Tiempo = datos efectivos ÷ ancho de banda + sobrecarga fija; incrementales usan cambio diario ÷ respaldos por día, diferenciales cambio diario × días desde el último full; el peor caso cubre el ciclo completo.',
    ),
    _t(
      '实际 RPO = max(备份间隔, 单次计划备份耗时)：若备份能在间隔内完成，RPO 等于备份间隔；若单次备份耗时超过间隔，实际可恢复点会被拉长。',
      '實際 RPO = max(備份間隔, 單次計畫備份耗時)：若備份能在間隔內完成，RPO 等於備份間隔；若單次備份耗時超過間隔，實際可復原點會被拉長。',
      'Actual RPO = max(interval, planned backup duration): if a backup finishes within the interval RPO equals the interval, otherwise the recovery point stretches.',
      '実際の RPO = max(バックアップ間隔, 計画したバックアップ時間)。間隔内に完了すれば RPO は間隔どおり、超えると復元可能時点が延びます。',
      'RPO real = max(intervalo, duración planificada); si el respaldo termina dentro del intervalo, RPO es el intervalo; si no, el punto de recuperación se alarga.',
    ),
    _t(
      'RTO 按最坏恢复链估算：恢复链数据量 ÷ 恢复速度 + 恢复定位、验证与切换固定开销；增量备份需要回放全量后的所有增量，全量周期越长恢复越慢。',
      'RTO 按最壞復原鏈估算：復原鏈資料量 ÷ 復原速度 + 復原定位、驗證與切換固定開銷；增量備份需要回放全量後的所有增量，全量週期越長復原越慢。',
      'RTO uses the worst-case restore chain: chain volume ÷ restore speed + fixed verification/switchover overhead; incrementals replay all changes after the full, so longer cycles slow recovery.',
      'RTO は最悪ケースの復元チェーンで見積もります。チェーン容量 ÷ 復元速度 + 検証・切替の固定時間。増分はフル後のすべてを再生するため、フル周期が長いほど復元が遅くなります。',
      'RTO usa la cadena de restauración peor caso: volumen ÷ velocidad + sobrecarga de verificación; incrementales reproducen todos los cambios tras el full, por lo que ciclos más largos ralentizan la restauración.',
    ),
    _t(
      '保留容量按当前策略估算全量与增量/差异份数，采用十进制容量（1 TB = 1000 GB），未包含元数据、校验与快照开销，建议按 1.2 倍预留。',
      '保留容量按目前策略估算全量與增量/差異份數，採用十進位容量（1 TB = 1000 GB），未包含中繼資料、校驗與快照開銷，建議按 1.2 倍預留。',
      'Retention estimates full and incremental/differential counts with decimal units (1 TB = 1000 GB), excluding metadata, checksums and snapshots; reserve ×1.2.',
      '保持容量は現在の方式でフルと増分/差分の份数を十進単位（1 TB = 1000 GB）で算出します。メタデータ・チェックサム・スナップショットは含まないため 1.2 倍の余裕を推奨します。',
      'La retención estima copias full e incrementales/diferenciales con unidades decimales (1 TB = 1000 GB), sin metadatos, checksums ni snapshots; reserve ×1.2.',
    ),
    _t(
      '3-2-1 原则：至少 3 份副本、2 种不同介质、1 份异地或离线副本；建议定期做恢复演练，验证备份文件可恢复且 RTO 符合预期。',
      '3-2-1 原則：至少 3 份副本、2 種不同介質、1 份異地或離線副本；建議定期做復原演練，驗證備份檔案可復原且 RTO 符合預期。',
      '3-2-1 rule: 3 copies, 2 media types, 1 off-site/offline copy; rehearse restores regularly to verify backups and RTO.',
      '3-2-1 原則：3 重コピー、2 種のメディア、1 重の遠隔地/オフラインコピー。定期的に復元演習を行い、バックアップの復元性と RTO を確認してください。',
      'Regla 3-2-1: 3 copias, 2 tipos de medio, 1 copia externa/sin conexión; ensaye restauraciones periódicamente para verificar los respaldos y el RTO.',
    ),
  ];

  String formatMinutes(double min) {
    if (!min.isFinite) return '—';
    if (min >= 60) {
      final h = (min / 60).floor();
      final m = (min % 60).round();
      final hText = _t('$h 小时', '$h 小時', '${h}h', '$h 時間', '$h h');
      final mText = _t('$m 分钟', '$m 分鐘', '${m} min', '$m 分', '$m min');
      return m > 0 ? '$hText $mText' : hText;
    }
    final m = min.round();
    return _t('$m 分钟', '$m 分鐘', '$m min', '$m 分', '$m min');
  }

  String formatHours(double h) {
    if (!h.isFinite) return '—';
    if (h >= 24 && h % 24 == 0) {
      final d = h ~/ 24;
      return _t('$d 天', '$d 天', '$d days', '$d 日', '$d días');
    }
    final text = h % 1 == 0 ? '${h.round()}' : h.toStringAsFixed(1);
    return _t('$text 小时', '$text 小時', '${text}h', '$text 時間', '$text h');
  }

  String chainText(BackupInput inp, BackupResult r) {
    final parts = <String>[];
    if (r.restoreChainFull > 0) {
      parts.add(
        _t(
          '${r.restoreChainFull} 份全量',
          '${r.restoreChainFull} 份全量',
          '${r.restoreChainFull} full',
          'フル ${r.restoreChainFull} 份',
          '${r.restoreChainFull} full',
        ),
      );
    }
    if (r.restoreChainInc > 0) {
      final kind = inp.mode == BackupMode.differential
          ? _t('差异', '差異', 'differential', '差分', 'diferencial')
          : _t('增量', '增量', 'incremental', '増分', 'incremental');
      parts.add(
        _t(
          '${r.restoreChainInc} 份$kind',
          '${r.restoreChainInc} 份$kind',
          '${r.restoreChainInc} $kind',
          '$kind ${r.restoreChainInc} 份',
          '${r.restoreChainInc} $kind',
        ),
      );
    }
    final left = parts.join(' + ');
    final gb = formatBackupGb(r.restoreChainGb);
    return _t(
      '恢复链：$left（最坏情况），共 $gb',
      '復原鏈：$left（最壞情況），共 $gb',
      'Restore chain: $left (worst case), $gb total',
      '復元チェーン：$left（最悪ケース）、合計 $gb',
      'Cadena de restauración: $left (peor caso), $gb en total',
    );
  }
}

BackupStrings get backupS => BackupStrings.of(appLanguage);
