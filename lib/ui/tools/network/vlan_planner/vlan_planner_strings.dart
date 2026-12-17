import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class VlanPlannerStrings {
  const VlanPlannerStrings(this.language);

  final AppLanguage language;

  static VlanPlannerStrings get current => VlanPlannerStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入基础网段、起始 VLAN ID、VLAN 数量与可选目标前缀，自动划分子网生成 VLAN 规划表，可导出 CSV 或生成 Cisco / 华为配置骨架。',
    '輸入基礎網段、起始 VLAN ID、VLAN 數量與可選目標前綴，自動劃分子網生成 VLAN 規劃表，可匯出 CSV 或生成 Cisco / 華為設定骨架。',
    'Enter base network, starting VLAN ID, count and optional target prefix to split subnets and generate a VLAN plan table, exportable as CSV with Cisco / Huawei config skeletons.',
    'ベースネットワーク、開始 VLAN ID、VLAN 数、任意の目標プレフィックスを入力すると、サブネットを分割して VLAN 計画表を生成し、CSV 出力や Cisco / Huawei 設定の骨子作成に対応します。',
    'Introduce red base, VLAN ID inicial, cantidad y prefijo objetivo opcional para dividir subredes y generar la tabla de plan VLAN, exportable a CSV con esqueletos Cisco / Huawei.',
  );
  String get baseLabel => _t('基础网段', '基礎網段', 'Base network', 'ベースネットワーク', 'Red base');
  String get startLabel => _t('起始 VLAN ID', '起始 VLAN ID', 'Starting VLAN ID', '開始 VLAN ID', 'VLAN ID inicial');
  String get countLabel => _t('VLAN 数量', 'VLAN 數量', 'VLAN count', 'VLAN 数', 'Cantidad de VLAN');
  String get prefixLabel => _t('目标前缀（留空自动）', '目標前綴（留空自動）', 'Target prefix (blank = auto)', '目標プレフィックス（空欄で自動）', 'Prefijo objetivo (vacío = auto)');
  String get plan => _t('规划表', '規劃表', 'Plan table', '計画表', 'Tabla de plan');
  String get config => _t('配置骨架', '設定骨架', 'Config skeleton', '設定の骨子', 'Esqueleto de configuración');
  String get vlanId => 'VLAN';
  String get name => _t('名称', '名稱', 'Name', '名前', 'Nombre');
  String get cidr => 'CIDR';
  String get mask => _t('掩码', '遮罩', 'Mask', 'マスク', 'Máscara');
  String get range => _t('可用范围', '可用範圍', 'Usable range', '利用可能範囲', 'Rango usable');
  String get gateway => _t('网关', '閘道', 'Gateway', 'ゲートウェイ', 'Puerta de enlace');
  String get broadcast => _t('广播地址', '廣播位址', 'Broadcast', 'ブロードキャスト', 'Difusión');
  String get usable => _t('可用数', '可用數', 'Usable', '利用可能数', 'Usables');
  String get exportCsv => _t('复制 CSV', '複製 CSV', 'Copy CSV', 'CSV をコピー', 'Copiar CSV');
  String get copyConfig => _t('复制配置', '複製設定', 'Copy config', '設定をコピー', 'Copiar configuración');
  String get cisco => 'Cisco';
  String get huawei => _t('华为', '華為', 'Huawei', 'Huawei', 'Huawei');
  String get invalidCidr => _t('基础网段无法解析', '基礎網段無法解析', 'Cannot parse base network', 'ベースネットワークを解析できません', 'No se puede analizar la red base');
  String get invalidCount => _t('VLAN 数量必须是 1-256 的整数', 'VLAN 數量必須是 1-256 的整數', 'VLAN count must be an integer 1-256', 'VLAN 数は 1～256 の整数にしてください', 'La cantidad de VLAN debe ser un entero 1-256');
  String get invalidVlan => _t('起始 VLAN ID 必须在 1-4094 之间', '起始 VLAN ID 必須在 1-4094 之間', 'Starting VLAN ID must be 1-4094', '開始 VLAN ID は 1～4094 にしてください', 'El VLAN ID inicial debe estar entre 1 y 4094');
  String get vlanOverflow => _t('VLAN ID 超过 4094 上限', 'VLAN ID 超過 4094 上限', 'VLAN ID exceeds 4094', 'VLAN ID が上限 4094 を超えています', 'El VLAN ID supera 4094');
  String get invalidPrefix => _t('目标前缀必须是 0-32 的整数', '目標前綴必須是 0-32 的整數', 'Target prefix must be 0-32', '目標プレフィックスは 0～32 の整数にしてください', 'El prefijo objetivo debe ser 0-32');
  String get prefixTooSmall => _t('目标前缀不能小于原网段前缀，或地址不足', '目標前綴不能小於原網段前綴，或位址不足', 'Target prefix too small or not enough addresses', '目標プレフィックスが小さすぎるか、アドレスが不足しています', 'Prefijo objetivo demasiado pequeño o sin direcciones suficientes');
  String get notEnoughSubnets => _t('该前缀可切分的子网数量少于 VLAN 数量', '該前綴可切分的子網數量少於 VLAN 數量', 'Prefix yields fewer subnets than VLAN count', 'そのプレフィックスで分割できるサブネット数が VLAN 数より少ないです', 'El prefijo genera menos subredes que VLAN solicitadas');
  String summaryText(String base, int count, int prefix) => _t(
    '$base 划分为 $count 个 /$prefix 子网并分配 VLAN',
    '$base 劃分為 $count 個 /$prefix 子網並分配 VLAN',
    '$base split into $count /$prefix subnets assigned to VLANs',
    '$base を $count 個の /$prefix サブネットに分割し VLAN を割り当て',
    '$base dividido en $count subredes /$prefix asignadas a VLAN',
  );
}

VlanPlannerStrings get vlanPlannerS => VlanPlannerStrings.current;
