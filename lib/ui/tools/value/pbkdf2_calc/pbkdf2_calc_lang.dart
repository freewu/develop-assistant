import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「PBKDF2 派生密钥」卡片的多语言文案。
const Map<AppLanguage, ToolText> kValuePbkdf2CalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'PBKDF2 派生密钥',
    'PBKDF2-HMAC 支持 MD5 / SHA-1 / SHA-2 / SHA3 / RipeMD-160',
  ),
  AppLanguage.zhHant: ToolText(
    'PBKDF2 派生金鑰',
    'PBKDF2-HMAC 支援 MD5 / SHA-1 / SHA-2 / SHA3 / RipeMD-160',
  ),
  AppLanguage.en: ToolText(
    'PBKDF2 Key Derivation',
    'PBKDF2-HMAC with MD5 / SHA-1 / SHA-2 / SHA3 / RIPEMD-160',
  ),
  AppLanguage.ja: ToolText(
    'PBKDF2 鍵導出',
    'PBKDF2-HMAC（MD5 / SHA-1 / SHA-2 / SHA3 / RIPEMD-160 対応）',
  ),
  AppLanguage.es: ToolText(
    'Derivación PBKDF2',
    'PBKDF2-HMAC con MD5 / SHA-1 / SHA-2 / SHA3 / RIPEMD-160',
  ),
};
