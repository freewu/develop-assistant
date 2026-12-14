import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Punycode 域名」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kPunycodeLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Punycode 域名', '中文域名 ↔ xn-- 编码'),
  AppLanguage.zhHant: ToolText('Punycode 網域', '中文網域 ↔ xn-- 編碼'),
  AppLanguage.en: ToolText('Punycode', 'IDN domain ↔ xn-- labels'),
  AppLanguage.ja: ToolText('Punycode ドメイン', '日本語ドメイン ↔ xn-- 表記'),
  AppLanguage.es: ToolText('Punycode', 'Dominio IDN ↔ etiquetas xn--'),
};
