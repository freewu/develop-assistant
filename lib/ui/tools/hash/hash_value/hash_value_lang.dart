import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Hash 值计算」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kHashValueLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Hash 值计算',
    'MD5 / SHA-1 / SHA-2 / SHA-3 / RipeMD-160 / SM3 一次算全',
  ),
  AppLanguage.zhHant: ToolText(
    'Hash 值計算',
    'MD5 / SHA-1 / SHA-2 / SHA-3 / RipeMD-160 / SM3 一次算完',
  ),
  AppLanguage.en: ToolText(
    'Hash calculator',
    'MD5, SHA-1, SHA-2, SHA-3, RipeMD-160 and SM3 in one go',
  ),
  AppLanguage.ja: ToolText(
    'ハッシュ計算',
    'MD5 / SHA-1 / SHA-2 / SHA-3 / RipeMD-160 / SM3 をまとめて計算',
  ),
  AppLanguage.es: ToolText(
    'Calculadora de hash',
    'MD5, SHA-1, SHA-2, SHA-3, RipeMD-160 y SM3 de una vez',
  ),
};
