import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「RC4 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kRc4Lang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('RC4 加解密', '流式加解密，任意长度密钥'),
  AppLanguage.zhHant: ToolText('RC4 加解密', '串流加解密，任意長度金鑰'),
  AppLanguage.en: ToolText('RC4', 'Stream cipher with a key of any length'),
  AppLanguage.ja: ToolText('RC4 暗号', 'ストリーム暗号、任意長の鍵'),
  AppLanguage.es: ToolText('RC4', 'Cifrado de flujo con clave de cualquier longitud'),
};
