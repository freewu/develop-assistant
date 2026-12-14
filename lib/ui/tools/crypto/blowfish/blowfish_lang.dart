import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Blowfish 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kBlowfishLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Blowfish 加解密', '8 字节分组，16/24/32 字节密钥'),
  AppLanguage.zhHant: ToolText('Blowfish 加解密', '8 位元組分組，16/24/32 位元組金鑰'),
  AppLanguage.en: ToolText('Blowfish', '8-byte block, 16/24/32-byte key'),
  AppLanguage.ja: ToolText('Blowfish 暗号', '8 バイトブロック、16/24/32 バイト鍵'),
  AppLanguage.es: ToolText('Blowfish', 'Bloque de 8 bytes, clave de 16/24/32 bytes'),
};
