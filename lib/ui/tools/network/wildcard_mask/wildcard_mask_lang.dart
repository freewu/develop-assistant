import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kWildcardMaskLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('通配符掩码计算器', '掩码、通配符、CIDR 三种写法互转并校验连续性。'),
  AppLanguage.zhHant: ToolText('萬用字元遮罩計算器', '遮罩、萬用字元、CIDR 三種寫法互轉並校驗連續性。'),
  AppLanguage.en: ToolText(
    'Wildcard Mask Calculator',
    'Convert between subnet mask, wildcard mask and CIDR, and verify contiguity.',
  ),
  AppLanguage.ja: ToolText(
    'ワイルドカードマスク計算',
    'サブネットマスク・ワイルドカード・CIDR を相互変換し、連続性を確認。',
  ),
  AppLanguage.es: ToolText(
    'Calculadora de máscara comodín',
    'Convierte entre máscara de subred, máscara comodín y CIDR y verifica la continuidad.',
  ),
};
