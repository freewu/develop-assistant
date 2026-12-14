import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「RC6 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kRc6Lang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('RC6 加解密', 'RC6-32/20/16，16 字节分组，16 / 24 / 32 字节密钥'),
  AppLanguage.zhHant: ToolText('RC6 加解密', 'RC6-32/20/16，16 位元組分組，16 / 24 / 32 位元組密鑰'),
  AppLanguage.en: ToolText('RC6 cipher', 'RC6-32/20/16 with 16-byte blocks and 16 / 24 / 32-byte keys'),
  AppLanguage.ja: ToolText('RC6 暗号', 'RC6-32/20/16、16 バイトブロック、16 / 24 / 32 バイト鍵'),
  AppLanguage.es: ToolText('Cifrado RC6', 'RC6-32/20/16 con bloques de 16 bytes y claves de 16 / 24 / 32 bytes'),
};
