import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「BCD 码」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kBcdLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('BCD 码', '8421 / 5421 / 余3 等六种码型'),
  AppLanguage.zhHant: ToolText('BCD 碼', '8421 / 5421 / 餘3 等六種碼型'),
  AppLanguage.en: ToolText(
    'BCD code',
    'Six flavors incl. 8421, 5421 and Excess-3',
  ),
  AppLanguage.ja: ToolText('BCD コード', '8421 / 5421 / エクセス3 など 6 種'),
  AppLanguage.es: ToolText(
    'Código BCD',
    'Seis variantes: 8421, 5421, Exceso-3…',
  ),
};
