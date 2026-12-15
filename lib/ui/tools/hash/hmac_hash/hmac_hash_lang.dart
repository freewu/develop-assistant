import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「HMAC 计算」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kHmacHashLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'HMAC 计算',
    'HMAC-MD5 / SHA-1 / SHA-2 / SHA3 / RipeMD-160，密钥可自定义',
  ),
  AppLanguage.zhHant: ToolText(
    'HMAC 計算',
    'HMAC-MD5 / SHA-1 / SHA-2 / SHA3 / RipeMD-160，密鑰可自訂',
  ),
  AppLanguage.en: ToolText(
    'HMAC calculator',
    'HMAC-MD5, SHA-1, SHA-2, SHA3 and RipeMD-160 with a custom key',
  ),
  AppLanguage.ja: ToolText(
    'HMAC 計算',
    'HMAC-MD5 / SHA-1 / SHA-2 / SHA3 / RipeMD-160、鍵は自由に指定可能',
  ),
  AppLanguage.es: ToolText(
    'Calculadora HMAC',
    'HMAC-MD5, SHA-1, SHA-2, SHA3 y RipeMD-160 con clave personalizada',
  ),
};
