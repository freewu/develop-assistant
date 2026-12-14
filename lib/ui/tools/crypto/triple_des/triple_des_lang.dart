import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「3DES 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kTripleDesLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('3DES 加解密', 'Triple DES，16 或 24 字节密钥'),
  AppLanguage.zhHant: ToolText('3DES 加解密', 'Triple DES，16 或 24 位元組金鑰'),
  AppLanguage.en: ToolText('3DES', 'Triple DES with a 16 or 24-byte key'),
  AppLanguage.ja: ToolText('3DES 暗号', 'Triple DES、16 または 24 バイト鍵'),
  AppLanguage.es: ToolText('3DES', 'Triple DES con clave de 16 o 24 bytes'),
};
