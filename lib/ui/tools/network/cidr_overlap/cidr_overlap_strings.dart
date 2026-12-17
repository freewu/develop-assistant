import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class CidrOverlapStrings {
  const CidrOverlapStrings(this.language);

  final AppLanguage language;

  static CidrOverlapStrings get current => CidrOverlapStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '按行输入多个 IPv4 网段（可空格/逗号分隔），检测所有两两重叠与连通冲突组，支持导出 CSV 报告。',
    '按行輸入多個 IPv4 網段（可空格/逗號分隔），檢測所有兩兩重疊與連通衝突組，支援匯出 CSV 報告。',
    'Enter IPv4 CIDRs (one per line or space/comma separated) to detect all pairwise overlaps and connected conflict groups, with CSV export.',
    '複数の IPv4 CIDR を入力（1 行 1 件、または空白/カンマ区切り）。すべてのペア重複と連結した競合グループを検出し、CSV 出力に対応。',
    'Introduce CIDR IPv4 (una por línea o separados por espacios/comas) para detectar solapamientos por pares y grupos conectados, con exportación CSV.',
  );
  String get inputLabel => _t('CIDR 列表', 'CIDR 清單', 'CIDR list', 'CIDR リスト', 'Lista de CIDR');
  String get exportCsv => _t('导出 CSV', '匯出 CSV', 'Export CSV', 'CSV 出力', 'Exportar CSV');
  String get summary => _t('汇总', '彙總', 'Summary', '集計', 'Resumen');
  String summaryText(int total, int valid, int pairs, int groups) => _t(
    '共 $total 行：有效 $valid，重叠对 $pairs，冲突组 $groups',
    '共 $total 行：有效 $valid，重疊對 $pairs，衝突組 $groups',
    'Total $total: $valid valid, $pairs overlapping pairs, $groups conflict groups',
    '合計 $total 行：有効 $valid、重複ペア $pairs、競合グループ $groups',
    'Total $total: $valid válidos, $pairs pares solapados, $groups grupos en conflicto',
  );
  String get pairs => _t('重叠对', '重疊對', 'Overlap pairs', '重複ペア', 'Pares solapados');
  String get groups => _t('冲突组', '衝突組', 'Conflict groups', '競合グループ', 'Grupos en conflicto');
  String get input => _t('输入', '輸入', 'Input', '入力', 'Entrada');
  String get cidr => 'CIDR';
  String get prefix => _t('前缀', '前綴', 'Prefix', 'プレフィックス', 'Prefijo');
  String get range => _t('地址范围', '位址範圍', 'Range', 'アドレス範囲', 'Rango');
  String get size => _t('地址数', '位址數', 'Addresses', 'アドレス数', 'Direcciones');
  String get networkA => _t('网段 A', '網段 A', 'Network A', 'ネットワーク A', 'Red A');
  String get networkB => _t('网段 B', '網段 B', 'Network B', 'ネットワーク B', 'Red B');
  String get overlapRange => _t('重叠范围', '重疊範圍', 'Overlap range', '重複範囲', 'Rango de solapamiento');
  String get overlapSize => _t('重叠地址数', '重疊位址數', 'Overlap size', '重複アドレス数', 'Tamaño del solapamiento');
  String get members => _t('成员与总范围', '成員與總範圍', 'Members & span', 'メンバーと総範囲', 'Miembros y rango');
  String get valid => _t('有效', '有效', 'Valid', '有効', 'Válido');
  String get invalid => _t('无效', '無效', 'Invalid', '無効', 'No válido');
  String get noPairs => _t('未发现重叠网段', '未發現重疊網段', 'No overlapping CIDRs', '重複する CIDR はありません', 'No hay CIDR solapados');
  String get noGroups => _t('无冲突组', '無衝突組', 'No conflict groups', '競合グループなし', 'Sin grupos en conflicto');
  String get noP => _t('暂无网段', '暫無網段', 'No CIDRs', 'CIDR なし', 'Sin CIDR');
  String groupText(int n, String cidrs, String start, String end) => _t(
    '$n 个成员: $cidrs ($start ~ $end)',
    '$n 個成員: $cidrs ($start ~ $end)',
    '$n members: $cidrs ($start ~ $end)',
    '$n メンバー: $cidrs ($start ~ $end)',
    '$n miembros: $cidrs ($start ~ $end)',
  );
}

CidrOverlapStrings get cidrOverlapS => CidrOverlapStrings.current;
