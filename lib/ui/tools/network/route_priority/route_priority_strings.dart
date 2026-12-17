import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class RoutePriorityStrings {
  const RoutePriorityStrings(this.language);

  final AppLanguage language;

  static RoutePriorityStrings get current => RoutePriorityStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '对比各路由协议的思科管理距离（AD）与华为优先级，数值越小越优先；可切换厂商表头、一键排序或手动调整顺序，并提示同厂商优先级冲突。',
    '對比各路由協定的 Cisco 管理距離（AD）與華為優先級，數值越小越優先；可切換廠商表頭、一鍵排序或手動調整順序，並提示同廠商優先級衝突。',
    'Compare Cisco administrative distance (AD) with Huawei preference per routing protocol—lower wins. Switch vendor column, sort, drag to reorder, and see equal-priority conflicts.',
    '各ルーティングプロトコルの Cisco アドミニストレーティブディスタンス（AD）と Huawei プレファレンスを比較。値が小さいほど優先され、並べ替えやドラッグ調整、同一優先度の競合表示に対応。',
    'Compara la distancia administrativa (AD) de Cisco con la preferencia de Huawei por protocolo: menor gana. Cambia la columna de fabricante, ordena, arrastra y detecta conflictos de prioridad.',
  );
  String get vendorLabel => _t('排序 / 表头厂商', '排序 / 表頭廠商', 'Sort / column vendor', '並べ替え・列のベンダー', 'Ordenar / fabricante');
  String get vendorCisco => 'Cisco';
  String get vendorHuawei => _t('华为', '華為', 'Huawei', 'Huawei', 'Huawei');
  String get sortAsc => _t('按当前厂商优先级排序', '按目前廠商優先級排序', 'Sort by current vendor priority', '現在のベンダー優先度で並べ替え', 'Ordenar por prioridad del fabricante');
  String get reset => _t('恢复默认顺序', '恢復預設順序', 'Reset order', '既定の順序に戻す', 'Restablecer orden');
  String get source => _t('路由来源', '路由來源', 'Route source', 'ルートの種類', 'Origen de ruta');
  String get ciscoAd => 'Cisco AD';
  String get huaweiPref => _t('华为优先级', '華為優先級', 'Huawei preference', 'Huawei プレファレンス', 'Preferencia Huawei');
  String get note => _t('说明', '說明', 'Note', '説明', 'Nota');
  String get none => _t('不支持', '不支援', 'N/A', '非対応', 'No aplica');
  String get equalTitle => _t('同厂商优先级冲突', '同廠商優先級衝突', 'Equal priority conflicts', '同一優先度の競合', 'Conflictos de igual prioridad');
  String equalValue(int value, String names) => _t(
    '优先级 $value 被多条路由共用：$names',
    '優先級 $value 被多條路由共用：$names',
    'Priority $value is shared by: $names',
    '優先度 $value が複数のルートで共用されています: $names',
    'La prioridad $value es compartida por: $names',
  );
  String get noConflict => _t('无冲突', '無衝突', 'No conflicts', '競合なし', 'Sin conflictos');
  String get dragHint => _t('可拖动手柄调整顺序', '可拖曳手柄調整順序', 'Drag the handle to reorder', 'ハンドルをドラッグして並べ替え', 'Arrastra el asa para reordenar');
}

RoutePriorityStrings get routePriorityS => RoutePriorityStrings.current;
