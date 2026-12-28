import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';

class DiskIopsStrings {
  const DiskIopsStrings(this.language);

  final AppLanguage language;

  static DiskIopsStrings of(AppLanguage language) => DiskIopsStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '按磁盘类型、RAID 级别与读写比例，估算随机 IOPS、顺序带宽、写惩罚与阵列重建时间',
    '依磁碟類型、RAID 級別與讀寫比例，估算隨機 IOPS、順序頻寬、寫入懲罰與陣列重建時間',
    'Estimate random IOPS, sequential bandwidth, write penalty and rebuild time from disk type, RAID level and read/write ratio',
    'ディスク種別・RAID レベル・読み書き比率から、ランダム IOPS、シーケンシャル帯域、書き込みペナルティ、再構築時間を推定',
    'Estima IOPS aleatorios, ancho de banda secuencial, penalización de escritura y tiempo de reconstrucción según disco, RAID y proporción lectura/escritura',
  );
  String get diskTypeTitle => _t(
    '磁盘类型（单盘性能基线）',
    '磁碟類型（單碟效能基準）',
    'Disk type (single-disk baseline)',
    'ディスク種別（単機ベースライン）',
    'Tipo de disco (línea base por disco)',
  );
  String get diskHierarchy => _t(
    '基线参考：随机 {iops} IOPS · 顺序 {seq} MB/s · 平均延迟 {lat}',
    '基準參考：隨機 {iops} IOPS · 順序 {seq} MB/s · 平均延遲 {lat}',
    'Baseline: random {iops} IOPS · sequential {seq} MB/s · avg latency {lat}',
    'ベースライン：ランダム {iops} IOPS · シーケンシャル {seq} MB/s · 平均遅延 {lat}',
    'Línea base: {iops} IOPS aleatorios · {seq} MB/s secuencial · latencia media {lat}',
  );
  String baselineText(String iops, String seq, String lat) => diskHierarchy
      .replaceAll('{iops}', iops)
      .replaceAll('{seq}', seq)
      .replaceAll('{lat}', lat);
  String get presetsTitle => _t(
    '常用阵列配置',
    '常用陣列設定',
    'Common array configurations',
    '一般的なアレイ構成',
    'Configuraciones comunes',
  );
  String get paramsTitle => _t(
    '阵列参数',
    '陣列參數',
    'Array parameters',
    'アレイパラメータ',
    'Parámetros del array',
  );
  String get raidLevel => _t(
    'RAID 级别',
    'RAID 級別',
    'RAID level',
    'RAID レベル',
    'Nivel RAID',
  );
  String get disks => _t(
    '阵列磁盘数（块）',
    '陣列磁碟數（顆）',
    'Array disks',
    'アレイのディスク数（台）',
    'Discos del array',
  );
  String get groupSize => _t(
    '每组磁盘数',
    '每組磁碟數',
    'Disks per group',
    'グループあたりのディスク数',
    'Discos por grupo',
  );
  String get capGb => _t('单盘容量', '單碟容量', 'Disk capacity', 'ディスク容量', 'Capacidad del disco');
  String get diskIops => _t(
    '单盘随机 IOPS（4K）',
    '單碟隨機 IOPS（4K）',
    'Disk random IOPS (4K)',
    'ディスクのランダム IOPS（4K）',
    'IOPS aleatorios por disco (4K)',
  );
  String get diskSeq => _t(
    '单盘顺序带宽（MB/s）',
    '單碟順序頻寬（MB/s）',
    'Disk sequential bandwidth (MB/s)',
    'ディスクのシーケンシャル帯域（MB/s）',
    'Ancho de banda secuencial (MB/s)',
  );
  String get diskLatency => _t(
    '单盘平均延迟（ms）',
    '單碟平均延遲（ms）',
    'Disk average latency (ms)',
    'ディスク平均遅延（ms）',
    'Latencia media del disco (ms)',
  );
  String get rebuildMbps => _t(
    '重建速度（MB/s）',
    '重建速度（MB/s）',
    'Rebuild speed (MB/s)',
    '再構築速度（MB/s）',
    'Velocidad de reconstrucción (MB/s)',
  );
  String get readPct => _t('读比例（%）', '讀取比例（%）', 'Read ratio (%)', '読み取り比率（%）', 'Proporción de lectura (%)');
  String readPresetLabel(int pct) => switch (pct) {
    100 => _t('纯读', '純讀', 'Read only', '読み取りのみ', 'Solo lectura'),
    70 => _t('70% 读', '70% 讀', '70% read', '70% 読み取り', '70% lectura'),
    50 => _t('50% 读', '50% 讀', '50% read', '50% 読み取り', '50% lectura'),
    30 => _t('30% 读', '30% 讀', '30% read', '30% 読み取り', '30% lectura'),
    _ => _t('纯写', '純寫', 'Write only', '書き込みのみ', 'Solo escritura'),
  };
  String get errorsTitle => _t('参数有误', '參數有誤', 'Invalid parameters', 'パラメータが不正です', 'Parámetros no válidos');
  String errorText(String zh) => switch (zh) {
    'RAID 级别不正确' => _t('RAID 级别不正确', 'RAID 級別不正確', 'Invalid RAID level', 'RAID レベルが不正です', 'Nivel RAID no válido'),
    '阵列磁盘数必须大于 0' => _t('阵列磁盘数必须大于 0', '陣列磁碟數必須大於 0', 'Array disk count must be greater than 0', 'アレイのディスク数は 0 より大きい必要があります', 'El número de discos debe ser > 0'),
    'RAID10 要求偶数块磁盘' => _t('RAID10 要求偶数块磁盘', 'RAID10 要求偶數顆磁碟', 'RAID10 requires an even disk count', 'RAID10 は偶数台のディスクが必要です', 'RAID10 requiere un número par de discos'),
    '单盘容量必须大于 0' => _t('单盘容量必须大于 0', '單碟容量必須大於 0', 'Disk capacity must be greater than 0', 'ディスク容量は 0 より大きい必要があります', 'La capacidad debe ser > 0'),
    '单盘随机 IOPS 必须大于 0' => _t('单盘随机 IOPS 必须大于 0', '單碟隨機 IOPS 必須大於 0', 'Disk random IOPS must be greater than 0', 'ランダム IOPS は 0 より大きい必要があります', 'Los IOPS aleatorios deben ser > 0'),
    '单盘顺序带宽必须大于 0' => _t('单盘顺序带宽必须大于 0', '單碟順序頻寬必須大於 0', 'Disk sequential bandwidth must be greater than 0', 'シーケンシャル帯域は 0 より大きい必要があります', 'El ancho de banda secuencial debe ser > 0'),
    '单盘平均延迟必须大于 0' => _t('单盘平均延迟必须大于 0', '單碟平均延遲必須大於 0', 'Disk average latency must be greater than 0', '平均遅延は 0 より大きい必要があります', 'La latencia media debe ser > 0'),
    '重建速度必须大于 0' => _t('重建速度必须大于 0', '重建速度必須大於 0', 'Rebuild speed must be greater than 0', '再構築速度は 0 より大きい必要があります', 'La velocidad de reconstrucción debe ser > 0'),
    '读写比例需在 0-100% 之间' => _t('读写比例需在 0-100% 之间', '讀寫比例需在 0-100% 之間', 'Read ratio must be between 0 and 100%', '読み書き比率は 0〜100%', 'La proporción debe estar entre 0 y 100%'),
    '读比例不能大于 100%' => _t('读比例不能大于 100%', '讀取比例不能大於 100%', 'Read ratio cannot exceed 100%', '読み取り比率は 100% を超えられません', 'La proporción de lectura no puede superar 100%'),
    _ => zh,
  };
  String errorDynamic(String zh, String level, int n) => switch (zh) {
    'minDisks' => _t(
      '$level 至少需要 $n 块磁盘',
      '$level 至少需要 $n 顆磁碟',
      '$level requires at least $n disks',
      '$level は最低 $n 台のディスクが必要です',
      '$level requiere al menos $n discos',
    ),
    'groupMin' => _t(
      '$level 每组至少需要 $n 块磁盘',
      '$level 每組至少需要 $n 顆磁碟',
      '$level requires at least $n disks per group',
      '$level は 1 グループに最低 $n 台のディスクが必要です',
      '$level requiere al menos $n discos por grupo',
    ),
    _ => _t(
      '每组磁盘数不能大于阵列磁盘数',
      '每組磁碟數不能大於陣列磁碟數',
      'Disks per group cannot exceed array disk count',
      'グループあたりのディスク数はアレイのディスク数を超えられません',
      'Los discos por grupo no pueden superar el total del array',
    ),
  };

  String translateError(String e) {
    final minMatch = RegExp(r'^(RAID\d+) 至少需要 (\d+) 块磁盘$').firstMatch(e);
    if (minMatch != null) {
      return errorDynamic('minDisks', minMatch.group(1)!, int.parse(minMatch.group(2)!));
    }
    final grpMatch = RegExp(r'^(RAID\d+) 每组至少需要 (\d+) 块磁盘$').firstMatch(e);
    if (grpMatch != null) {
      return errorDynamic('groupMin', grpMatch.group(1)!, int.parse(grpMatch.group(2)!));
    }
    if (e == '每组磁盘数不能大于阵列磁盘数') return errorDynamic('groupMax', '', 0);
    return errorText(e);
  }
  String get resultTitle => _t('估算结果', '估算結果', 'Estimate', '推定結果', 'Estimación');
  String mixedHeadline(String lv, String r, String w) => _t(
    '$lv 混合负载随机 IOPS（$r% 读 / $w% 写）',
    '$lv 混合負載隨機 IOPS（$r% 讀 / $w% 寫）',
    '$lv mixed workload random IOPS ($r% read / $w% write)',
    '$lv 混在負荷ランダム IOPS（$r% 読み / $w% 書き）',
    '$lv IOPS aleatorios mixtos ($r% lectura / $w% escritura)',
  );
  String mixedSub(String r4, String seq) => _t(
    '4K 随机吞吐约 $r4 MB/s · 顺序混合吞吐约 $seq MB/s',
    '4K 隨機吞吐約 $r4 MB/s · 順序混合吞吐約 $seq MB/s',
    '4K random throughput ≈ $r4 MB/s · mixed sequential ≈ $seq MB/s',
    '4K ランダムスループット約 $r4 MB/s · 混在シーケンシャル約 $seq MB/s',
    'Rendimiento aleatorio 4K ≈ $r4 MB/s · secuencial mixto ≈ $seq MB/s',
  );
  String get maxReadIops => _t('最大随机读 IOPS', '最大隨機讀 IOPS', 'Max random read IOPS', '最大ランダム読み取り IOPS', 'IOPS máx. lectura aleatoria');
  String get maxWriteIops => _t('最大随机写 IOPS', '最大隨機寫 IOPS', 'Max random write IOPS', '最大ランダム書き込み IOPS', 'IOPS máx. escritura aleatoria');
  String get seqRead => _t('顺序读带宽', '順序讀頻寬', 'Sequential read bandwidth', 'シーケンシャル読み取り帯域', 'Ancho de banda lectura secuencial');
  String get seqWrite => _t('顺序写带宽', '順序寫頻寬', 'Sequential write bandwidth', 'シーケンシャル書き込み帯域', 'Ancho de banda escritura secuencial');
  String get writePenalty => _t('写惩罚', '寫入懲罰', 'Write penalty', '書き込みペナルティ', 'Penalización de escritura');
  String get readParallel => _t('读并行度', '讀取並行度', 'Read parallelism', '読み取り並列度', 'Paralelismo de lectura');
  String get random4kLabel => _t('4K 随机吞吐', '4K 隨機吞吐', '4K random throughput', '4K ランダムスループット', 'Rendimiento aleatorio 4K');
  String get rebuildTime => _t('阵列重建时间', '陣列重建時間', 'Array rebuild time', 'アレイ再構築時間', 'Tiempo de reconstrucción');
  String get latencyTitle => _t('延迟与重建估算', '延遲與重建估算', 'Latency & rebuild estimate', '遅延と再構築の推定', 'Estimación de latencia y reconstrucción');
  String latencyText(String rl, String wl, String rb, String cap, String speed) => _t(
    '随机读约 $rl，随机写约 $wl（含读改写惩罚）；单盘重建约 $rb（$cap @ $speed MB/s）。',
    '隨機讀約 $rl，隨機寫約 $wl（含讀改寫懲罰）；單碟重建約 $rb（$cap @ $speed MB/s）。',
    'Random read ≈ $rl, random write ≈ $wl (incl. RMW penalty); single-disk rebuild ≈ $rb ($cap @ $speed MB/s).',
    'ランダム読み取り約 $rl、書き込み約 $wl（RMW ペナルティ込み）。単機再構築約 $rb（$cap @ $speed MB/s）。',
    'Lectura aleatoria ≈ $rl, escritura ≈ $wl (con penalización RMW); reconstrucción ≈ $rb ($cap @ $speed MB/s).',
  );
  String layoutText(String d, String p, String s, String u, String scene) => _t(
    '阵列结构：数据盘 $d 块 · 校验盘 $p 块 · 热备/未用盘 $s 块（不参与性能计算）；可用容量约 $u；适用于 $scene。',
    '陣列結構：資料碟 $d 顆 · 校驗碟 $p 顆 · 熱備/未用碟 $s 顆（不參與效能計算）；可用容量約 $u；適用於 $scene。',
    'Layout: $d data + $p parity + $s spare/unused (not counted); usable capacity ≈ $u; suitable for $scene.',
    '構成：データ $d 台・パリティ $p 台・スペア/未使用 $s 台（性能計算外）。利用可能容量約 $u。用途：$scene。',
    'Diseño: $d datos + $p paridad + $s repuesto/sin uso (no cuentan); capacidad útil ≈ $u; adecuado para $scene.',
  );
  String get baselineTitle => _t('磁盘类型基线参考', '磁碟類型基準參考', 'Disk type baseline reference', 'ディスク種別ベースライン', 'Referencia de tipos de disco');
  String get colType => _t('类型', '類型', 'Type', '種類', 'Tipo');
  String get colIops => _t('随机 IOPS（4K）', '隨機 IOPS（4K）', 'Random IOPS (4K)', 'ランダム IOPS（4K）', 'IOPS aleatorios (4K)');
  String get colSeq => _t('顺序带宽', '順序頻寬', 'Sequential bandwidth', 'シーケンシャル帯域', 'Ancho de banda secuencial');
  String get colLatency => _t('平均延迟', '平均延遲', 'Avg latency', '平均遅延', 'Latencia media');
  String get colScene => _t('典型场景', '典型情境', 'Typical use', '典型的な用途', 'Uso típico');
  String get current => _t('当前', '目前', 'Current', '現在', 'Actual');
  String get tableNote => _t(
    '表中为常见典型参考值，厂商标称与实测会因型号、队列深度、负载模型不同而有较大差异，可在输入区按实际硬盘参数修改。',
    '表中為常見典型參考值，廠商標稱與實測會因型號、佇列深度、負載模型不同而有較大差異，可在輸入區按實際硬碟參數修改。',
    'Values are typical references; vendor specs and measurements vary by model, queue depth and workload — override them with your disk parameters above.',
    '表は一般的な参考値です。メーカー公称値や実測は型番・キュー深度・負荷モデルで大きく異なるため、上の入力欄で実際の値を指定してください。',
    'Los valores son referencias típicas; las especificaciones y mediciones varían según modelo, profundidad de cola y carga; ajústelos arriba.',
  );
  String get notesTitle => _t('计算说明', '計算說明', 'Calculation notes', '計算の説明', 'Notas de cálculo');
  List<String> get notes => <String>[
    _t(
      '随机 IOPS 按 4 KB 小块随机读写估算：读 IOPS = 单盘随机 IOPS × 读并行度，写 IOPS = 单盘随机 IOPS × 有效写并行度，已计入 RAID 写惩罚（RAID0 1×、RAID1/10 2×、RAID5/50 4×、RAID6/60 6×）。',
      '隨機 IOPS 按 4 KB 小區塊隨機讀寫估算：讀 IOPS = 單碟隨機 IOPS × 讀取並行度，寫 IOPS = 單碟隨機 IOPS × 有效寫入並行度，已計入 RAID 寫入懲罰（RAID0 1×、RAID1/10 2×、RAID5/50 4×、RAID6/60 6×）。',
      'Random IOPS uses 4 KB blocks: read IOPS = disk IOPS × read parallelism; write IOPS = disk IOPS × effective write parallelism with RAID write penalty (RAID0 1×, RAID1/10 2×, RAID5/50 4×, RAID6/60 6×).',
      'ランダム IOPS は 4 KB ブロック前提です。読み取り = ディスク IOPS × 読み取り並列度、書き込み = ディスク IOPS × 実効書き込み並列度 ÷ RAID 書き込みペナルティ（RAID0 1×、RAID1/10 2×、RAID5/50 4×、RAID6/60 6×）。',
      'IOPS aleatorios con bloques de 4 KB: lectura = IOPS × paralelismo de lectura; escritura = IOPS × paralelismo efectivo con penalización RAID (RAID0 1×, RAID1/10 2×, RAID5/50 4×, RAID6/60 6×).',
    ),
    _t(
      '混合负载 IOPS 按读写占比做调和平均：1 / (读占比 ÷ 读 IOPS + 写占比 ÷ 写 IOPS)，读写比例越接近 1:1，混合 IOPS 通常越低。',
      '混合負載 IOPS 按讀寫佔比做調和平均：1 / (讀佔比 ÷ 讀 IOPS + 寫佔比 ÷ 寫 IOPS)，讀寫比例越接近 1:1，混合 IOPS 通常越低。',
      'Mixed IOPS is a harmonic mean: 1 / (read share ÷ read IOPS + write share ÷ write IOPS); closer to 1:1 gives lower mixed IOPS.',
      '混在負荷の IOPS は調和平均です：1 / (読み割合 ÷ 読み IOPS + 書き割合 ÷ 書き IOPS)。比率が 1:1 に近いほど低くなります。',
      'IOPS mixtos es una media armónica: 1 / (cuota lectura ÷ IOPS lectura + cuota escritura ÷ IOPS escritura); cerca de 1:1 es menor.',
    ),
    _t(
      '顺序带宽按整条带读写估算，RAID5/6 的顺序写按有效数据盘并行计算，不再额外乘随机小写入的 4/6 倍写惩罚。',
      '順序頻寬按整條帶讀寫估算，RAID5/6 的順序寫入按有效資料碟並行計算，不再額外乘隨機小寫入的 4/6 倍寫入懲罰。',
      'Sequential bandwidth uses full-stripe I/O; RAID5/6 sequential writes use data-disk parallelism without the 4/6× small-write penalty.',
      'シーケンシャル帯域はフルストライプ I/O で計算し、RAID5/6 の書き込みはデータディスク並列度のみで、4/6 倍の小書き込みペナルティは掛けません。',
      'El ancho de banda secuencial usa E/S de franja completa; escrituras RAID5/6 usan paralelismo de discos de datos sin la penalización 4/6×.',
    ),
    _t(
      'RAID10 要求偶数块磁盘；RAID50/60 按完整分组计算，不足一组的磁盘不计入性能与容量，可移作热备盘。',
      'RAID10 要求偶數顆磁碟；RAID50/60 按完整分組計算，不足一組的磁碟不計入效能與容量，可移作熱備碟。',
      'RAID10 requires an even disk count; RAID50/60 compute only full groups, leftover disks add no performance/capacity and can be spares.',
      'RAID10 は偶数台が必要です。RAID50/60 は完全なグループのみ計算し、端数ディスクは性能・容量に含まれず、スペアとして使用できます。',
      'RAID10 requiere discos pares; RAID50/60 solo cuentan grupos completos; los discos sobrantes no aportan rendimiento ni capacidad y son repuesto.',
    ),
    _t(
      '重建时间 = 单盘容量 ÷ 有效重建速度，按十进制容量换算（1 TB = 1000 GB），且重建速度不超过单盘顺序带宽；未计入业务负载抢占 IO 导致的降速。',
      '重建時間 = 單碟容量 ÷ 有效重建速度，按十進位容量換算（1 TB = 1000 GB），且重建速度不超過單碟順序頻寬；未計入業務負載搶佔 IO 導致的降速。',
      'Rebuild time = disk capacity ÷ effective rebuild speed in decimal units (1 TB = 1000 GB), capped by disk sequential bandwidth; workload IO contention ignored.',
      '再構築時間 = ディスク容量 ÷ 実効再構築速度（10 進、1 TB = 1000 GB）。再構築速度はシーケンシャル帯域が上限です。業務負荷による低速化は含みません。',
      'Tiempo = capacidad ÷ velocidad efectiva en unidades decimales (1 TB = 1000 GB), limitado por el ancho de banda secuencial; no incluye la contención de E/S.',
    ),
    _t(
      '结果受控制器缓存、阵列卡队列深度、文件系统与网络瓶颈影响，仅用于方案选型与容量初筛，上线前建议用 fio 实测验证。',
      '結果受控制器快取、陣列卡佇列深度、檔案系統與網路瓶頸影響，僅用於方案選型與容量初篩，上線前建議用 fio 實測驗證。',
      'Results are affected by controller cache, queue depth, filesystem and network bottlenecks; use for sizing only and validate with fio before going live.',
      '結果はコントローラキャッシュ、キュー深度、ファイルシステム、ネットワークの影響を受けます。構成選定の目安とし、本番前に fio で実測してください。',
      'Los resultados dependen de caché del controlador, profundidad de cola, sistema de archivos y red; úselos para dimensionar y valide con fio antes de producción.',
    ),
  ];

  String diskScene(String zh) => switch (zh) {
    '大容量冷数据、备份归档、日志留存' => _t(
      '大容量冷数据、备份归档、日志留存',
      '大容量冷資料、備份歸檔、日誌留存',
      'High-capacity cold data, backup archives, log retention',
      '大容量のコールドデータ、バックアップ保管、ログ保持',
      'Datos fríos de gran capacidad, archivos de respaldo, retención de logs',
    ),
    '传统数据库、轻量虚拟化' => _t(
      '传统数据库、轻量虚拟化',
      '傳統資料庫、輕量虛擬化',
      'Legacy databases, light virtualization',
      '従来型データベース、軽量仮想化',
      'Bases legacy, virtualización ligera',
    ),
    '对延迟敏感的存量业务' => _t(
      '对延迟敏感的存量业务',
      '對延遲敏感的存量業務',
      'Latency-sensitive legacy workloads',
      '遅延に敏感な既存業務',
      'Cargas heredadas sensibles a latencia',
    ),
    '通用服务器系统盘、中小型数据库' => _t(
      '通用服务器系统盘、中小型数据库',
      '通用伺服器系統碟、中小型資料庫',
      'General server boot disks, small/medium databases',
      '汎用サーバーのシステムディスク、中小規模データベース',
      'Discos de sistema, bases pequeñas/medianas',
    ),
    '企业级数据库、高频交易、虚拟化' => _t(
      '企业级数据库、高频交易、虚拟化',
      '企業級資料庫、高頻交易、虛擬化',
      'Enterprise databases, high-frequency trading, virtualization',
      'エンタープライズ DB、高頻度取引、仮想化',
      'Bases empresariales, trading de alta frecuencia, virtualización',
    ),
    '高性能数据库、缓存层、AI 训练' => _t(
      '高性能数据库、缓存层、AI 训练',
      '高效能資料庫、快取層、AI 訓練',
      'High-performance databases, cache tiers, AI training',
      '高性能 DB、キャッシュ層、AI 学習',
      'Bases de alto rendimiento, caché, entrenamiento de IA',
    ),
    '读多写少的文件服务、备份存储' => _t(
      '读多写少的文件服务、备份存储',
      '讀多寫少的檔案服務、備份儲存',
      'Read-heavy file services, backup storage',
      '読み取り中心のファイルサービス、バックアップストレージ',
      'Servicios de archivos con más lecturas, almacenamiento de respaldo',
    ),
    '系统盘、小容量高可靠场景' => _t(
      '系统盘、小容量高可靠场景',
      '系統碟、小容量高可靠情境',
      'Boot disks, small high-reliability setups',
      'システムディスク、小容量で高信頼が必要な用途',
      'Discos de sistema, escenarios pequeños de alta fiabilidad',
    ),
    '大容量归档、对可靠性要求高的存储' => _t(
      '大容量归档、对可靠性要求高的存储',
      '大容量歸檔、對可靠性要求高的儲存',
      'Large archives, high-reliability storage',
      '大容量アーカイブ、高信頼ストレージ',
      'Archivos grandes, almacenamiento de alta fiabilidad',
    ),
    '数据库、虚拟化等读写均衡场景' => _t(
      '数据库、虚拟化等读写均衡场景',
      '資料庫、虛擬化等讀寫均衡情境',
      'Databases, virtualization and balanced workloads',
      'データベースや仮想化など読み書き均衡型',
      'Bases, virtualización y cargas equilibradas',
    ),
    '大容量且要求较高随机性能的场景' => _t(
      '大容量且要求较高随机性能的场景',
      '大容量且要求較高隨機效能的情境',
      'Large capacity with good random performance',
      '大容量でランダム性能も求められる用途',
      'Gran capacidad con buen rendimiento aleatorio',
    ),
    '超大容量、高可靠与较好性能兼顾' => _t(
      '超大容量、高可靠与较好性能兼顾',
      '超大容量、高可靠與較好效能兼顧',
      'Very large capacity balancing reliability and performance',
      '超大容量で高信頼と性能を両立',
      'Muy gran capacidad equilibrando fiabilidad y rendimiento',
    ),
    _ => zh,
  };

  String diskLabel(String key) => switch (key) {
    'hdd7200' => '7200 RPM HDD',
    'sas10k' => '10K SAS HDD',
    'sas15k' => '15K SAS HDD',
    'sataSsd' => 'SATA SSD',
    'sasSsd' => 'SAS SSD',
    _ => 'NVMe SSD (Gen4)',
  };

  String presetLabel(String key) => switch (key) {
    'hdd4-r5' => _t('4 盘 4TB HDD RAID5', '4 顆 4TB HDD RAID5', '4 × 4TB HDD RAID5', '4 台 4TB HDD RAID5', '4 × 4TB HDD RAID5'),
    'hdd8-r6' => _t('8 盘 8TB HDD RAID6', '8 顆 8TB HDD RAID6', '8 × 8TB HDD RAID6', '8 台 8TB HDD RAID6', '8 × 8TB HDD RAID6'),
    'hdd10-r50' => _t('10 盘 4TB HDD RAID50', '10 顆 4TB HDD RAID50', '10 × 4TB HDD RAID50', '10 台 4TB HDD RAID50', '10 × 4TB HDD RAID50'),
    'sas12-r10' => _t('12 盘 1.2TB SAS RAID10', '12 顆 1.2TB SAS RAID10', '12 × 1.2TB SAS RAID10', '12 台 1.2TB SAS RAID10', '12 × 1.2TB SAS RAID10'),
    'ssd6-r5' => _t('6 盘 1.92TB SATA SSD RAID5', '6 顆 1.92TB SATA SSD RAID5', '6 × 1.92TB SATA SSD RAID5', '6 台 1.92TB SATA SSD RAID5', '6 × 1.92TB SATA SSD RAID5'),
    _ => _t('8 盘 3.84TB NVMe RAID10', '8 顆 3.84TB NVMe RAID10', '8 × 3.84TB NVMe RAID10', '8 台 3.84TB NVMe RAID10', '8 × 3.84TB NVMe RAID10'),
  };

  String formatHoursLocalized(double h) {
    if (!h.isFinite) return '—';
    if (h >= 1) {
      final v = h.toStringAsFixed(1);
      return _t('$v 小时', '$v 小時', '${v}h', '$v 時間', '$v h');
    }
    final m = (h * 60).round();
    return _t('$m 分钟', '$m 分鐘', '$m min', '$m 分', '$m min');
  }
}

DiskIopsStrings get diskIopsS => DiskIopsStrings.of(appLanguage);
