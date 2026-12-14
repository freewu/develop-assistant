import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「RC2 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kRc2Lang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('RC2 加解密', 'RFC 2268，8 字节分组，16/24/32 字节密钥'),
  AppLanguage.zhHant: ToolText('RC2 加解密', 'RFC 2268，8 位元組分組，16/24/32 位元組金鑰'),
  AppLanguage.en: ToolText('RC2', 'RFC 2268, 8-byte block, 16/24/32-byte key'),
  AppLanguage.ja: ToolText('RC2 暗号', 'RFC 2268、8 バイトブロック、16/24/32 バイト鍵'),
  AppLanguage.es: ToolText('RC2', 'RFC 2268, bloque de 8 bytes, clave de 16/24/32 bytes'),
};
