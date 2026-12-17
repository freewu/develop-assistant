import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class MtuFragmentStrings {
  const MtuFragmentStrings(this.language);

  final AppLanguage language;

  static MtuFragmentStrings get current => MtuFragmentStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '设定 IPv4 报文总长与链路 MTU，按 8 字节对齐拆分分片；若开启 DF 且报文超过 MTU，则返回 ICMP Type 3 Code 4。',
    '設定 IPv4 封包總長與鏈路 MTU，按 8 位元組對齊拆分分片；若開啟 DF 且封包超過 MTU，則回傳 ICMP Type 3 Code 4。',
    'Set IPv4 total packet size and link MTU to split fragments on 8-byte boundaries; with DF set and packet exceeding MTU, returns ICMP Type 3 Code 4.',
    'IPv4 パケット全長とリンク MTU を設定すると、8 バイト境界でフラグメント分割します。DF 有効で MTU を超える場合は ICMP Type 3 Code 4 を返します。',
    'Configura el tamaño total IPv4 y el MTU del enlace para dividir en fragmentos alineados a 8 bytes; con DF y paquete mayor que MTU devuelve ICMP Type 3 Code 4.',
  );
  String get packetLabel => _t('IPv4 报文总长（字节）', 'IPv4 封包總長（位元組）', 'IPv4 total length (bytes)', 'IPv4 パケット全長（バイト）', 'Longitud total IPv4 (bytes)');
  String get mtuLabel => _t('链路 MTU（字节）', '鏈路 MTU（位元組）', 'Link MTU (bytes)', 'リンク MTU（バイト）', 'MTU del enlace (bytes)');
  String get dfLabel => _t('不分片（DF 置位）', '不分片（DF 置位）', 'Don\'t Fragment (DF set)', 'フラグメント禁止（DF 設定）', 'No fragmentar (DF activado)');
  String get result => _t('分片结果', '分片結果', 'Fragmentation result', 'フラグメント結果', 'Resultado de fragmentación');
  String get headerSize => _t('IPv4 首部', 'IPv4 標頭', 'IPv4 header', 'IPv4 ヘッダ', 'Cabecera IPv4');
  String get payloadSize => _t('载荷总长', '载荷總長', 'Payload', 'ペイロード', 'Carga útil');
  String get maxPayload => _t('每片最大载荷', '每片最大載荷', 'Max payload per fragment', 'フラグメントあたりの最大ペイロード', 'Carga máxima por fragmento');
  String get fragmented => _t('是否分片', '是否分片', 'Fragmented', 'フラグメント化', 'Fragmentado');
  String get yes => _t('是', '是', 'Yes', 'はい', 'Sí');
  String get no => _t('否', '否', 'No', 'いいえ', 'No');
  String get dropped => _t('报文被丢弃', '封包被丟棄', 'Packet dropped', 'パケット破棄', 'Paquete descartado');
  String get kept => _t('报文可发送', '封包可傳送', 'Packet sent', 'パケット送信可', 'Paquete enviado');
  String get icmp => _t('ICMP 响应', 'ICMP 回應', 'ICMP response', 'ICMP 応答', 'Respuesta ICMP');
  String get fragments => _t('分片列表', '分片清單', 'Fragments', 'フラグメント一覧', 'Fragmentos');
  String get index => '#';
  String get offsetUnits => _t('偏移（8 字节单位）', '偏移（8 位元組單位）', 'Offset (8-byte units)', 'オフセット（8 バイト単位）', 'Desplazamiento (unidades de 8 bytes)');
  String get offsetBytes => _t('偏移字节', '偏移位元組', 'Offset bytes', 'オフセット（バイト）', 'Bytes de desplazamiento');
  String get totalLength => _t('片总长', '片總長', 'Total length', 'フラグメント全長', 'Longitud total');
  String get mf => 'MF';
  String get payloadRange => _t('载荷范围', '載荷範圍', 'Payload range', 'ペイロード範囲', 'Rango de carga');
  String get invalidPacket => _t(
    '报文总长必须在 {min}~65535 之间',
    '封包總長必須在 {min}~65535 之間',
    'Packet size must be between {min} and 65535',
    'パケット全長は {min}～65535 にしてください',
    'El tamaño del paquete debe estar entre {min} y 65535',
  );
  String get invalidMtu => _t(
    'MTU 必须在 21~65535 之间',
    'MTU 必須在 21~65535 之間',
    'MTU must be between 21 and 65535',
    'MTU は 21～65535 にしてください',
    'El MTU debe estar entre 21 y 65535',
  );
}

MtuFragmentStrings get mtuS => MtuFragmentStrings.current;
