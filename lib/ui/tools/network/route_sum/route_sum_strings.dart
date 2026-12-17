import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class RouteSumStrings {
  const RouteSumStrings(this.language);

  final AppLanguage language;

  static RouteSumStrings get current => RouteSumStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入多个网段（空格、逗号或换行分隔），自动合并相邻网段并输出最小 CIDR 汇总结果，适用于路由聚合与 ACL 精简。',
    '輸入多個網段（空格、逗號或換行分隔），自動合併相鄰網段並輸出最小 CIDR 彙總結果，適用於路由聚合與 ACL 精簡。',
    'Enter networks separated by spaces, commas or newlines to merge adjacent ranges into minimal CIDR summaries — useful for route aggregation and ACL cleanup.',
    '複数のネットワークをスペース・カンマ・改行で区切って入力すると、隣接範囲をまとめて最小の CIDR 集約結果を出力します。ルート集約や ACL の簡素化に便利です。',
    'Introduce redes separadas por espacios, comas o saltos de línea para fusionar rangos adyacentes en resúmenes CIDR mínimos; útil para agregación de rutas y ACL.',
  );
  String get inputLabel => _t('网段列表', '網段清單', 'Networks', 'ネットワーク一覧', 'Redes');
  String get summary => _t('汇总结果', '彙總結果', 'Summarized routes', '集約結果', 'Rutas resumidas');
  String get input => _t('输入', '輸入', 'Input', '入力', 'Entrada');
  String get cidr => 'CIDR';
  String get range => _t('地址范围', '位址範圍', 'Range', 'アドレス範囲', 'Rango');
  String get total => _t('地址数', '位址數', 'Addresses', 'アドレス数', 'Direcciones');
  String get invalid => _t('无法解析的项', '無法解析的項', 'Unparsed tokens', '解析できない項目', 'Elementos no analizables');
  String countText(int input, int summary, int invalid) => _t(
    '输入 $input 个网段（无法解析 $invalid 个），汇总为 $summary 条路由',
    '輸入 $input 個網段（無法解析 $invalid 個），彙總為 $summary 條路由',
    '$input networks ($invalid unparsed) summarized into $summary routes',
    '入力 $input 個（解析不可 $invalid 個）のネットワークを $summary 本のルートに集約',
    '$input redes ($invalid no analizables) resumidas en $summary rutas',
  );
  String addressesText(int covered) => _t(
    '汇总后覆盖 $covered 个地址',
    '彙總後覆蓋 $covered 個位址',
    'Summary covers $covered addresses',
    '集約後のカバーアドレス数: $covered',
    'El resumen cubre $covered direcciones',
  );
  String get noSummary => _t('暂无可汇总的网段', '暫無可彙總的網段', 'Nothing to summarize', '集約対象なし', 'Nada que resumir');
  String get exportCsv => _t('导出 CSV', '匯出 CSV', 'Export CSV', 'CSV 出力', 'Exportar CSV');
}

RouteSumStrings get routeSumS => RouteSumStrings.current;
