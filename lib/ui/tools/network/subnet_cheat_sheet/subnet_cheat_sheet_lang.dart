import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kSubnetCheatSheetLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('子网速查表', '按前缀速查掩码、通配符与地址数，可导出 CSV。'),
  AppLanguage.zhHant: ToolText('子網路速查表', '依前綴速查遮罩、萬用字元與位址數，可匯出 CSV。'),
  AppLanguage.en: ToolText(
    'Subnet Cheat Sheet',
    'Look up mask, wildcard and address counts by prefix; export to CSV.',
  ),
  AppLanguage.ja: ToolText(
    'サブネット早見表',
    'プレフィックスごとのマスク・ワイルドカード・アドレス数を確認し、CSV 出力も可能。',
  ),
  AppLanguage.es: ToolText(
    'Tabla de subredes',
    'Consulta máscara, comodín y cantidad de direcciones por prefijo y exporta a CSV.',
  ),
};
