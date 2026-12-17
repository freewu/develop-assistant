import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class MaskBinaryStrings {
  const MaskBinaryStrings(this.language);

  final AppLanguage language;

  static MaskBinaryStrings get current => MaskBinaryStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '把 CIDR 展开成 32 位色块，逐位对照 IP、掩码与网络地址；点击任意位即可把前缀改为该位。',
    '把 CIDR 展開成 32 位色塊，逐位對照 IP、遮罩與網路位址；點擊任意位即可把前綴改為該位。',
    'Expand a CIDR into 32 bit blocks to compare IP, mask and network bits; click any bit to use it as the prefix length.',
    'CIDR を 32 ビットのブロックに展開し、IP・マスク・ネットワークをビット単位で比較。ビットをクリックするとその位置がプレフィックスになります。',
    'Expande un CIDR en 32 bloques para comparar IP, máscara y red; haz clic en un bit para usar esa longitud de prefijo.',
  );
  String get inputLabel => _t('输入 CIDR', '輸入 CIDR', 'Enter CIDR', 'CIDR を入力', 'Introduce CIDR');
  String get invalid => _t('无法解析 CIDR', '無法解析 CIDR', 'Cannot parse CIDR', 'CIDR を解析できません', 'No se puede analizar el CIDR');
  String get clickHint => _t(
    '点击下方掩码位可切换前缀长度',
    '點擊下方遮罩位可切換前綴長度',
    'Click a bit below to change the prefix length',
    '下のビットをクリックしてプレフィックス長を変更',
    'Haz clic en un bit para cambiar la longitud del prefijo',
  );
  String get networkBits => _t('网络位', '網路位', 'Network bits', 'ネットワークビット', 'Bits de red');
  String get hostBits => _t('主机位', '主機位', 'Host bits', 'ホストビット', 'Bits de host');
  String get prefix => _t('前缀', '前綴', 'Prefix', 'プレフィックス', 'Prefijo');
  String get network => _t('网络地址', '網路位址', 'Network', 'ネットワーク', 'Red');
  String get broadcast => _t('广播地址', '廣播位址', 'Broadcast', 'ブロードキャスト', 'Difusión');
  String get mask => _t('子网掩码', '子網路遮罩', 'Mask', 'マスク', 'Máscara');
  String get wildcard => _t('通配符掩码', '萬用字元遮罩', 'Wildcard', 'ワイルドカード', 'Comodín');
  String get ipBinary => _t('IP 二进制', 'IP 二進位', 'IP binary', 'IP バイナリ', 'Binario IP');
  String get maskBinary => _t('掩码二进制', '遮罩二進位', 'Mask binary', 'マスクバイナリ', 'Binario de máscara');
  String get networkBinary => _t('网络二进制', '網路二進位', 'Network binary', 'ネットワークバイナリ', 'Binario de red');
  String bitTip(int n, int p) => _t('点击位 $n 设置为 /$p', '點擊位 $n 設定為 /$p', 'Click bit $n to set /$p', 'ビット $n をクリックして /$p に設定', 'Haz clic en el bit $n para fijar /$p');
}

MaskBinaryStrings get maskBinaryS => MaskBinaryStrings.current;
