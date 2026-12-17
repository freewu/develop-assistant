import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kDhcpPoolLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('DHCP 地址池规划器', '校验地址池范围、网关与排除地址，计算可用地址数。'),
  AppLanguage.zhHant: ToolText('DHCP 位址池規劃器', '校驗位址池範圍、閘道與排除位址，計算可用位址數。'),
  AppLanguage.en: ToolText(
    'DHCP Pool Planner',
    'Validate pool range, gateway and exclusions, and count usable addresses.',
  ),
  AppLanguage.ja: ToolText(
    'DHCP プールプランナー',
    'プール範囲・ゲートウェイ・除外アドレスを検証し、利用可能アドレス数を計算します。',
  ),
  AppLanguage.es: ToolText(
    'Planificador de pool DHCP',
    'Valida el rango del pool, la puerta de enlace y exclusiones, y cuenta direcciones usables.',
  ),
};
