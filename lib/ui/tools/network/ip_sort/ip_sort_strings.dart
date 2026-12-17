import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class IpSortStrings {
  const IpSortStrings(this.language);

  final AppLanguage language;

  static IpSortStrings get current => IpSortStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '批量按 IPv4 数值顺序排序，可选去重、降序与保留前缀（如 192.168.1.0/24）。',
    '批次依 IPv4 數值順序排序，可選去重、降序與保留前綴（如 192.168.1.0/24）。',
    'Sort IPv4 addresses numerically in batch, with optional dedupe, descending order and prefix preservation.',
    'IPv4 アドレスを数値順に一括並び替え。重複削除・降順・プレフィックス保持を選択できます。',
    'Ordena direcciones IPv4 por valor numérico en lote, con opción de deduplicar, orden descendente y conservar prefijo.',
  );
  String get inputLabel =>
      _t('输入 IP 地址（每行一个，或空格/逗号分隔）', '輸入 IP 位址（每行一個，或空格/逗號分隔）', 'Enter IP addresses (one per line, or space/comma separated)', 'IP アドレスを入力（1 行 1 件、または空白/カンマ区切り）', 'Introduce direcciones IP (una por línea o separadas por espacios/comas)');
  String get dedupe => _t('去重', '去重', 'Deduplicate', '重複削除', 'Deduplicar');
  String get descending => _t('降序', '降序', 'Descending', '降順', 'Descendente');
  String get keepPrefix => _t('保留前缀', '保留前綴', 'Keep prefix', 'プレフィックス保持', 'Conservar prefijo');
  String get copyResult => _t('复制结果', '複製結果', 'Copy result', '結果をコピー', 'Copiar resultado');
  String summary(int total, int valid, int invalid, int dup) => _t(
    '共 $total 条：有效 $valid，无效 $invalid，重复 $dup',
    '共 $total 條：有效 $valid，無效 $invalid，重複 $dup',
    '$total entries: $valid valid, $invalid invalid, $dup duplicate(s)',
    '合計 $total 件：有効 $valid、無効 $invalid、重複 $dup',
    '$total entradas: $valid válidas, $invalid no válidas, $dup duplicadas',
  );
  String get rank => _t('序号', '序號', '#', '番号', '#');
  String get ip => _t('IP 地址', 'IP 位址', 'IP address', 'IP アドレス', 'Dirección IP');
  String get integer => _t('数值', '數值', 'Integer', '整数値', 'Entero');
  String get binary => _t('二进制', '二進位', 'Binary', 'バイナリ', 'Binario');
  String get invalidInput => _t('无效输入', '無效輸入', 'Invalid input', '無効な入力', 'Entrada no válida');
  String get noRows => _t('无有效 IP', '無有效 IP', 'No valid IPs', '有効な IP なし', 'No hay IP válidas');
  String get sortedResult => _t('排序结果', '排序結果', 'Sorted result', '並び替え結果', 'Resultado ordenado');
}

IpSortStrings get ipSortS => IpSortStrings.current;
