import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class WildcardMaskStrings {
  const WildcardMaskStrings(this.language);

  final AppLanguage language;

  static WildcardMaskStrings get current => WildcardMaskStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入 CIDR 前缀、点分子网掩码或通配符掩码，自动识别类型并互转；非连续 1/0 的掩码会被判为无效。',
    '輸入 CIDR 前綴、點分子網路遮罩或萬用字元遮罩，自動識別類型並互轉；非連續 1/0 的遮罩會被判為無效。',
    'Enter a CIDR prefix, dotted subnet mask or wildcard mask. The type is detected automatically; non-contiguous masks are rejected.',
    'CIDR プレフィックス、ドット表記サブネットマスク、ワイルドカードマスクを入力すると種類を自動判別して相互変換します。連続しない 1/0 は無効です。',
    'Introduce un prefijo CIDR, máscara de subred o máscara comodín. El tipo se detecta automáticamente; las máscaras no contiguas se rechazan.',
  );
  String get inputLabel => _t('输入掩码 / 通配符 / 前缀', '輸入遮罩 / 萬用字元 / 前綴', 'Enter mask / wildcard / prefix', 'マスク / ワイルドカード / プレフィックス', 'Máscara / comodín / prefijo');
  String get hint => _t('例如 24、255.255.255.0 或 0.0.0.255', '例如 24、255.255.255.0 或 0.0.0.255', 'e.g. 24, 255.255.255.0 or 0.0.0.255', '例: 24、255.255.255.0、0.0.0.255', 'p. ej. 24, 255.255.255.0 o 0.0.0.255');
  String get invalid => _t(
    '无法识别该掩码（非连续 1/0），请输入合法的 CIDR 前缀或点分掩码',
    '無法識別該遮罩（非連續 1/0），請輸入合法的 CIDR 前綴或點分遮罩',
    'Unrecognized mask (not contiguous 1/0). Enter a valid CIDR prefix or dotted mask.',
    '認識できないマスク（連続しない 1/0）です。有効な CIDR プレフィックスまたはドット表記マスクを入力してください。',
    'Máscara no reconocida (1/0 no contiguos). Introduce un prefijo CIDR o una máscara válida.',
  );
  String get kind => _t('识别类型', '識別類型', 'Detected type', '判別された種類', 'Tipo detectado');
  String get kindPrefix => _t('前缀 (CIDR)', '前綴 (CIDR)', 'Prefix (CIDR)', 'プレフィックス (CIDR)', 'Prefijo (CIDR)');
  String get kindMask => _t('子网掩码 (mask)', '子網路遮罩 (mask)', 'Subnet mask', 'サブネットマスク', 'Máscara de subred');
  String get kindWildcard => _t('通配符 (wildcard)', '萬用字元 (wildcard)', 'Wildcard', 'ワイルドカード', 'Comodín');
  String get prefix => _t('前缀长度', '前綴長度', 'Prefix length', 'プレフィックス長', 'Longitud del prefijo');
  String get mask => _t('子网掩码', '子網路遮罩', 'Subnet mask', 'サブネットマスク', 'Máscara de subred');
  String get wildcard => _t('通配符掩码', '萬用字元遮罩', 'Wildcard mask', 'ワイルドカードマスク', 'Máscara comodín');
  String get maskBinary => _t('掩码二进制', '遮罩二進位', 'Mask binary', 'マスクバイナリ', 'Máscara binaria');
  String get wildcardBinary => _t('通配符二进制', '萬用字元二進位', 'Wildcard binary', 'ワイルドカードバイナリ', 'Comodín binario');
}

WildcardMaskStrings get wildcardS => WildcardMaskStrings.current;
