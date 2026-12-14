import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「XTEA 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kXteaLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('XTEA 加解密', '64 位分组、128 位密钥、32 轮，CBC / ECB 等模式'),
  AppLanguage.zhHant: ToolText('XTEA 加解密', '64 位分組、128 位密鑰、32 輪，CBC / ECB 等模式'),
  AppLanguage.en: ToolText('XTEA cipher', '64-bit block, 128-bit key, 32 rounds with CBC / ECB and more'),
  AppLanguage.ja: ToolText('XTEA 暗号', '64 ビットブロック・128 ビット鍵・32 ラウンド、CBC / ECB など'),
  AppLanguage.es: ToolText('Cifrado XTEA', 'Bloque de 64 bits, clave de 128 bits, 32 rondas con CBC / ECB y más'),
};
