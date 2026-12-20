import '../../../../l10n/app_language.dart';
import '../../../../l10n/app_i18n.dart';
import 'lvm_core.dart';

class LvmCalcStrings {
  const LvmCalcStrings(this.language);

  final AppLanguage language;

  static LvmCalcStrings of(AppLanguage language) => LvmCalcStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '卷组（VG）规划',
    '卷組（VG）規劃',
    'Volume group (VG) planning',
    'ボリュームグループ（VG）計画',
    'Planificación del grupo de volúmenes (VG)',
  );
  String get diskCount => _t('磁盘数量（块）', '磁碟數量（顆）', 'Disk count', 'ディスク数', 'Número de discos');
  String get diskSize => _t('单盘容量', '單顆容量', 'Disk capacity', 'ディスク容量', 'Capacidad por disco');
  String get peSize => _t('PE 大小', 'PE 大小', 'PE size', 'PE サイズ', 'Tamaño PE');
  String get reserve => _t('VG 预留（%）', 'VG 預留（%）', 'VG reserve (%)', 'VG 予約（%）', 'Reserva VG (%)');
  String get vgName => _t('卷组名', '卷組名', 'VG name', 'VG 名', 'Nombre del VG');
  String get fsOverhead => _t('文件系统开销（%）', '檔案系統開銷（%）', 'Filesystem overhead (%)', 'ファイルシステムオーバーヘッド（%）', 'Sobrecarga FS (%)');
  String get presets => _t('方案预设', '方案預設', 'Presets', 'プリセット', 'Ajustes');
  String get lvTitle => _t('逻辑卷（LV）分配', '邏輯卷（LV）分配', 'Logical volume (LV) allocation', '論理ボリューム（LV）割当', 'Asignación de volúmenes lógicos (LV)');
  String get addLv => _t('添加逻辑卷', '新增邏輯卷', 'Add logical volume', 'LV を追加', 'Añadir volumen lógico');
  String get lvHint => _t(
    '大小填 0 表示占满整个 VG；swap 分区不计入文件系统开销。',
    '大小填 0 表示佔滿整個 VG；swap 分區不計入檔案系統開銷。',
    'Size 0 fills the whole VG; swap partitions are excluded from filesystem overhead.',
    'サイズ 0 は VG 全体を占有。swap はオーバーヘッド計算に含めません。',
    'Tamaño 0 ocupa todo el VG; swap no cuenta para la sobrecarga.',
  );
  String get resultTitle => _t('VG 可用容量（PE 对齐后）', 'VG 可用容量（PE 對齊後）', 'Usable VG capacity (PE aligned)', 'VG 利用可能容量（PE 整列後）', 'Capacidad usable del VG (ajustada a PE)');
  String get rawGb => _t('PV 裸容量', 'PV 裸容量', 'Raw PV capacity', 'PV 生容量', 'Capacidad bruta PV');
  String get reserveGb => _t('VG 预留', 'VG 預留', 'VG reserve', 'VG 予約', 'Reserva VG');
  String peInfo(double n, double p, double m) => _t(
    '共 ${opsFmt(n)} 个 PE（每个 ${opsFmt(p)} MB），元数据占用约 ${opsFmt(m)} MB',
    '共 ${opsFmt(n)} 個 PE（每個 ${opsFmt(p)} MB），中繼資料佔用約 ${opsFmt(m)} MB',
    '${opsFmt(n)} PEs of ${opsFmt(p)} MB each, metadata uses about ${opsFmt(m)} MB',
    'PE 合計 ${opsFmt(n)}（各 ${opsFmt(p)} MB）、メタデータ約 ${opsFmt(m)} MB',
    '${opsFmt(n)} PE de ${opsFmt(p)} MB, metadatos ~${opsFmt(m)} MB',
  );
  String get allocLabel => _t('已分配 / 可分配', '已分配 / 可分配', 'Allocated / allocatable', '割当済 / 割当可能', 'Asignado / asignable');
  String get remaining => _t('剩余', '剩餘', 'Remaining', '残り', 'Restante');
  String get overhead => _t('文件系统开销', '檔案系統開銷', 'Filesystem overhead', 'ファイルシステムオーバーヘッド', 'Sobrecarga de FS');
  String get writable => _t('实际可写数据', '實際可寫資料', 'Usable data', '実データ容量', 'Datos utilizables');
  String get usage => _t('VG 使用率', 'VG 使用率', 'VG usage', 'VG 使用率', 'Uso del VG');
  String get commandTitle => _t('创建命令', '建立指令', 'Create commands', '作成コマンド', 'Comandos de creación');
  String get copy => _t('复制命令', '複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos');
  String get copied => _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');
  String get note => _t(
    '设备名默认按 /dev/sdb 起顺序生成，实际请以 lsblk 输出为准；执行前确认磁盘上没有需要保留的数据。',
    '裝置名稱預設由 /dev/sdb 起順序產生，實際請以 lsblk 輸出為準；執行前確認磁碟上沒有需要保留的資料。',
    'Device names default to /dev/sdb onward; verify with lsblk before running and ensure the disks hold no data to keep.',
    'デバイス名は /dev/sdb から自動生成。実行前に lsblk とデータ有無を確認してください。',
    'Los nombres empiezan en /dev/sdb; verifica con lsblk antes de ejecutar.',
  );
  String get name => _t('名称', '名稱', 'Name', '名前', 'Nombre');
  String get sizeGb => _t('大小 (GB)', '大小 (GB)', 'Size (GB)', 'サイズ (GB)', 'Tamaño (GB)');
  String get fs => _t('文件系统', '檔案系統', 'Filesystem', 'ファイルシステム', 'Sistema de archivos');
  String get remove => _t('删除', '刪除', 'Remove', '削除', 'Eliminar');
  String errorText(LvmError e) {
    final arg = e.arg ?? 0;
    return switch (e.code) {
      'count' => _t(
        '磁盘数量至少为 1',
        '磁碟數量至少為 1',
        'Disk count must be at least 1',
        'ディスク数は 1 以上にしてください',
        'El número de discos debe ser al menos 1',
      ),
      'size' => _t(
        '单盘容量必须大于 0',
        '單顆容量必須大於 0',
        'Disk capacity must be greater than 0',
        'ディスク容量は 0 より大きくしてください',
        'La capacidad por disco debe ser mayor que 0',
      ),
      'no-lv' => _t(
        '至少需要规划一个逻辑卷',
        '至少需要規劃一個邏輯卷',
        'Plan at least one logical volume',
        '論理ボリュームを 1 つ以上計画してください',
        'Planifica al menos un volumen lógico',
      ),
      'over' => _t(
        '逻辑卷总容量超出 VG 可用容量 ${formatGb(arg)}',
        '邏輯卷總容量超出 VG 可用容量 ${formatGb(arg)}',
        'Logical volumes exceed usable VG capacity by ${formatGb(arg)}',
        '論理ボリュームの合計が VG 利用可能容量を ${formatGb(arg)} 超過しています',
        'Los volúmenes lógicos superan la capacidad usable del VG en ${formatGb(arg)}',
      ),
      _ => _t(
        '可用容量不足一个 PE',
        '可用容量不足一個 PE',
        'Usable capacity is smaller than one PE',
        '利用可能容量が PE 1 個分に満たません',
        'La capacidad usable es menor que un PE',
      ),
    };
  }

  String presetLabel(String key) => switch (key) {
    'general' => _t(
      '通用服务器',
      '通用伺服器',
      'General server',
      '汎用サーバー',
      'Servidor general',
    ),
    'database' => _t(
      '数据库服务器',
      '資料庫伺服器',
      'Database server',
      'データベースサーバー',
      'Servidor de base de datos',
    ),
    _ => _t(
      '只分一个根分区',
      '只分一個根分區',
      'Single root partition',
      'ルートのみ',
      'Solo raíz',
    ),
  };

  LvmCommandLabels get commandLabels => LvmCommandLabels(
    pv: _t(
      '# 1. 创建物理卷',
      '# 1. 建立實體卷',
      '# 1. Create physical volumes',
      '# 1. 物理ボリュームを作成',
      '# 1. Crear volúmenes físicos',
    ),
    vg: _t(
      '# 2. 创建卷组（PE 大小 {pe}MB）',
      '# 2. 建立卷組（PE 大小 {pe}MB）',
      '# 2. Create volume group (PE size {pe}MB)',
      '# 2. ボリュームグループを作成（PE サイズ {pe}MB）',
      '# 2. Crear grupo de volúmenes (tamaño PE {pe}MB)',
    ),
    lv: _t(
      '# 3. 创建逻辑卷',
      '# 3. 建立邏輯卷',
      '# 3. Create logical volumes',
      '# 3. 論理ボリュームを作成',
      '# 3. Crear volúmenes lógicos',
    ),
    dataWarning: _t(
      '# 执行前确认磁盘上没有需要保留的数据',
      '# 執行前確認磁碟上沒有需要保留的資料',
      '# Verify the disks hold no data to keep before running',
      '# 実行前にディスクに保持すべきデータがないことを確認してください',
      '# Verifica antes de ejecutar que los discos no contengan datos a conservar',
    ),
    format: _t(
      '# 4. 格式化与挂载',
      '# 4. 格式化與掛載',
      '# 4. Format and mount',
      '# 4. フォーマットとマウント',
      '# 4. Formatear y montar',
    ),
    remaining: _t(
      '# 剩余 {size} 预留在 VG 中，可随时扩容或做快照',
      '# 剩餘 {size} 預留在 VG 中，可隨時擴充或做快照',
      '# {size} stays in the VG for future growth or snapshots',
      '# 残り {size} は VG に予約され、拡張やスナップショットに使えます',
      '# Quedan {size} en el VG para ampliar o hacer instantáneas',
    ),
  );
}


LvmCalcStrings get lvmS => LvmCalcStrings.of(appLanguage);
