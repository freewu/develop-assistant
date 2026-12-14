import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「任意进制」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kBaseXLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('任意进制', '16 种字母表的 Base-N 互转'),
  AppLanguage.zhHant: ToolText('任意進位', '16 種字母表的 Base-N 互轉'),
  AppLanguage.en: ToolText('Base X', 'Base-N over 16 alphabets'),
  AppLanguage.ja: ToolText('任意基数', '16 種類の字母で Base-N 変換'),
  AppLanguage.es: ToolText('Base X', 'Base-N con 16 alfabetos'),
};
