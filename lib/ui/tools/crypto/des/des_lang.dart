import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「DES 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kDesLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('DES 加解密', '8 字节密钥，5 种模式 + 5 种填充'),
  AppLanguage.zhHant: ToolText('DES 加解密', '8 位元組金鑰，5 種模式 + 5 種填充'),
  AppLanguage.en: ToolText('DES', '8-byte key, 5 modes and 5 paddings'),
  AppLanguage.ja: ToolText('DES 暗号', '8 バイト鍵、5 モード + 5 パディング'),
  AppLanguage.es: ToolText('DES', 'Clave de 8 bytes, 5 modos y 5 rellenos'),
};
