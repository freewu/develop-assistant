import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「TEA 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kTeaLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('TEA 加解密', '64 位分组、128 位密钥、32 轮循环，CBC / ECB 等模式'),
  AppLanguage.zhHant: ToolText('TEA 加解密', '64 位分組、128 位密鑰、32 輪循環，CBC / ECB 等模式'),
  AppLanguage.en: ToolText('TEA cipher', '64-bit block, 128-bit key, 32 cycles with CBC / ECB and more'),
  AppLanguage.ja: ToolText('TEA 暗号', '64 ビットブロック・128 ビット鍵・32 サイクル、CBC / ECB など'),
  AppLanguage.es: ToolText('Cifrado TEA', 'Bloque de 64 bits, clave de 128 bits, 32 ciclos con CBC / ECB y más'),
};
