import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class SubnetToolStrings {
  const SubnetToolStrings(this.language);

  final AppLanguage language;

  static SubnetToolStrings get current => SubnetToolStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入一个 CIDR 与目标前缀（如 /24 → /26），等分为最多 1024 个子网，列出网络地址、掩码、可用范围与广播地址，可导出 CSV。',
    '輸入一個 CIDR 與目標前綴（如 /24 → /26），等分為最多 1024 個子網，列出網路位址、遮罩、可用範圍與廣播位址，可匯出 CSV。',
    'Enter a CIDR and target prefix (e.g. /24 → /26) to split into up to 1024 equal subnets with network, mask, usable range and broadcast, exportable as CSV.',
    'CIDR と目標プレフィックス（例: /24 → /26）を入力すると、最大 1024 個の等分サブネットを作成し、ネットワーク・マスク・利用可能範囲・ブロードキャストを表示します。CSV 出力にも対応。',
    'Introduce un CIDR y prefijo objetivo (p. ej. /24 → /26) para dividir en hasta 1024 subredes iguales con red, máscara, rango usable y difusión, exportable a CSV.',
  );
  String get cidrLabel => _t('CIDR', 'CIDR', 'CIDR', 'CIDR', 'CIDR');
  String get prefixLabel => _t('目标前缀', '目標前綴', 'Target prefix', '目標プレフィックス', 'Prefijo objetivo');
  String get invalidCidr => _t('CIDR 无法解析', 'CIDR 無法解析', 'Cannot parse CIDR', 'CIDR を解析できません', 'No se puede analizar el CIDR');
  String get invalidPrefix => _t('目标前缀必须是 0-32 的整数', '目標前綴必須是 0-32 的整數', 'Target prefix must be an integer 0-32', '目標プレフィックスは 0～32 の整数にしてください', 'El prefijo objetivo debe ser un entero 0-32');
  String get prefixTooSmall => _t('目标前缀不能小于原网段前缀', '目標前綴不能小於原網段前綴', 'Target prefix cannot be smaller than the base prefix', '目標プレフィックスは元のプレフィックスより小さくできません', 'El prefijo objetivo no puede ser menor que el prefijo base');
  String get tooMany => _t('子网数量超过 1024 上限', '子網數量超過 1024 上限', 'Subnet count exceeds the 1024 limit', 'サブネット数が上限 1024 を超えています', 'El número de subredes supera el límite de 1024');
  String summaryText(String base, int count, int prefix) => _t(
    '$base 划分为 $count 个 /$prefix 子网',
    '$base 劃分為 $count 個 /$prefix 子網',
    '$base split into $count /$prefix subnets',
    '$base を $count 個の /$prefix サブネットに分割',
    '$base dividido en $count subredes /$prefix',
  );
  String get index => '#';
  String get network => _t('网络地址', '網路位址', 'Network', 'ネットワーク', 'Red');
  String get prefix => _t('前缀', '前綴', 'Prefix', 'プレフィックス', 'Prefijo');
  String get mask => _t('掩码', '遮罩', 'Mask', 'マスク', 'Máscara');
  String get range => _t('可用范围', '可用範圍', 'Usable range', '利用可能範囲', 'Rango usable');
  String get broadcast => _t('广播地址', '廣播位址', 'Broadcast', 'ブロードキャスト', 'Difusión');
  String get usable => _t('可用数', '可用數', 'Usable', '利用可能数', 'Usables');
  String get exportCsv => _t('导出 CSV', '匯出 CSV', 'Export CSV', 'CSV 出力', 'Exportar CSV');
}

SubnetToolStrings get splitS => SubnetToolStrings.current;
