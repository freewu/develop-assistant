import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import 'log_capacity_core.dart';

class LogCapacityStrings {
  const LogCapacityStrings(this.language);

  final AppLanguage language;

  static LogCapacityStrings of(AppLanguage language) =>
      LogCapacityStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '按日志量、压缩比、副本与保留天数，估算存储需求、节点与 ES 分片，生成 ILM / logrotate / Loki 建议',
    '按日誌量、壓縮比、副本與保留天數，估算儲存需求、節點與 ES 分片，產生 ILM / logrotate / Loki 建議',
    'Estimate storage, nodes and ES shards from log volume, compression, replicas and retention, and generate ILM / logrotate / Loki configs',
    'ログ量・圧縮率・レプリカ・保持日数から、ストレージ要件・ノード・ES シャードを見積もり、ILM / logrotate / Loki の設定案を生成します',
    'Estima almacenamiento, nodos y shards ES según volumen, compresión, réplicas y retención; genera configuraciones ILM / logrotate / Loki',
  );
  String get presetsTitle => _t('场景预设', '情境預設', 'Presets', 'プリセット', 'Ajustes');
  String presetLabel(String key) => switch (key) {
    'p1' => _t('10 台 × 5GB/天 保留 30 天', '10 台 × 5GB/天 保留 30 天', '10 hosts × 5GB/day, 30-day retention', '10 台 × 5GB/日・30 日保持', '10 hosts × 5GB/día, 30 días'),
    'p2' => _t('50 台 × 20GB/天 保留 15 天', '50 台 × 20GB/天 保留 15 天', '50 hosts × 20GB/day, 15-day retention', '50 台 × 20GB/日・15 日保持', '50 hosts × 20GB/día, 15 días'),
    'p3' => _t('3 台 × 1GB/天 保留 90 天', '3 台 × 1GB/天 保留 90 天', '3 hosts × 1GB/day, 90-day retention', '3 台 × 1GB/日・90 日保持', '3 hosts × 1GB/día, 90 días'),
    _ => _t('100 台 × 50GB/天 保留 7 天', '100 台 × 50GB/天 保留 7 天', '100 hosts × 50GB/day, 7-day retention', '100 台 × 50GB/日・7 日保持', '100 hosts × 50GB/día, 7 días'),
  };
  String get logTitle => _t('日志产生与存储', '日誌產生與儲存', 'Log generation & storage', 'ログ生成と保存', 'Generación y almacenamiento de logs');
  String get singleHostDailyGb => _t('单机日均日志量（GB/天）', '單機日均日誌量（GB/天）', 'Daily logs per host (GB/day)', 'ホストあたり日次ログ量（GB/日）', 'Logs diarios por host (GB/día)');
  String get hosts => _t('主机数量（台）', '主機數量（台）', 'Hosts', 'ホスト数', 'Hosts');
  String get compressionRatio => _t('压缩比（原始 : 压缩后）', '壓縮比（原始 : 壓縮後）', 'Compression ratio (raw : compressed)', '圧縮率（元 : 圧縮後）', 'Relación de compresión (original : comprimido)');
  String get replicas => _t('存储副本数（含主副本）', '儲存副本數（含主副本）', 'Storage replicas (incl. primary)', '保存レプリカ数（プライマリ含む）', 'Réplicas de almacenamiento (incl. primaria)');
  String get overheadPct => _t('索引与元数据开销（%）', '索引與中繼資料開銷（%）', 'Index & metadata overhead (%)', 'インデックス・メタデータのオーバーヘッド（%）', 'Sobrecarga de índice y metadatos (%)');
  String get retentionDays => _t('日志保留天数（天）', '日誌保留天數（天）', 'Log retention (days)', 'ログ保持日数（日）', 'Retención de logs (días)');
  String get formulaHint => _t(
    '存储需求 = 原始日志量 ÷ 压缩比 × 副本数 × (1 + 索引/元数据开销)，压缩比与开销请以实际日志类型实测为准',
    '儲存需求 = 原始日誌量 ÷ 壓縮比 × 副本數 × (1 + 索引/中繼資料開銷)，壓縮比與開銷請以實際日誌類型實測為準',
    'Storage = raw logs ÷ compression × replicas × (1 + overhead); measure compression and overhead for your log types',
    '保存量 = 元ログ量 ÷ 圧縮率 × レプリカ数 × (1 + インデックス/メタデータ)。圧縮率とオーバーヘッドは実ログで実測してください',
    'Almacenamiento = logs brutos ÷ compresión × réplicas × (1 + sobrecarga); mida compresión y sobrecarga con sus logs reales',
  );
  String get capacityTitle => _t('容量与分片规划', '容量與分片規劃', 'Capacity & shard planning', '容量とシャード計画', 'Capacidad y planificación de shards');
  String get nodeDiskTb => _t('单节点磁盘容量（TB）', '單節點磁碟容量（TB）', 'Disk capacity per node (TB)', 'ノードあたりディスク容量（TB）', 'Capacidad de disco por nodo (TB)');
  String get nodeDiskCount => _t('单节点磁盘数（块）', '單節點磁碟數（顆）', 'Disks per node', 'ノードあたりディスク数', 'Discos por nodo');
  String get watermarkPct => _t('水位上限（%）', '水位上限（%）', 'Watermark limit (%)', '使用率上限（%）', 'Límite de ocupación (%)');
  String get shardTargetGb => _t('ES 单分片目标大小（GB）', 'ES 單分片目標大小（GB）', 'ES target shard size (GB)', 'ES シャード目標サイズ（GB）', 'Tamaño objetivo del shard ES (GB)');
  String get localTitle => _t('本机 logrotate 规划', '本機 logrotate 規劃', 'Local logrotate planning', 'ローカル logrotate 計画', 'Planificación de logrotate local');
  String get localRetentionDays => _t('本机保留天数（天）', '本機保留天數（天）', 'Local retention (days)', 'ローカル保持日数（日）', 'Retención local (días)');
  String get rotateSizeMb => _t('单文件轮转阈值（MB）', '單檔輪轉閾值（MB）', 'Rotation size threshold (MB)', 'ローテーションしきい値（MB）', 'Umbral de rotación (MB)');
  String get errorsTitle => _t('参数有误', '參數有誤', 'Invalid parameters', 'パラメータが不正です', 'Parámetros no válidos');
  String errorText(String zh) => switch (zh) {
    '单机日均日志量必须大于 0' => _t('单机日均日志量必须大于 0', '單機日均日誌量必須大於 0', 'Daily logs per host must be > 0', 'ホストあたり日次ログ量は 0 より大きい必要があります', 'Los logs diarios por host deben ser > 0'),
    '主机数量必须 ≥ 1' => _t('主机数量必须 ≥ 1', '主機數量必須 ≥ 1', 'Host count must be ≥ 1', 'ホスト数は 1 以上', 'Los hosts deben ser ≥ 1'),
    '压缩比必须 ≥ 1' => _t('压缩比必须 ≥ 1', '壓縮比必須 ≥ 1', 'Compression ratio must be ≥ 1', '圧縮率は 1 以上', 'La compresión debe ser ≥ 1'),
    '存储副本数必须 ≥ 1' => _t('存储副本数必须 ≥ 1', '儲存副本數必須 ≥ 1', 'Replica count must be ≥ 1', 'レプリカ数は 1 以上', 'Las réplicas deben ser ≥ 1'),
    '索引与元数据开销需在 0-200% 之间' => _t('索引与元数据开销需在 0-200% 之间', '索引與中繼資料開銷需在 0-200% 之間', 'Index/metadata overhead must be 0–200%', 'インデックス・メタデータのオーバーヘッドは 0〜200%', 'La sobrecarga debe estar entre 0–200%'),
    '日志保留天数必须 ≥ 1' => _t('日志保留天数必须 ≥ 1', '日誌保留天數必須 ≥ 1', 'Retention must be ≥ 1 day', '保持日数は 1 日以上', 'La retención debe ser ≥ 1 día'),
    '单节点磁盘容量必须大于 0' => _t('单节点磁盘容量必须大于 0', '單節點磁碟容量必須大於 0', 'Disk capacity per node must be > 0', 'ノードあたりディスク容量は 0 より大きい必要があります', 'La capacidad de disco por nodo debe ser > 0'),
    '单节点磁盘数必须 ≥ 1' => _t('单节点磁盘数必须 ≥ 1', '單節點磁碟數必須 ≥ 1', 'Disk count per node must be ≥ 1', 'ノードあたりディスク数は 1 以上', 'Los discos por nodo deben ser ≥ 1'),
    '水位上限需在 1-100% 之间' => _t('水位上限需在 1-100% 之间', '水位上限需在 1-100% 之間', 'Watermark must be 1–100%', '使用率上限は 1〜100%', 'El límite de ocupación debe ser 1–100%'),
    'ES 单分片目标大小必须大于 0' => _t('ES 单分片目标大小必须大于 0', 'ES 單分片目標大小必須大於 0', 'ES target shard size must be > 0', 'ES シャード目標サイズは 0 より大きい必要があります', 'El tamaño objetivo del shard ES debe ser > 0'),
    '本机保留天数必须 ≥ 1' => _t('本机保留天数必须 ≥ 1', '本機保留天數必須 ≥ 1', 'Local retention must be ≥ 1 day', 'ローカル保持日数は 1 日以上', 'La retención local debe ser ≥ 1 día'),
    '单文件轮转阈值必须 ≥ 1' => _t('单文件轮转阈值必须 ≥ 1', '單檔輪轉閾值必須 ≥ 1', 'Rotation threshold must be ≥ 1 MB', 'ローテーションしきい値は 1 MB 以上', 'El umbral de rotación debe ser ≥ 1 MB'),
    _ => zh,
  };
  String get resultTitle => _t('保留与存储结果', '保留與儲存結果', 'Retention & storage result', '保持と保存の結果', 'Resultado de retención y almacenamiento');
  String retentionNeed(int d) => _t(
    '保留 $d 天日志的压缩后存储需求',
    '保留 $d 天日誌的壓縮後儲存需求',
    'Compressed storage needed for $d-day retention',
    '$d 日保持に必要な圧縮後ストレージ',
    'Almacenamiento comprimido para retención de $d días',
  );
  String rawSummary(String raw, String ratio, int rep, String oh) => _t(
    '原始日志总量 $raw · 综合缩减比约 $ratio :1（含 $rep 份副本与 $oh% 开销）',
    '原始日誌總量 $raw · 綜合縮減比約 $ratio :1（含 $rep 份副本與 $oh% 開銷）',
    'Total raw logs $raw · effective ratio ≈ $ratio:1 (with $rep replicas and $oh% overhead)',
    '元ログ合計 $raw・総合縮小率 約 $ratio:1（$rep レプリカ、オーバーヘッド $oh% 込み）',
    'Logs brutos totales $raw · relación efectiva ≈ $ratio:1 (con $rep réplicas y $oh% de sobrecarga)',
  );
  String get detailsTitle => _t('估算明细', '估算明細', 'Estimate details', '見積もり明細', 'Detalles de la estimación');
  String get dailyRaw => _t('日均原始日志量', '日均原始日誌量', 'Daily raw logs', '日次元ログ量', 'Logs brutos diarios');
  String get perDay => _t('/ 天', '/ 天', '/ day', '/ 日', '/ día');
  String get dailyStored => _t('日均压缩后存储', '日均壓縮後儲存', 'Daily compressed storage', '日次圧縮後ストレージ', 'Almacenamiento comprimido diario');
  String get avgWrite => _t('平均写入速率（原始）', '平均寫入速率（原始）', 'Average write rate (raw)', '平均書き込み速度（元）', 'Tasa de escritura media (bruta)');
  String get monthly => _t('月增存储', '月增儲存', 'Monthly storage growth', '月間ストレージ増加', 'Crecimiento mensual');
  String get minNodes => _t('建议数据节点数', '建議資料節點數', 'Recommended data nodes', '推奨データノード数', 'Nodos de datos recomendados');
  String countUnit(String v) => _t('$v 个', '$v 個', v, '$v 個', v);
  String get esShardsDay => _t('ES 每日主分片', 'ES 每日主分片', 'ES primary shards per day', 'ES 1 日のプライマリシャード', 'Shards primarios ES por día');
  String get esShardsTotal => _t('保留期主分片总数', '保留期主分片總數', 'Primary shards over retention', '保持期間のプライマリシャード合計', 'Shards primarios en retención');
  String get shardsWithReplicas => _t('单节点分片数（含副本）', '單節點分片數（含副本）', 'Shards (incl. replicas)', 'シャード数（レプリカ込み）', 'Shards (con réplicas)');
  String get clusterTitle => _t('集群容量规划', '叢集容量規劃', 'Cluster capacity planning', 'クラスタ容量計画', 'Planificación de capacidad del clúster');
  String clusterText({
    required String bare,
    required String w,
    required String eff,
    required int min,
    required String cb,
    required String ce,
    required String u,
  }) => _t(
    '单节点裸容量 $bare TB（水位上限 $w% → 有效 $eff TB）， 至少需要 $min 个数据节点；集群总裸容量 $cb TB，有效容量 $ce TB，预计占用 $u%。',
    '單節點裸容量 $bare TB（水位上限 $w% → 有效 $eff TB）， 至少需要 $min 個資料節點；叢集總裸容量 $cb TB，有效容量 $ce TB，預計佔用 $u%。',
    'Raw capacity per node $bare TB (watermark $w% → $eff TB usable); at least $min data nodes. Cluster raw $cb TB, usable $ce TB, projected usage $u%.',
    'ノードあたり実容量 $bare TB（上限 $w% → 有効 $eff TB）、最低 $min データノード。クラスタ実容量 $cb TB、有効 $ce TB、予想使用率 $u%。',
    'Capacidad bruta por nodo $bare TB (límite $w% → $eff TB útiles); al menos $min nodos de datos. Clúster bruto $cb TB, útil $ce TB, uso previsto $u%.',
  );
  String get esTitle => _t('ES / Loki 容量建议', 'ES / Loki 容量建議', 'ES / Loki capacity advice', 'ES / Loki 容量の指針', 'Recomendaciones de capacidad ES / Loki');
  String esText({
    required int sd,
    required String avg,
    required String target,
    required int rep,
    required int total,
    required int hours,
  }) => _t(
    'ES 按天索引每日 $sd 个主分片，平均分片约 $avg GB（目标 $target GB），副本 $rep 份，保留期总分片约 $total 个。 Loki 按 $rep 份副本估算，retention_period 设为 ${hours}h，索引通常小于日志块的 1%。',
    'ES 按天索引每日 $sd 個主分片，平均分片約 $avg GB（目標 $target GB），副本 $rep 份，保留期總分片約 $total 個。 Loki 按 $rep 份副本估算，retention_period 設為 ${hours}h，索引通常小於日誌塊的 1%。',
    'Daily ES index: $sd primary shards/day, avg shard ≈ $avg GB (target $target GB), $rep replicas, ~$total shards over retention. Loki assumes $rep replicas with retention_period ${hours}h; indexes are usually <1% of log blocks.',
    'ES の日次インデックスは 1 日 $sd プライマリシャード、平均約 $avg GB（目標 $target GB）、レプリカ $rep、保持期間合計約 $total シャード。Loki は $rep レプリカで retention_period を ${hours}h に設定（インデックスは通常ログブロックの 1% 未満）。',
    'Índice ES diario: $sd shards primarios/día, shard medio ≈ $avg GB (objetivo $target GB), $rep réplicas, ~$total shards en retención. Loki con $rep réplicas y retention_period ${hours}h; los índices suelen ser <1% de los bloques.',
  );
  String get logrotateTitle => _t('本机 logrotate 评估', '本機 logrotate 評估', 'Local logrotate estimate', 'ローカル logrotate 評価', 'Estimación de logrotate local');
  String logrotateText({
    required String per,
    required String size,
    required int times,
    required int days,
    required int files,
    required String disk,
  }) => _t(
    '单机 $per GB/天，单文件阈值 $size MB，约每天轮转 $times 次；保留 $days 天需 rotate $files 份。 单机当前日志 + 压缩轮转约占用 $disk 磁盘。',
    '單機 $per GB/天，單檔閾值 $size MB，約每天輪轉 $times 次；保留 $days 天需 rotate $files 份。 單機目前日誌 + 壓縮輪轉約佔用 $disk 磁碟。',
    '$per GB/day per host with $size MB threshold rotates ~$times×/day; $days-day retention needs rotate $files. Active + compressed rotated logs use ~$disk per host.',
    '1 台あたり $per GB/日、しきい値 $size MB で 1 日約 $times 回ローテーション、$days 日保持で rotate $files。現行ログ＋圧縮ローテーションで約 $disk を使用。',
    '$per GB/día por host con umbral $size MB rota ~$times×/día; retención de $days días requiere rotate $files. Logs activos + comprimidos usan ~$disk por host.',
  );
  String get retentionTitle => _t('保留与归档提示', '保留與歸檔提示', 'Retention & archive tips', '保持とアーカイブのヒント', 'Consejos de retención y archivo');
  String retentionText(int d, String s) => _t(
    '保留 $d 天约需 $s；建议在容量规划上额外预留 20% 缓冲应对日志突增、合并与快照。 重要日志可定期归档到对象存储，冷数据降副本或改用低频存储以降低成本。',
    '保留 $d 天約需 $s；建議在容量規劃上額外預留 20% 緩衝應對日誌突增、合併與快照。 重要日誌可定期歸檔到物件儲存，冷資料降副本或改用低頻儲存以降低成本。',
    '$d-day retention needs ~$s; reserve an extra 20% buffer for spikes, merges and snapshots. Archive important logs to object storage and reduce replicas or use cold storage for older data.',
    '$d 日保持には約 $s が必要です。急増・マージ・スナップショット向けに 20% の余裕を追加推奨。重要ログは定期的にオブジェクトストレージへアーカイブし、古いデータはレプリカ削減や低頻度ストレージでコストを下げます。',
    'La retención de $d días necesita ~$s; reserve un 20% adicional para picos, fusiones y snapshots. Archive logs importantes en almacenamiento de objetos y reduzca réplicas o use almacenamiento frío.',
  );
  String get riskTitle => _t('风险与优化建议', '風險與最佳化建議', 'Risks & optimization', 'リスクと最適化', 'Riesgos y optimización');
  String get riskLevel => _t('风险等级', '風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo');
  String get noRisks => _t('未发现明显风险。', '未發現明顯風險。', 'No obvious risks.', '明確なリスクはありません。', 'Sin riesgos evidentes.');
  String riskLabel(RiskLevel l) => switch (l) {
    RiskLevel.high => _t('高', '高', 'High', '高', 'Alto'),
    RiskLevel.medium => _t('中', '中', 'Medium', '中', 'Medio'),
    RiskLevel.low => _t('低', '低', 'Low', '低', 'Bajo'),
  };
  String riskText(String zh) => switch (zh) {
    '日均单副本存储量小于单分片目标的一半，按天建索引会产生偏小分片；建议使用 ILM rollover 按大小滚动，或改为每周索引' => _t(
      '日均单副本存储量小于单分片目标的一半，按天建索引会产生偏小分片；建议使用 ILM rollover 按大小滚动，或改为每周索引',
      '日均單副本儲存量小於單分片目標的一半，按天建索引會產生偏小分片；建議使用 ILM rollover 按大小滾動，或改為每週索引',
      'Daily single-copy data is under half the shard target — daily indexes create tiny shards; use ILM rollover by size or weekly indexes',
      '1 日 1 レプリカのデータがシャード目標の半分未満です。日次インデックスでは小さすぎるため、ILM rollover のサイズ指定か週次インデックスを検討してください',
      'Los datos diarios por copia son menos de la mitad del objetivo: los índices diarios crean shards pequeños; use ILM rollover por tamaño o índices semanales',
    ),
    '日均单副本存储量超过单分片目标，按天建索引会产生多个分片；建议用 ILM rollover 控制分片大小，避免分片数量过多' => _t(
      '日均单副本存储量超过单分片目标，按天建索引会产生多个分片；建议用 ILM rollover 控制分片大小，避免分片数量过多',
      '日均單副本儲存量超過單分片目標，按天建索引會產生多個分片；建議用 ILM rollover 控制分片大小，避免分片數量過多',
      'Daily single-copy data exceeds the shard target — daily indexes create multiple shards; use ILM rollover to limit shard count',
      '1 日 1 レプリカのデータがシャード目標を超えています。日次インデックスでは複数シャードになるため、ILM rollover でサイズを制御してください',
      'Los datos diarios por copia superan el objetivo: los índices diarios crean varios shards; use ILM rollover para limitar su número',
    ),
    '副本数为 1：数据节点故障时可能丢失日志或导致索引不可用' => _t(
      '副本数为 1：数据节点故障时可能丢失日志或导致索引不可用',
      '副本數為 1：資料節點故障時可能遺失日誌或導致索引不可用',
      'Replica count is 1: a data node failure can lose logs or take indexes offline',
      'レプリカ数が 1 です。データノード障害時にログを失う、またはインデックスが利用不能になる恐れがあります',
      'Réplicas = 1: un fallo de nodo de datos puede perder logs o dejar índices no disponibles',
    ),
    '水位上限高于 90% 容易因磁盘写满导致索引只读或节点异常，建议保留至少 15% 余量' => _t(
      '水位上限高于 90% 容易因磁盘写满导致索引只读或节点异常，建议保留至少 15% 余量',
      '水位上限高於 90% 容易因磁碟寫滿導致索引唯讀或節點異常，建議保留至少 15% 余量',
      'Watermark above 90% risks read-only indexes or node issues when disks fill; keep at least 15% headroom',
      '使用率上限が 90% を超えると、ディスク満杯でインデックスが読み取り専用になったりノード異常が起こる恐れがあります。少なくとも 15% の余裕を確保してください',
      'Umbral > 90% puede dejar índices en solo lectura o causar fallos al llenarse el disco; mantenga al menos 15% libre',
    ),
    '压缩比低于 2：建议确认日志类型是否可压缩（如 JSON / 纯文本通常可达 4:1 以上）' => _t(
      '压缩比低于 2：建议确认日志类型是否可压缩（如 JSON / 纯文本通常可达 4:1 以上）',
      '壓縮比低於 2：建議確認日誌類型是否可壓縮（如 JSON / 純文字通常可達 4:1 以上）',
      'Compression ratio below 2: check whether logs compress well (JSON/plain text usually exceed 4:1)',
      '圧縮率が 2 未満です。ログ種別が圧縮可能か確認してください（JSON・プレーンテキストは通常 4:1 以上）',
      'Compresión < 2: compruebe si los logs comprimen bien (JSON/texto suele superar 4:1)',
    ),
    '保留天数超过 90 天：建议将冷数据归档到对象存储或降副本 / 改用低频存储以降低成本' => _t(
      '保留天数超过 90 天：建议将冷数据归档到对象存储或降副本 / 改用低频存储以降低成本',
      '保留天數超過 90 天：建議將冷資料歸檔到物件儲存或降副本 / 改用低頻儲存以降低成本',
      'Retention over 90 days: archive old data to object storage or reduce replicas/use cold storage to cut cost',
      '保持日数が 90 日を超えています。古いデータをオブジェクトストレージへアーカイブするか、レプリカ削減・低頻度ストレージでコストを下げてください',
      'Retención > 90 días: archive datos antiguos en almacenamiento de objetos o reduzca réplicas/use almacenamiento frío',
    ),
    '存储需求占用集群有效容量超过 80%，建议增加数据节点或缩短保留天数' => _t(
      '存储需求占用集群有效容量超过 80%，建议增加数据节点或缩短保留天数',
      '儲存需求佔用叢集有效容量超過 80%，建議增加資料節點或縮短保留天數',
      'Storage uses over 80% of usable cluster capacity — add data nodes or shorten retention',
      'ストレージ要件がクラスタ有効容量の 80% を超えています。データノード追加か保持日数の短縮を検討してください',
      'El almacenamiento usa más del 80% de la capacidad útil; añada nodos de datos o reduzca la retención',
    ),
    '存储需求占用集群有效容量超过 60%，请预留突增与合并缓冲' => _t(
      '存储需求占用集群有效容量超过 60%，请预留突增与合并缓冲',
      '儲存需求佔用叢集有效容量超過 60%，請預留突增與合併緩衝',
      'Storage uses over 60% of usable cluster capacity — keep headroom for spikes and merges',
      'ストレージ要件がクラスタ有効容量の 60% を超えています。急増とマージ用の余裕を確保してください',
      'El almacenamiento usa más del 60% de la capacidad útil; reserve margen para picos y fusiones',
    ),
    'logrotate 保留文件数较多（超过 100 份），请确认磁盘空间与 inode 足够' => _t(
      'logrotate 保留文件数较多（超过 100 份），请确认磁盘空间与 inode 足够',
      'logrotate 保留檔案數較多（超過 100 份），請確認磁碟空間與 inode 足夠',
      'logrotate keeps over 100 files — confirm disk space and inodes are sufficient',
      'logrotate の保持ファイル数が 100 を超えています。ディスク容量と inode が十分か確認してください',
      'logrotate conserva más de 100 archivos: confirme espacio en disco e inodos suficientes',
    ),
    '单机每天轮转次数超过 24 次，轮转过频可能影响性能，建议调大单文件轮转阈值' => _t(
      '单机每天轮转次数超过 24 次，轮转过频可能影响性能，建议调大单文件轮转阈值',
      '單機每天輪轉次數超過 24 次，輪轉過頻可能影響效能，建議調大單檔輪轉閾值',
      'More than 24 rotations per day may hurt performance — raise the rotation size threshold',
      '1 日のローテーション回数が 24 回を超えています。頻繁すぎると性能に影響するため、しきい値を上げてください',
      'Más de 24 rotaciones al día pueden afectar el rendimiento; aumente el umbral de tamaño',
    ),
    _ => zh,
  };
  String get configTitle => _t('配置建议模板', '設定建議範本', 'Recommended config templates', '設定テンプレート', 'Plantillas de configuración');
  String get copyConfig => _t('复制配置', '複製設定', 'Copy configs', '設定をコピー', 'Copiar configuraciones');
  String get configHint => _t(
    '按当前输入自动生成 ES ILM、本机 logrotate 与 Loki 保留配置，可按实际索引名与路径调整',
    '按目前輸入自動產生 ES ILM、本機 logrotate 與 Loki 保留設定，可按實際索引名稱與路徑調整',
    'ES ILM, local logrotate and Loki retention configs generated from current inputs — adjust index names and paths as needed',
    '入力値から ES ILM、ローカル logrotate、Loki 保持設定を生成します。インデックス名やパスは実環境に合わせて調整してください',
    'Configuraciones ES ILM, logrotate local y retención Loki generadas con los valores actuales; ajuste índices y rutas',
  );
  String get ilmTitle => _t('Elasticsearch ILM 策略', 'Elasticsearch ILM 策略', 'Elasticsearch ILM policy', 'Elasticsearch ILM ポリシー', 'Política Elasticsearch ILM');
  String get copy => _t('复制', '複製', 'Copy', 'コピー', 'Copiar');
  String get logrotateConfigTitle => _t('本机 logrotate 配置（/etc/logrotate.d/app）', '本機 logrotate 設定（/etc/logrotate.d/app）', 'Local logrotate config (/etc/logrotate.d/app)', 'ローカル logrotate 設定（/etc/logrotate.d/app）', 'Configuración logrotate local (/etc/logrotate.d/app)');
  String get lokiTitle => _t('Loki 保留配置', 'Loki 保留設定', 'Loki retention config', 'Loki 保持設定', 'Configuración de retención Loki');
  String get copied => _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');
  String get referenceTitle => _t('规划参数参考', '規劃參數參考', 'Planning reference', '計画パラメータ参考', 'Referencia de parámetros');
  String get refItem => _t('项目', '項目', 'Item', '項目', 'Elemento');
  String get refAdvice => _t('建议值', '建議值', 'Recommendation', '推奨値', 'Recomendación');
  String get refNote => _t('说明', '說明', 'Notes', '説明', 'Notas');
  List<(String, String, String)> get referenceRows => <(String, String, String)>[
    (
      _t('压缩比参考', '壓縮比參考', 'Compression ratio reference', '圧縮率の目安', 'Referencia de compresión'),
      _t('纯文本 4–6 : 1；JSON 3–5 : 1；已压缩 / 二进制 1–1.5 : 1', '純文字 4–6 : 1；JSON 3–5 : 1；已壓縮 / 二進位 1–1.5 : 1', 'Plain text 4–6:1; JSON 3–5:1; pre-compressed/binary 1–1.5:1', 'プレーンテキスト 4〜6:1、JSON 3〜5:1、圧縮済み/バイナリ 1〜1.5:1', 'Texto plano 4–6:1; JSON 3–5:1; precomprimido/binario 1–1.5:1'),
      _t('请以实际日志样本实测为准；已压缩或加密过的日志几乎不可再压缩', '請以實際日誌樣本實測為準；已壓縮或加密過的日誌幾乎不可再壓縮', 'Measure with real log samples; pre-compressed or encrypted logs barely compress', '実際のログで実測してください。圧縮済み・暗号化済みログはほとんど圧縮できません', 'Mídalo con logs reales; los logs precomprimidos o cifrados apenas comprimen'),
    ),
    (
      _t('存储副本数', '儲存副本數', 'Storage replicas', '保存レプリカ数', 'Réplicas de almacenamiento'),
      _t('ES 生产至少 1 副本（共 2 份）；Loki 建议 2–3 份', 'ES 生產至少 1 副本（共 2 份）；Loki 建議 2–3 份', 'ES production: at least 1 replica (2 copies); Loki: 2–3 copies', 'ES 本番は最低 1 レプリカ（計 2 份）、Loki は 2〜3 份を推奨', 'ES producción: al menos 1 réplica (2 copias); Loki: 2–3 copias'),
      _t('副本数直接决定存储需求，单副本环境故障会丢失日志', '副本數直接決定儲存需求，單副本環境故障會遺失日誌', 'Replicas directly drive storage; a failure with 1 copy loses logs', 'レプリカ数は保存容量に直結し、1 份環境では障害時にログを失います', 'Las réplicas definen el almacenamiento; con 1 copia un fallo pierde logs'),
    ),
    (
      _t('索引与元数据开销', '索引與中繼資料開銷', 'Index & metadata overhead', 'インデックス・メタデータ', 'Sobrecarga de índice y metadatos'),
      _t('5%–15%（默认 10%）', '5%–15%（預設 10%）', '5–15% (default 10%)', '5〜15%（既定 10%）', '5–15% (10% por defecto)'),
      _t('包含倒排索引、doc_values、段合并临时空间与元数据', '包含倒排索引、doc_values、段合併暫存空間與中繼資料', 'Includes inverted index, doc_values, merge scratch space and metadata', '転置インデックス、doc_values、セグメントマージの一時領域、メタデータを含みます', 'Incluye índice invertido, doc_values, espacio temporal de fusión y metadatos'),
    ),
    (
      _t('磁盘水位上限', '磁碟水位上限', 'Disk watermark limit', 'ディスク使用率上限', 'Límite de ocupación de disco'),
      _t('80%–85%', '80%–85%', '80–85%', '80〜85%', '80–85%'),
      _t('ES 默认 high watermark 90%，超过后分片不再分配；磁盘满会导致写入失败或索引只读', 'ES 預設 high watermark 90%，超過後分片不再分配；磁碟滿會導致寫入失敗或索引唯讀', 'ES defaults to a 90% high watermark; beyond it shards stop allocating, and a full disk makes indexes read-only', 'ES の既定 high watermark は 90% で、超えるとシャード割り当てが停止します。ディスク満杯で書き込み失敗やインデックス読み取り専用になります', 'ES usa high watermark 90%; al superarlo no se asignan shards, y un disco lleno deja índices en solo lectura'),
    ),
    (
      _t('ES 单分片目标大小', 'ES 單分片目標大小', 'ES target shard size', 'ES シャード目標サイズ', 'Tamaño objetivo del shard ES'),
      _t('20–50 GB（常用 30 GB）', '20–50 GB（常用 30 GB）', '20–50 GB (30 GB typical)', '20〜50 GB（よく使うのは 30 GB）', '20–50 GB (30 GB habitual)'),
      _t('按天索引单分片过小会浪费资源，建议用 ILM rollover 按大小滚动', '按天索引單分片過小會浪費資源，建議用 ILM rollover 按大小滾動', 'Small daily shards waste resources; use ILM rollover by size', '日次インデックスのシャードが小さすぎると資源の無駄です。サイズ基準の ILM rollover を使ってください', 'Shards diarios pequeños desaprovechan recursos; use ILM rollover por tamaño'),
    ),
    (
      _t('容量缓冲', '容量緩衝', 'Capacity buffer', '容量の余裕', 'Margen de capacidad'),
      _t('额外预留 20%', '額外預留 20%', 'Reserve an extra 20%', '追加で 20% を確保', 'Reservar un 20% adicional'),
      _t('用于应对日志突增、段合并临时空间与快照 / 副本恢复', '用於應對日誌突增、段合併暫存空間與快照 / 副本恢復', 'Covers log spikes, segment merge scratch space and snapshot/replica recovery', 'ログ急増、セグメントマージの一時領域、スナップショット/レプリカ復旧に備えます', 'Cubre picos de logs, fusión de segmentos y recuperación de snapshots/réplicas'),
    ),
    (
      _t('冷数据归档', '冷資料歸檔', 'Cold data archiving', 'コールドデータのアーカイブ', 'Archivo de datos fríos'),
      _t('超过 30–90 天转对象存储', '超過 30–90 天轉物件儲存', 'Move beyond 30–90 days to object storage', '30〜90 日を超えたらオブジェクトストレージへ', 'Más de 30–90 días a almacenamiento de objetos'),
      _t('归档到对象存储或低频存储，降低热节点磁盘与副本成本', '歸檔到物件儲存或低頻儲存，降低熱節點磁碟與副本成本', 'Archive to object or infrequent-access storage to cut hot-node disk and replica costs', 'オブジェクトストレージや低頻度アクセス層へ移し、ホットノードのディスク・レプリカコストを下げます', 'Archive en objetos o acceso infrecuente para reducir disco y réplicas de nodos calientes'),
    ),
    (
      _t('本机 logrotate', '本機 logrotate', 'Local logrotate', 'ローカル logrotate', 'logrotate local'),
      _t('按天或按大小（100 MB–1 GB）轮转，保留 7–30 份', '按天或按大小（100 MB–1 GB）輪轉，保留 7–30 份', 'Rotate daily or by size (100 MB–1 GB), keep 7–30 copies', '日次またはサイズ（100 MB〜1 GB）でローテーションし、7〜30 份保持', 'Rotar por día o tamaño (100 MB–1 GB), conservar 7–30 copias'),
      _t('copytruncate 适用于不重开日志文件的进程；若应用支持信号重开，优先用 create + postrotate', 'copytruncate 適用於不重開日誌檔的行程；若應用支援訊號重開，優先使用 create + postrotate', 'copytruncate suits processes that do not reopen logs; prefer create + postrotate when the app supports signal reopen', 'copytruncate はログを開き直さないプロセス向け。シグナルで再オープンできる場合は create + postrotate を推奨', 'copytruncate sirve para procesos que no reabren logs; prefer use create + postrotate si la app admite señal de reapertura'),
    ),
  ];
}

LogCapacityStrings get logS => LogCapacityStrings.of(appLanguage);
