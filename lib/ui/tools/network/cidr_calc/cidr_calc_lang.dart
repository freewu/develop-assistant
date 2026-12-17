import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kCidrCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('CIDR 计算器', 'IPv4 网段、掩码、可用主机数与地址性质'),
  AppLanguage.zhHant: ToolText('CIDR 計算器', 'IPv4 網段、遮罩、可用主機數與位址性質'),
  AppLanguage.en: ToolText(
    'CIDR Calculator',
    'IPv4 network, mask, usable hosts and address class',
  ),
  AppLanguage.ja: ToolText('CIDR 計算ツール', 'IPv4 ネットワーク・マスク・利用可能ホスト・アドレス種別'),
  AppLanguage.es: ToolText(
    'Calculadora CIDR',
    'Red IPv4, máscara, hosts usables y tipo de dirección',
  ),
};
