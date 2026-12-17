import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class IpamStrings {
  const IpamStrings(this.language);

  final AppLanguage language;

  static IpamStrings get current => IpamStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入基础网段（如 10.0.0.0/16）与已分配列表（每行 "名称 CIDR" 或 "CIDR"），统计已分配/空闲范围、重叠并找出下一个可用子网。',
    '輸入基礎網段（如 10.0.0.0/16）與已分配清單（每行 "名稱 CIDR" 或 "CIDR"），統計已分配/空閒範圍、重疊並找出下一個可用子網。',
    'Enter a base block (e.g. 10.0.0.0/16) and allocations ("name CIDR" or "CIDR" per line) to see used/free ranges, overlaps and the next free subnet.',
    'ベースブロック（例: 10.0.0.0/16）と割り当て一覧（1 行に "名前 CIDR" または "CIDR"）を入力し、使用済み/空き範囲、重複、次の空きサブネットを計算します。',
    'Introduce un bloque base (p. ej. 10.0.0.0/16) y asignaciones ("nombre CIDR" o "CIDR" por línea) para ver rangos usados/libres, solapamientos y la próxima subred libre.',
  );
  String get baseLabel => _t('基础网段', '基礎網段', 'Base network', 'ベースネットワーク', 'Red base');
  String get allocLabel => _t('已分配列表', '已分配清單', 'Allocations', '割り当て一覧', 'Asignaciones');
  String get nextPrefixLabel => _t('下一个子网前缀', '下一個子網前綴', 'Next subnet prefix', '次のサブネットのプレフィックス', 'Prefijo de la próxima subred');
  String get summary => _t('规划概览', '規劃概覽', 'Overview', '概要', 'Resumen');
  String get base => _t('基础网段', '基礎網段', 'Base', 'ベース', 'Base');
  String get baseSize => _t('基础地址数', '基礎位址數', 'Base size', 'ベースのアドレス数', 'Tamaño base');
  String get allocated => _t('已分配地址数', '已分配位址數', 'Allocated', '割り当て済み', 'Asignado');
  String get free => _t('空闲地址数', '空閒位址數', 'Free', '空き', 'Libre');
  String get utilization => _t('利用率', '利用率', 'Utilization', '使用率', 'Utilización');
  String get nextFree => _t('下一个可用子网', '下一個可用子網', 'Next free subnet', '次の空きサブネット', 'Próxima subred libre');
  String get allocations => _t('分配明细', '分配明細', 'Allocations', '割り当て詳細', 'Asignaciones');
  String get freeRanges => _t('空闲范围', '空閒範圍', 'Free ranges', '空き範囲', 'Rangos libres');
  String get overlaps => _t('重叠检测', '重疊檢測', 'Overlap detection', '重複検出', 'Detección de solapamientos');
  String get name => _t('名称', '名稱', 'Name', '名前', 'Nombre');
  String get cidr => 'CIDR';
  String get size => _t('地址数', '位址數', 'Size', 'アドレス数', 'Tamaño');
  String get status => _t('状态', '狀態', 'Status', '状態', 'Estado');
  String get ok => _t('正常', '正常', 'OK', '正常', 'Correcto');
  String get outside => _t('超出基础网段', '超出基礎網段', 'Outside base', 'ベース外', 'Fuera de la base');
  String get overlap => _t('与已分配重叠', '與已分配重疊', 'Overlaps existing', '既存と重複', 'Solapa con existente');
  String get invalid => _t('无法解析', '無法解析', 'Unparsed', '解析できない', 'No analizable');
  String get noAllocations => _t('暂无分配', '暫無分配', 'No allocations', '割り当てなし', 'Sin asignaciones');
  String get noFree => _t('无空闲范围', '無空閒範圍', 'No free ranges', '空き範囲なし', 'Sin rangos libres');
  String get noOverlaps => _t('未发现重叠', '未發現重疊', 'No overlaps', '重複なし', 'Sin solapamientos');
  String get invalidBase => _t('基础网段无法解析', '基礎網段無法解析', 'Cannot parse base network', 'ベースネットワークを解析できません', 'No se puede analizar la red base');
  String get none => _t('无', '無', 'None', 'なし', 'Ninguno');
  String get invalidLines => _t('无法解析的行', '無法解析的行', 'Unparsed lines', '解析できない行', 'Líneas no analizables');
  String overlapText(String a, String b) => _t(
    '$a 与 $b 重叠',
    '$a 與 $b 重疊',
    '$a overlaps $b',
    '$a と $b が重複',
    '$a se solapa con $b',
  );
}

IpamStrings get ipamS => IpamStrings.current;
