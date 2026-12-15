import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「KMAC 计算」卡片的多语言文案。
const Map<AppLanguage, ToolText> kValueKmacCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'KMAC 计算',
    'NIST SP 800-185 KMAC128 / KMAC256 MAC, 支持自定义 S 与 XOF',
  ),
  AppLanguage.zhHant: ToolText(
    'KMAC 計算',
    'NIST SP 800-185 KMAC128 / KMAC256 MAC, 支援自訂 S 與 XOF',
  ),
  AppLanguage.en: ToolText(
    'KMAC Calculator',
    'NIST SP 800-185 KMAC128 / KMAC256 MAC with custom S and XOF',
  ),
  AppLanguage.ja: ToolText(
    'KMAC 計算',
    'NIST SP 800-185 KMAC128 / KMAC256 MAC、カスタム S と XOF に対応',
  ),
  AppLanguage.es: ToolText(
    'Calculadora KMAC',
    'MAC KMAC128 / KMAC256 NIST SP 800-185 con S personalizada y XOF',
  ),
};
