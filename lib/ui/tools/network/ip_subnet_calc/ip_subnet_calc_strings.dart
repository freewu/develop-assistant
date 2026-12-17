import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class IpSubnetCalcStrings {
  const IpSubnetCalcStrings(this.language);

  final AppLanguage language;

  static IpSubnetCalcStrings get current => IpSubnetCalcStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '支持 IP/前缀 或 纯 IP + 掩码两种输入方式；掩码可写前缀长度（24、/24）或点分掩码（255.255.255.0）。',
    '支援 IP/前綴 或 純 IP + 遮罩兩種輸入方式；遮罩可寫前綴長度（24、/24）或點分遮罩（255.255.255.0）。',
    'Use IP/prefix or plain IP plus mask. Mask accepts prefix length (24, /24) or dotted mask (255.255.255.0).',
    'IP/プレフィックス、または IP + マスクの 2 通りに対応。マスクは 24、/24、255.255.255.0 の形式で入力できます。',
    'Usa IP/prefijo o IP + máscara. La máscara admite longitud de prefijo (24, /24) o máscara con puntos (255.255.255.0).',
  );
  String get inputLabel => _t('IP 地址 / CIDR', 'IP 位址 / CIDR', 'IP address / CIDR', 'IP アドレス / CIDR', 'Dirección IP / CIDR');
  String get maskLabel => _t('子网掩码 / 前缀', '子網路遮罩 / 前綴', 'Subnet mask / prefix', 'サブネットマスク / プレフィックス', 'Máscara de subred / prefijo');
  String get inputHint => _t('例如 192.168.1.10 或 192.168.1.10/24', '例如 192.168.1.10 或 192.168.1.10/24', 'e.g. 192.168.1.10 or 192.168.1.10/24', '例: 192.168.1.10 または 192.168.1.10/24', 'p. ej. 192.168.1.10 o 192.168.1.10/24');
  String get maskHint => _t('例如 24 或 255.255.255.0', '例如 24 或 255.255.255.0', 'e.g. 24 or 255.255.255.0', '例: 24 または 255.255.255.0', 'p. ej. 24 o 255.255.255.0');
  String get invalid => _t(
    '无法解析该 IP / 掩码，请输入合法 IPv4 地址与前缀 (0-32) 或点分掩码',
    '無法解析該 IP / 遮罩，請輸入合法 IPv4 位址與前綴 (0-32) 或點分遮罩',
    'Cannot parse that IP / mask. Enter a valid IPv4 address and prefix (0–32) or dotted mask.',
    'IP / マスクを解析できません。有効な IPv4 アドレスとプレフィックス (0-32) またはドット表記マスクを入力してください。',
    'No se puede analizar la IP / máscara. Introduce una IPv4 válida y prefijo (0-32) o máscara con puntos.',
  );
  String get ipAddress => _t('IP 地址', 'IP 位址', 'IP address', 'IP アドレス', 'Dirección IP');
  String get network => _t('网络地址', '網路位址', 'Network address', 'ネットワークアドレス', 'Dirección de red');
  String get broadcast => _t('广播地址', '廣播位址', 'Broadcast address', 'ブロードキャストアドレス', 'Dirección de difusión');
  String get mask => _t('子网掩码', '子網路遮罩', 'Subnet mask', 'サブネットマスク', 'Máscara de subred');
  String get wildcard => _t('通配符掩码', '萬用字元遮罩', 'Wildcard mask', 'ワイルドカードマスク', 'Máscara comodín');
  String get prefix => _t('前缀长度', '前綴長度', 'Prefix length', 'プレフィックス長', 'Longitud del prefijo');
  String get usableRange => _t('可用主机范围', '可用主機範圍', 'Usable host range', '利用可能ホスト範囲', 'Rango de hosts usables');
  String get total => _t('地址总数', '位址總數', 'Total addresses', 'アドレス総数', 'Total de direcciones');
  String get usable => _t('可用主机数', '可用主機數', 'Usable hosts', '利用可能ホスト数', 'Hosts usables');
  String get networkClass => _t('地址类别', '位址類別', 'Address class', 'アドレスクラス', 'Clase de dirección');
  String get maskBits => _t('掩码位', '遮罩位', 'Mask bits', 'マスクビット', 'Bits de máscara');
  String get networkBits => _t('网络二进制', '網路二進位', 'Network binary', 'ネットワークバイナリ', 'Binario de red');
  String get broadcastBits => _t('广播二进制', '廣播二進位', 'Broadcast binary', 'ブロードキャストバイナリ', 'Binario de difusión');
  String get copyResult => _t('复制结果', '複製結果', 'Copy result', '結果をコピー', 'Copiar resultado');
}

IpSubnetCalcStrings get ipSubnetS => IpSubnetCalcStrings.current;
