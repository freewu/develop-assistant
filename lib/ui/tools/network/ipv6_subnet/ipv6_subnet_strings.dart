import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class Ipv6SubnetStrings {
  const Ipv6SubnetStrings(this.language);

  final AppLanguage language;

  static Ipv6SubnetStrings get current => Ipv6SubnetStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入 IPv6 地址/前缀（可再填目标前缀划分子网），计算网络地址、地址范围、子网数量与首批子网，并给出压缩/完整写法。',
    '輸入 IPv6 位址/前綴（可再填目標前綴劃分子網），計算網路位址、位址範圍、子網數量與首批子網，並給出壓縮/完整寫法。',
    'Enter an IPv6 address/prefix (optionally with a target prefix) to compute network, range, subnet count and the first subnets in compressed and full forms.',
    'IPv6 アドレス/プレフィックス（必要なら目標プレフィックスも）を入力し、ネットワーク・範囲・サブネット数・先頭サブネットを圧縮/完全表記で表示します。',
    'Introduce una dirección/prefijo IPv6 (y un prefijo objetivo opcional) para calcular red, rango, número de subredes y las primeras subredes en formato comprimido y completo.',
  );
  String get inputLabel => _t('IPv6 地址 / 前缀', 'IPv6 位址 / 前綴', 'IPv6 address / prefix', 'IPv6 アドレス / プレフィックス', 'Dirección / prefijo IPv6');
  String get targetLabel => _t('目标前缀（留空沿用原前缀）', '目標前綴（留空沿用原前綴）', 'Target prefix (blank = same)', '目標プレフィックス（空欄なら元の値）', 'Prefijo objetivo (vacío = el mismo)');
  String get network => _t('网络地址', '網路位址', 'Network', 'ネットワーク', 'Red');
  String get networkCidr => _t('网络前缀', '網路前綴', 'Network CIDR', 'ネットワーク CIDR', 'CIDR de red');
  String get compressed => _t('压缩写法', '壓縮寫法', 'Compressed', '圧縮表記', 'Comprimida');
  String get full => _t('完整写法', '完整寫法', 'Full', '完全表記', 'Completa');
  String get prefix => _t('前缀长度', '前綴長度', 'Prefix', 'プレフィックス長', 'Prefijo');
  String get targetPrefix => _t('目标前缀', '目標前綴', 'Target prefix', '目標プレフィックス', 'Prefijo objetivo');
  String get subnetCount => _t('子网数量', '子網數量', 'Subnets', 'サブネット数', 'Subredes');
  String get totalAddresses => _t('地址总数', '位址總數', 'Total addresses', 'アドレス総数', 'Total de direcciones');
  String get range => _t('地址范围', '位址範圍', 'Range', 'アドレス範囲', 'Rango');
  String get subnetList => _t('首批子网', '首批子網', 'First subnets', '先頭サブネット', 'Primeras subredes');
  String get index => '#';
  String get cidr => 'CIDR';
  String get truncated => _t(
    '仅展示前 {n} 个子网（共 {total} 个）',
    '僅展示前 {n} 個子網（共 {total} 個）',
    'Showing first {n} subnets (of {total})',
    '先頭 {n} サブネットのみ表示（全 {total}）',
    'Mostrando las primeras {n} subredes (de {total})',
  );
  String get invalidInput => _t('无法解析 IPv6 地址/前缀', '無法解析 IPv6 位址/前綴', 'Cannot parse IPv6 address/prefix', 'IPv6 アドレス/プレフィックスを解析できません', 'No se puede analizar la dirección/prefijo IPv6');
  String get invalidTarget => _t('目标前缀必须在 0-128 之间', '目標前綴必須在 0-128 之間', 'Target prefix must be between 0 and 128', '目標プレフィックスは 0～128 にしてください', 'El prefijo objetivo debe estar entre 0 y 128');
  String get targetTooSmall => _t('目标前缀不能小于原前缀', '目標前綴不能小於原前綴', 'Target prefix cannot be smaller than input prefix', '目標プレフィックスは元のプレフィックスより小さくできません', 'El prefijo objetivo no puede ser menor que el prefijo de entrada');
}

Ipv6SubnetStrings get ipv6S => Ipv6SubnetStrings.current;
