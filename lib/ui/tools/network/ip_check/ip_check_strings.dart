import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class IpCheckStrings {
  const IpCheckStrings(this.language);

  final AppLanguage language;

  static IpCheckStrings get current => IpCheckStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '批量输入 IPv4 地址（每行一个或空白/逗号分隔），识别公网、RFC 1918 私网、CGNAT、环回、链路本地、组播、文档示例段等。',
    '批次輸入 IPv4 位址（每行一個或空白/逗號分隔），識別公網、RFC 1918 私網、CGNAT、迴環、鏈路本地、群播、文件範例段等。',
    'Enter IPv4 addresses in batch (one per line or separated by spaces/commas) to identify public, RFC 1918 private, CGNAT, loopback, link-local, multicast, documentation and more.',
    'IPv4 アドレスを一括入力（1 行 1 件、または空白/カンマ区切り）し、グローバル、RFC 1918 プライベート、CGNAT、ループバック、リンクローカル、マルチキャスト、ドキュメント用などを判定します。',
    'Introduce direcciones IPv4 en lote (una por línea o separadas por espacios/comas) para identificar públicas, privadas RFC 1918, CGNAT, loopback, enlace local, multicast, documentación y más.',
  );
  String get inputLabel =>
      _t('IP 列表（每行一个，支持批量）', 'IP 清單（每行一個，支援批次）', 'IP list (one per line, batch supported)', 'IP リスト（1 行 1 件、一括対応）', 'Lista de IP (una por línea, por lotes)');
  String get ip => _t('IP 地址', 'IP 位址', 'IP address', 'IP アドレス', 'Dirección IP');
  String get category => _t('类别', '類別', 'Category', '分類', 'Categoría');
  String get range => _t('所属网段', '所屬網段', 'Range', '所属レンジ', 'Rango');
  String get rfc => _t('RFC', 'RFC', 'RFC', 'RFC', 'RFC');
  String get summary => _t('汇总', '彙總', 'Summary', '集計', 'Resumen');
  String total(int n) => _t('共 $n 个地址', '共 $n 個位址', '$n addresses', '合計 $n 件', '$n direcciones');
  String get invalidInput =>
      _t('非法输入', '非法輸入', 'Invalid input', '無効な入力', 'Entrada no válida');
  String get publicRest =>
      _t('其余地址空间', '其餘位址空間', 'Rest of IPv4 space', 'その他の IPv4 空間', 'Resto del espacio IPv4');
  String get empty => _t('暂无地址', '暫無位址', 'No addresses', 'アドレスなし', 'Sin direcciones');

  String categoryLabel(String code) => switch (code) {
    'public' => _t('公网', '公網', 'Public', 'グローバル', 'Pública'),
    'private' => _t('私网 (RFC 1918)', '私網 (RFC 1918)', 'Private (RFC 1918)', 'プライベート (RFC 1918)', 'Privada (RFC 1918)'),
    'cgnat' => _t('CGNAT (运营商级 NAT)', 'CGNAT (電信商級 NAT)', 'CGNAT', 'CGNAT (キャリアグレード NAT)', 'CGNAT'),
    'loopback' => _t('环回地址', '迴環位址', 'Loopback', 'ループバック', 'Loopback'),
    'link-local' => _t('链路本地', '鏈路本地', 'Link-local', 'リンクローカル', 'Enlace local'),
    'multicast' => _t('组播地址', '群播位址', 'Multicast', 'マルチキャスト', 'Multicast'),
    'broadcast' => _t('受限广播', '受限廣播', 'Limited broadcast', '限定ブロードキャスト', 'Difusión limitada'),
    'documentation' => _t('文档示例段', '文件範例段', 'Documentation', 'ドキュメント用', 'Documentación'),
    'benchmark' => _t('基准测试段', '基準測試段', 'Benchmark', 'ベンチマーク用', 'Benchmark'),
    'reserved' => _t('保留地址', '保留位址', 'Reserved', '予約アドレス', 'Reservada'),
    _ => _t('非法地址', '非法位址', 'Invalid', '無効なアドレス', 'No válida'),
  };
}

IpCheckStrings get ipCheckS => IpCheckStrings.current;
