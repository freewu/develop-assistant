import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class SubnetBitsStrings {
  const SubnetBitsStrings(this.language);

  final AppLanguage language;

  static SubnetBitsStrings get current => SubnetBitsStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入 IPv4 或 IPv6 地址（可带前缀），逐位展示地址二进制，并高亮网络位与主机位。',
    '輸入 IPv4 或 IPv6 位址（可帶前綴），逐位展示位址二進位，並高亮網路位與主機位。',
    'Enter an IPv4/IPv6 address (prefix optional) to see every bit, with network and host bits highlighted.',
    'IPv4/IPv6 アドレス（プレフィックス任意）を入力すると、全ビットを表示しネットワークビットとホストビットを色分けします。',
    'Introduce una dirección IPv4/IPv6 (prefijo opcional) para ver cada bit, con bits de red y de host resaltados.',
  );
  String get inputLabel =>
      _t('输入 IPv4/IPv6 地址（可带前缀）', '輸入 IPv4/IPv6 位址（可帶前綴）', 'Enter IPv4/IPv6 address (prefix optional)', 'IPv4/IPv6 アドレス（プレフィックス任意）', 'Dirección IPv4/IPv6 (prefijo opcional)');
  String get invalid => _t(
    '无法解析该地址，请输入合法 IPv4 或 IPv6 地址',
    '無法解析該位址，請輸入合法 IPv4 或 IPv6 位址',
    'Cannot parse the address. Enter a valid IPv4 or IPv6 address.',
    'アドレスを解析できません。有効な IPv4/IPv6 アドレスを入力してください。',
    'No se puede analizar la dirección. Introduce una dirección IPv4/IPv6 válida.',
  );
  String get family => _t('地址族', '位址族', 'Family', 'アドレスファミリ', 'Familia');
  String get address => _t('地址', '位址', 'Address', 'アドレス', 'Dirección');
  String get network => _t('网络地址', '網路位址', 'Network', 'ネットワークアドレス', 'Red');
  String get prefix => _t('前缀长度', '前綴長度', 'Prefix', 'プレフィックス長', 'Prefijo');
  String get totalBits => _t('总位数', '總位數', 'Total bits', 'ビット数', 'Bits totales');
  String get networkBits => _t('网络位', '網路位', 'Network bits', 'ネットワークビット', 'Bits de red');
  String get hostBits => _t('主机位', '主機位', 'Host bits', 'ホストビット', 'Bits de host');
  String get networkLegend => _t('网络位高亮', '網路位高亮', 'Network bits highlighted', 'ネットワークビットを強調', 'Bits de red resaltados');
  String get addressBinary => _t('地址二进制', '位址二進位', 'Address binary', 'アドレスバイナリ', 'Binario de la dirección');
  String get networkBinary => _t('网络二进制', '網路二進位', 'Network binary', 'ネットワークバイナリ', 'Binario de la red');
  String get bit => _t('位', '位', 'bit', 'ビット', 'bit');
}

SubnetBitsStrings get subnetBitsS => SubnetBitsStrings.current;
