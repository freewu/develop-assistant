import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「维吉尼亚密码」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kVigenereLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('维吉尼亚密码', '多表替换，密钥字母循环决定位移'),
  AppLanguage.zhHant: ToolText('維吉尼亞密碼', '多表替換，密鑰字母循環決定位移'),
  AppLanguage.en: ToolText('Vigenère cipher', 'Polyalphabetic shift keyed by a letter key'),
  AppLanguage.ja: ToolText('ヴィジュネル暗号', '鍵の文字で循環的にシフトする多表式暗号'),
  AppLanguage.es: ToolText('Cifrado Vigenère', 'Sustitución polialfabética con clave de letras'),
};
