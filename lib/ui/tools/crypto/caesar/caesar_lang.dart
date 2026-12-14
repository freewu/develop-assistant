import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「凯撒密码」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kCaesarLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('凯撒密码', '字母循环位移，大小写与其它字符原样保留'),
  AppLanguage.zhHant: ToolText('凱撒密碼', '字母循環位移，大小寫與其它字元原樣保留'),
  AppLanguage.en: ToolText('Caesar cipher', 'Shift letters mod 26, case and other chars kept'),
  AppLanguage.ja: ToolText('カエサル暗号', '英字を 26 で循環シフト、大小文字とその他の文字は保持'),
  AppLanguage.es: ToolText('Cifrado César', 'Desplaza letras mód 26, respeta mayúsculas y otros caracteres'),
};
