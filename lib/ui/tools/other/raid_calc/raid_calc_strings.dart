import '../../../../l10n/app_language.dart';
import '../../../../l10n/app_i18n.dart';
import 'raid_core.dart';

class RaidCalcStrings {
  const RaidCalcStrings(this.language);

  final AppLanguage language;

  static RaidCalcStrings of(AppLanguage language) => RaidCalcStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '容量按硬盘厂商标称的十进制计算（1 TB = 1000 GB），并给出系统内按二进制显示的近似值（TiB）。RAID50/60 可指定每组盘数。',
    '容量按硬碟廠商標稱的十進位計算（1 TB = 1000 GB），並給出系統內按二進位顯示的近似值（TiB）。RAID50/60 可指定每組硬碟數。',
    'Capacity uses decimal disk labels (1 TB = 1000 GB) and shows the binary estimate (TiB) seen by the OS. RAID50/60 let you set disks per group.',
    '容量はディスク表記の 10 進（1 TB = 1000 GB）で計算し、OS 上の 2 進表示（TiB）の目安も表示します。RAID50/60 はグループあたりの台数を指定できます。',
    'La capacidad usa etiquetas decimales (1 TB = 1000 GB) y muestra la estimación binaria (TiB) que ve el sistema. RAID50/60 permiten fijar discos por grupo.',
  );
  String get inputTitle => _t(
    '阵列参数',
    '陣列參數',
    'Array parameters',
    'アレイパラメータ',
    'Parámetros del arreglo',
  );
  String get level =>
      _t('RAID 级别', 'RAID 等級', 'RAID level', 'RAID レベル', 'Nivel RAID');
  String get disks =>
      _t('硬盘总数 (块)', '硬碟總數 (顆)', 'Total disks', 'ディスク総数', 'Discos totales');
  String get capGb => _t(
    '单盘容量 (GB)',
    '單顆容量 (GB)',
    'Capacity per disk (GB)',
    '1 台あたり容量 (GB)',
    'Capacidad por disco (GB)',
  );
  String get spare => _t(
    '热备盘数 (块)',
    '熱備硬碟數 (顆)',
    'Hot spare disks',
    'ホットスペア台数',
    'Discos de repuesto',
  );
  String get groupSize =>
      _t('每组盘数', '每組硬碟數', 'Disks per group', 'グループあたり台数', 'Discos por grupo');
  String get groupSizeHint => _t(
    '仅 RAID50/60 生效，需 ≥ 3（RAID50）/ 4（RAID60），且至少 2 组',
    '僅 RAID50/60 生效，需 ≥ 3（RAID50）/ 4（RAID60），且至少 2 組',
    'Only for RAID50/60: ≥ 3 (RAID50) / 4 (RAID60), with at least 2 groups',
    'RAID50/60 のみ有効：3 以上（RAID50）/ 4 以上（RAID60）、かつ 2 グループ以上',
    'Solo RAID50/60: ≥ 3 (RAID50) / 4 (RAID60), con al menos 2 grupos',
  );
  String get presets =>
      _t('快速示例', '快速範例', 'Quick examples', 'クイック例', 'Ejemplos rápidos');
  String get results => _t('计算结果', '計算結果', 'Result', '計算結果', 'Resultado');
  String get usableLabel =>
      _t('可用容量', '可用容量', 'Usable capacity', '利用可能容量', 'Capacidad usable');
  String get usableTiB => _t(
    '系统内显示约',
    '系統內顯示約',
    'Shown by OS',
    'OS 上の表示目安',
    'Mostrado por el sistema',
  );
  String get rawLabel => _t(
    '裸容量 (所有盘)',
    '裸容量 (所有硬碟)',
    'Raw capacity (all disks)',
    '総容量 (全ディスク)',
    'Capacidad bruta (todos los discos)',
  );
  String get overheadLabel => _t(
    '校验/镜像开销',
    '校驗/鏡像開銷',
    'Overhead (parity/mirror)',
    '冗長 (パリティ/ミラー)',
    'Sobrecarga (paridad/espejo)',
  );
  String get utilLabel =>
      _t('容量利用率', '容量使用率', 'Utilization', '容量使用率', 'Utilización');
  String get dataDisksLabel =>
      _t('数据盘', '資料碟', 'Data disks', 'データディスク', 'Discos de datos');
  String get parityDisksLabel => _t(
    '校验/镜像盘',
    '校驗/鏡像碟',
    'Parity/mirror disks',
    'パリティ/ミラーディスク',
    'Discos de paridad/espejo',
  );
  String get groupsLabel => _t('分组', '分組', 'Groups', 'グループ', 'Grupos');
  String get toleranceLabel =>
      _t('容错能力', '容錯能力', 'Fault tolerance', '耐障害性', 'Tolerancia a fallos');
  String toleranceValue(int n) => n == 0
      ? _t(
          '无冗余（坏 1 块即丢数据）',
          '無冗餘（壞 1 顆即遺失資料）',
          'No redundancy (one failure loses data)',
          '冗長なし（1 台故障でデータ損失）',
          'Sin redundancia (un fallo pierde datos)',
        )
      : _t(
          '可坏 $n 块盘',
          '可壞 $n 顆硬碟',
          'Survives $n disk failure(s)',
          '$n 台の故障に耐える',
          'Soporta $n fallo(s) de disco',
        );
  String leftover(int n) => _t(
    '$n 块盘未能加入阵列 (可作为热备)',
    '$n 顆硬碟未能加入陣列 (可作為熱備)',
    '$n disk(s) not added to the array (can be hot spare)',
    '$n 台はアレイに未参加（ホットスペア可）',
    '$n disco(s) no añadidos al arreglo (pueden ser repuesto)',
  );
  String get noLeftover => _t(
    '所有盘均加入阵列',
    '所有硬碟均加入陣列',
    'All disks are in the array',
    '全ディスクがアレイに参加',
    'Todos los discos están en el arreglo',
  );
  String get compareTitle => _t(
    '各 RAID 级别对比',
    '各 RAID 等級對比',
    'Compare RAID levels',
    'RAID レベル比較',
    'Comparar niveles RAID',
  );
  String get colLevel => _t('级别', '等級', 'Level', 'レベル', 'Nivel');
  String get colUsable => _t('可用容量', '可用容量', 'Usable', '利用可能', 'Usable');
  String get colUtil => _t('利用率', '使用率', 'Util', '使用率', 'Util.');
  String get colTolerance => _t('容错', '容錯', 'Tolerance', '耐障害性', 'Tolerancia');
  String get colStatus => _t('状态', '狀態', 'Status', '状態', 'Estado');
  String get currentPlan => _t('当前方案', '目前方案', 'Current', '選択中', 'Actual');
  String get buildable => _t('可组建', '可組建', 'Available', '構成可能', 'Disponible');
  String get failLabel => _t('不可用', '不可用', 'N/A', '不可', 'No disponible');
  String get infoTitle => _t(
    'RAID 级别说明',
    'RAID 等級說明',
    'RAID level reference',
    'RAID レベル一覧',
    'Referencia de niveles RAID',
  );
  String get colMinDisks =>
      _t('最少盘数', '最少硬碟數', 'Min disks', '最小台数', 'Mín. discos');
  String get colFormula =>
      _t('可用容量公式', '可用容量公式', 'Usable formula', '容量式', 'Fórmula usable');
  String get colScenario =>
      _t('适用场景', '適用場景', 'Best for', '用途', 'Uso recomendado');
  String get copied => _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');

  String errorText(RaidError e) {
    final n = e.arg ?? 0;
    return switch (e.code) {
      'level' => _t(
        '未知的 RAID 级别',
        '未知的 RAID 等級',
        'Unknown RAID level',
        '不明な RAID レベル',
        'Nivel RAID desconocido',
      ),
      'disks' => _t(
        '硬盘总数需大于 0',
        '硬碟總數需大於 0',
        'Total disks must be > 0',
        'ディスク総数は 0 より大きくしてください',
        'Los discos totales deben ser > 0',
      ),
      'cap' => _t(
        '单盘容量需大于 0',
        '單顆容量需大於 0',
        'Disk capacity must be > 0',
        '1 台あたりの容量は 0 より大きくしてください',
        'La capacidad por disco debe ser > 0',
      ),
      'spare-negative' => _t(
        '热备盘数不能为负',
        '熱備硬碟數不能為負',
        'Hot spare disks cannot be negative',
        'ホットスペア台数は負にできません',
        'Los discos de repuesto no pueden ser negativos',
      ),
      'spare-too-big' => _t(
        '热备盘数不能超过硬盘总数',
        '熱備硬碟數不能超過硬碟總數',
        'Hot spare disks cannot exceed total disks',
        'ホットスペア台数は総数を超えられません',
        'Los discos de repuesto no pueden superar el total',
      ),
      'min-disks' => _t(
        '该级别至少需要 $n 块盘',
        '該等級至少需要 $n 顆硬碟',
        'This level requires at least $n disks',
        'このレベルは最低 $n 台必要です',
        'Este nivel requiere al menos $n discos',
      ),
      'even-disks' => _t(
        'RAID10 需要偶数块盘',
        'RAID10 需要偶數顆硬碟',
        'RAID10 needs an even number of disks',
        'RAID10 は偶数台が必要です',
        'RAID10 necesita un número par de discos',
      ),
      'group-min' => _t(
        '每组盘数至少为 $n',
        '每組硬碟數至少為 $n',
        'At least $n disks per group',
        '1 グループあたり最低 $n 台',
        'Al menos $n discos por grupo',
      ),
      'group-too-big' => _t(
        '每组盘数不能超过阵列盘数',
        '每組硬碟數不能超過陣列硬碟數',
        'Disks per group cannot exceed array disks',
        'グループ台数はアレイ台数を超えられません',
        'Los discos por grupo no pueden superar el arreglo',
      ),
      'groups-min' => _t(
        '至少需要 2 个分组',
        '至少需要 2 個分組',
        'At least 2 groups are required',
        '最低 2 グループ必要です',
        'Se requieren al menos 2 grupos',
      ),
      _ => _t(
        '没有可用于存储的数据盘',
        '沒有可用於儲存的資料碟',
        'No data disks available for storage',
        'データ用ディスクがありません',
        'No hay discos de datos disponibles',
      ),
    };
  }

  String levelTolerance(RaidLevel lv) => switch (lv) {
    RaidLevel.raid0 => _t('无', '無', 'None', 'なし', 'Ninguna'),
    RaidLevel.raid1 => _t(
      '镜像，可坏一半盘',
      '鏡像，可壞一半硬碟',
      'Mirror; survives half the disks',
      'ミラー、半数故障に耐える',
      'Espejo; soporta la mitad',
    ),
    RaidLevel.raid5 => _t('可坏 1 块', '可壞 1 顆', '1 disk', '1 台', '1 disco'),
    RaidLevel.raid6 => _t('可坏 2 块', '可壞 2 顆', '2 disks', '2 台', '2 discos'),
    RaidLevel.raid10 => _t(
      '镜像组内可坏 1 块/组',
      '鏡像組內可壞 1 顆/組',
      '1 per mirror set',
      'ミラー組ごとに 1 台',
      '1 por conjunto espejo',
    ),
    RaidLevel.raid50 => _t(
      '每组可坏 1 块',
      '每組可壞 1 顆',
      '1 per group',
      'グループごとに 1 台',
      '1 por grupo',
    ),
    RaidLevel.raid60 => _t(
      '每组可坏 2 块',
      '每組可壞 2 顆',
      '2 per group',
      'グループごとに 2 台',
      '2 por grupo',
    ),
    RaidLevel.jbod => _t('无', '無', 'None', 'なし', 'Ninguna'),
  };

  String levelScenario(RaidLevel lv) => switch (lv) {
    RaidLevel.raid0 => _t(
      '极致性能，临时/缓存数据',
      '極致效能，暫存/快取資料',
      'Max performance; scratch/cache',
      '最高性能、一時データ/キャッシュ',
      'Máximo rendimiento; temporal/caché',
    ),
    RaidLevel.raid1 => _t(
      '系统盘、小容量关键数据',
      '系統碟、小容量關鍵資料',
      'Boot disks, small critical data',
      'システムディスク、小容量の重要データ',
      'Discos de sistema, datos críticos pequeños',
    ),
    RaidLevel.raid5 => _t(
      '通用：性价比均衡',
      '通用：性價比均衡',
      'General use: balanced cost',
      '汎用：コストと性能のバランス',
      'Uso general: costo equilibrado',
    ),
    RaidLevel.raid6 => _t(
      '大容量归档、备份',
      '大容量歸檔、備份',
      'Large archive and backup',
      '大容量アーカイブ・バックアップ',
      'Archivo y respaldo de gran capacidad',
    ),
    RaidLevel.raid10 => _t(
      '数据库、虚拟化等高 IOPS',
      '資料庫、虛擬化等高 IOPS',
      'Databases, virtualization, high IOPS',
      'データベース・仮想化など高 IOPS',
      'Bases de datos, virtualización, alto IOPS',
    ),
    RaidLevel.raid50 => _t(
      '性能与容量折中',
      '效能與容量折衷',
      'Balance of speed and capacity',
      '性能と容量の折衷',
      'Equilibrio entre velocidad y capacidad',
    ),
    RaidLevel.raid60 => _t(
      '高可靠大容量存储',
      '高可靠大容量儲存',
      'High-reliability bulk storage',
      '高信頼の大容量ストレージ',
      'Almacenamiento masivo fiable',
    ),
    RaidLevel.jbod => _t(
      '单盘串联，容量全用',
      '單顆串聯，容量全用',
      'Concatenated disks, full capacity',
      'ディスク連結、容量を最大活用',
      'Discos concatenados, capacidad total',
    ),
  };

  String presetName(String id) => switch (id) {
    'r5_4x4' => _t(
      '4×4TB RAID5',
      '4×4TB RAID5',
      '4×4TB RAID5',
      '4×4TB RAID5',
      '4×4TB RAID5',
    ),
    'r6_8x8' => _t(
      '8×8TB RAID6',
      '8×8TB RAID6',
      '8×8TB RAID6',
      '8×8TB RAID6',
      '8×8TB RAID6',
    ),
    'r10_12x12' => _t(
      '12×1.2TB RAID10',
      '12×1.2TB RAID10',
      '12×1.2TB RAID10',
      '12×1.2TB RAID10',
      '12×1.2TB RAID10',
    ),
    _ => _t(
      '24×16TB RAID60 + 2 热备',
      '24×16TB RAID60 + 2 熱備',
      '24×16TB RAID60 + 2 spares',
      '24×16TB RAID60 + スペア 2',
      '24×16TB RAID60 + 2 repuestos',
    ),
  };
}

RaidCalcStrings get raidS => RaidCalcStrings.of(appLanguage);
