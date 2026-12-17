import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kVlanPlannerLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('VLAN 规划工具', '按基础网段批量切分 VLAN 网段，生成规划表与设备配置骨架。'),
  AppLanguage.zhHant: ToolText('VLAN 規劃工具', '按基礎網段批次切分 VLAN 網段，生成規劃表與設備設定骨架。'),
  AppLanguage.en: ToolText(
    'VLAN Planner',
    'Split a base network into VLAN subnets and generate a plan plus device config skeleton.',
  ),
  AppLanguage.ja: ToolText(
    'VLAN プランナー',
    'ベースネットワークを VLAN サブネットに分割し、計画表と機器設定の骨子を生成します。',
  ),
  AppLanguage.es: ToolText(
    'Planificador VLAN',
    'Divide una red base en subredes VLAN y genera la tabla de plan y esqueleto de configuración.',
  ),
};
