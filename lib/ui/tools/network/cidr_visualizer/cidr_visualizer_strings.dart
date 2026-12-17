import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class CidrVisualizerStrings {
  const CidrVisualizerStrings(this.language);

  final AppLanguage language;

  static CidrVisualizerStrings get current => CidrVisualizerStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入多个 IPv4 网段（每行一个），以地址空间条带展示各网段位置、重叠与整体利用率。',
    '輸入多個 IPv4 網段（每行一個），以位址空間條帶展示各網段位置、重疊與整體利用率。',
    'Enter IPv4 CIDRs (one per line) to visualize their positions, overlaps and overall utilization on a shared address-space bar.',
    '複数の IPv4 CIDR を入力（1 行 1 件）すると、アドレス空間バー上で位置・重複・全体利用率を表示します。',
    'Introduce CIDR IPv4 (uno por línea) para visualizar posiciones, solapamientos y utilización global en una barra común.',
  );
  String get inputLabel => _t('CIDR 列表', 'CIDR 清單', 'CIDR list', 'CIDR リスト', 'Lista de CIDR');
  String get addressSpace => _t('地址空间', '位址空間', 'Address space', 'アドレス空間', 'Espacio de direcciones');
  String get stats => _t('统计', '統計', 'Statistics', '統計', 'Estadísticas');
  String get span => _t('跨度范围', '跨度範圍', 'Span', 'スパン', 'Rango');
  String get totalAssigned => _t('累计分配地址数', '累計分配位址數', 'Total assigned', '割当合計', 'Total asignado');
  String get unionSize => _t('去重后地址数', '去重後位址數', 'Unique addresses', '重複除去後', 'Direcciones únicas');
  String get overlapSize => _t('重叠地址数', '重疊位址數', 'Overlap addresses', '重複アドレス数', 'Direcciones solapadas');
  String get utilization => _t('跨度覆盖率', '跨度覆蓋率', 'Span utilization', 'スパン利用率', 'Utilización del rango');
  String get overlapPercent => _t('重叠占比', '重疊佔比', 'Overlap ratio', '重複率', 'Proporción de solapamiento');
  String get overlaps => _t('重叠明细', '重疊明細', 'Overlap pairs', '重複明細', 'Pares solapados');
  String get noOverlaps => _t('无重叠网段', '無重疊網段', 'No overlaps', '重複なし', 'Sin solapamientos');
  String get invalidLines => _t('无法解析的输入', '無法解析的輸入', 'Unparsed input', '解析できない入力', 'Entrada no analizable');
  String get none => _t('暂无网段', '暫無網段', 'No CIDRs', 'CIDR なし', 'Sin CIDR');
  String barLabel(String cidr, int size) => '$cidr ($size)';
  String overlapLabel(String a, String b, String start, String end, int size) => _t(
    '$a 与 $b 重叠 $start ~ $end（$size 个地址）',
    '$a 與 $b 重疊 $start ~ $end（$size 個位址）',
    '$a overlaps $b on $start ~ $end ($size addresses)',
    '$a と $b は $start ~ $end で重複（$size アドレス）',
    '$a se solapa con $b en $start ~ $end ($size direcciones)',
  );
}

CidrVisualizerStrings get cidrVisS => CidrVisualizerStrings.current;
