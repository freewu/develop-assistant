import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Scrypt 派生密钥」卡片的多语言文案。
const Map<AppLanguage, ToolText> kValueScryptCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Scrypt 派生密钥',
    'RFC 7914 scrypt：口令 + 盐 + N / r / p 派生密钥',
  ),
  AppLanguage.zhHant: ToolText(
    'Scrypt 派生金鑰',
    'RFC 7914 scrypt：口令 + 鹽 + N / r / p 派生金鑰',
  ),
  AppLanguage.en: ToolText(
    'Scrypt Key Derivation',
    'RFC 7914 scrypt: derive keys from password + salt + N / r / p',
  ),
  AppLanguage.ja: ToolText(
    'Scrypt 鍵導出',
    'RFC 7914 scrypt：パスワード + ソルト + N / r / p で鍵を導出',
  ),
  AppLanguage.es: ToolText(
    'Derivación Scrypt',
    'scrypt RFC 7914: deriva claves con contraseña + sal + N / r / p',
  ),
};
