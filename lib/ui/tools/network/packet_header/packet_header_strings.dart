import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class PacketHeaderStrings {
  const PacketHeaderStrings(this.language);

  final AppLanguage language;

  static PacketHeaderStrings get current => PacketHeaderStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入源/目的 IP、端口与载荷，构造 IPv4、TCP 或 UDP 报文头部，逐字段展示取值与说明，并计算 16 位反码校验和与十六进制字节。',
    '輸入來源/目的 IP、連接埠與載荷，構造 IPv4、TCP 或 UDP 封包標頭，逐欄位展示取值與說明，並計算 16 位元反碼校驗和與十六進位位元組。',
    'Enter source/destination IP, ports and payload to build an IPv4, TCP or UDP header, showing each field with its description plus the 16-bit one\'s-complement checksum and hex bytes.',
    '送信元/宛先 IP、ポート、ペイロードを入力すると、IPv4・TCP・UDP ヘッダを構築し、各フィールドの値と説明、16 ビット反転チェックサム、16 進バイト列を表示します。',
    'Introduce IP origen/destino, puertos y carga útil para construir una cabecera IPv4, TCP o UDP con cada campo y su descripción, la suma de comprobación de complemento a uno y los bytes hex.',
  );
  String get typeLabel => _t('报文类型', '封包類型', 'Packet type', 'パケット種別', 'Tipo de paquete');
  String get typeIpv4 => 'IPv4';
  String get typeTcp => 'TCP';
  String get typeUdp => 'UDP';
  String get srcIpLabel => _t('源 IP', '來源 IP', 'Source IP', '送信元 IP', 'IP origen');
  String get dstIpLabel => _t('目的 IP', '目的 IP', 'Destination IP', '宛先 IP', 'IP destino');
  String get srcPortLabel => _t('源端口', '來源連接埠', 'Source port', '送信元ポート', 'Puerto origen');
  String get dstPortLabel => _t('目的端口', '目的連接埠', 'Destination port', '宛先ポート', 'Puerto destino');
  String get protocolLabel => _t('协议号', '協定號', 'Protocol', 'プロトコル番号', 'Protocolo');
  String get payloadLabel => _t('载荷（UTF-8 文本）', '載荷（UTF-8 文字）', 'Payload (UTF-8 text)', 'ペイロード（UTF-8 テキスト）', 'Carga útil (texto UTF-8)');
  String get flagsLabel => _t('TCP 标志位', 'TCP 標誌位', 'TCP flags', 'TCP フラグ', 'Indicadores TCP');
  String get hex => _t('十六进制字节', '十六進位位元組', 'Hex bytes', '16 進バイト列', 'Bytes hex');
  String get fields => _t('头部字段', '標頭欄位', 'Header fields', 'ヘッダフィールド', 'Campos de cabecera');
  String get checksum => _t('校验和', '校驗和', 'Checksum', 'チェックサム', 'Suma de comprobación');
  String get totalLength => _t('总长度', '總長度', 'Total length', '全長', 'Longitud total');
  String get fieldName => _t('字段', '欄位', 'Field', 'フィールド', 'Campo');
  String get bits => _t('位宽', '位寬', 'Bits', 'ビット数', 'Bits');
  String get value => _t('取值', '取值', 'Value', '値', 'Valor');
  String get description => _t('说明', '說明', 'Description', '説明', 'Descripción');
  String get invalidIp => _t('源 IP 或目的 IP 无法解析', '來源 IP 或目的 IP 無法解析', 'Cannot parse source or destination IP', '送信元または宛先 IP を解析できません', 'No se puede analizar la IP de origen o destino');
  String get invalidPort => _t('端口必须在 0~65535 之间', '連接埠必須在 0~65535 之間', 'Port must be between 0 and 65535', 'ポートは 0～65535 にしてください', 'El puerto debe estar entre 0 y 65535');
  String get tooLong => _t('载荷过长，总长度不能超过 65535', '載荷過長，總長度不能超過 65535', 'Payload too long: total length cannot exceed 65535', 'ペイロードが長すぎます（全長は 65535 以下）', 'Carga demasiado larga: la longitud total no puede superar 65535');
  String get hexCopy => _t('复制十六进制', '複製十六進位', 'Copy hex', '16 進をコピー', 'Copiar hex');
}

PacketHeaderStrings get pktS => PacketHeaderStrings.current;
