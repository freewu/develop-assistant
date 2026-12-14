import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「RC5 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kRc5Lang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('RC5 加解密', 'RC5-32/12/16，8 字节分组，16 / 24 / 32 字节密钥'),
  AppLanguage.zhHant: ToolText('RC5 加解密', 'RC5-32/12/16，8 位元組分組，16 / 24 / 32 位元組密鑰'),
  AppLanguage.en: ToolText('RC5 cipher', 'RC5-32/12/16 with 8-byte blocks and 16 / 24 / 32-byte keys'),
  AppLanguage.ja: ToolText('RC5 暗号', 'RC5-32/12/16、8 バイトブロック、16 / 24 / 32 バイト鍵'),
  AppLanguage.es: ToolText('Cifrado RC5', 'RC5-32/12/16 con bloques de 8 bytes y claves de 16 / 24 / 32 bytes'),
};
