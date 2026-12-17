import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class MaskNumberlineStrings {
  const MaskNumberlineStrings(this.language);

  final AppLanguage language;

  static MaskNumberlineStrings get current => MaskNumberlineStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入 IPv4 地址与前缀长度，数轴上展示父网段被当前掩码如何切分，并标出该地址在网络中的位置。',
    '輸入 IPv4 位址與前綴長度，數軸上展示父網段被目前遮罩如何切分，並標出該位址在網路中的位置。',
    'Enter an IPv4 address and prefix length to see how the current mask splits the parent network and where the IP falls.',
    'IPv4 アドレスとプレフィックス長を入力すると、現在のマスクが親ネットワークをどう分割するかと、IP の位置を数直線で表示します。',
    'Introduce una dirección IPv4 y prefijo para ver cómo la máscara divide la red padre y dónde cae la IP.',
  );
  String get ipLabel => _t('IP 地址', 'IP 位址', 'IP address', 'IP アドレス', 'Dirección IP');
  String get prefixLabel => _t('前缀长度', '前綴長度', 'Prefix length', 'プレフィックス長', 'Longitud del prefijo');
  String get invalid => _t('无法解析 IP 地址或前缀', '無法解析 IP 位址或前綴', 'Cannot parse IP address or prefix', 'IP アドレスまたはプレフィックスを解析できません', 'No se puede analizar la IP o el prefijo');
  String get currentSubnet => _t('当前子网', '目前子網', 'Current subnet', '現在のサブネット', 'Subred actual');
  String get subnetRange => _t('子网范围', '子網範圍', 'Subnet range', 'サブネット範囲', 'Rango de subred');
  String get mask => _t('掩码', '遮罩', 'Mask', 'マスク', 'Máscara');
  String get parent => _t('父网段', '父網段', 'Parent network', '親ネットワーク', 'Red padre');
  String get blockSize => _t('子网大小', '子網大小', 'Block size', 'ブロックサイズ', 'Tamaño de bloque');
  String get cutBit => _t('新增切分位', '新增切分位', 'New cut bit', '新しく分割するビット', 'Nuevo bit de corte');
  String get ones => _t('连续 1 位数', '連續 1 位數', 'Consecutive 1 bits', '連続する 1 の数', 'Bits 1 consecutivos');
  String get numberline => _t('数轴', '數軸', 'Number line', '数直線', 'Recta numérica');
  String get ipPosition => _t('当前 IP 位置', '目前 IP 位置', 'IP position', '現在の IP 位置', 'Posición de la IP');
  String get tip => _t(
    '每增加 1 位前缀，父网段被对半切分一次',
    '每增加 1 位前綴，父網段被對半切分一次',
    'Each extra prefix bit halves the parent network once',
    'プレフィックスを 1 ビット増やすたびに、親ネットワークが半分に分割されます',
    'Cada bit de prefijo adicional divide la red padre a la mitad una vez',
  );
}

MaskNumberlineStrings get maskNumberlineS => MaskNumberlineStrings.current;
