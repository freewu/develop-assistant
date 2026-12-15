import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「HKDF 派生密钥」卡片的多语言文案。
const Map<AppLanguage, ToolText> kValueHkdfCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'HKDF 派生密钥',
    'RFC 5869 HKDF：从 IKM / Salt / Info 派生密钥',
  ),
  AppLanguage.zhHant: ToolText(
    'HKDF 派生金鑰',
    'RFC 5869 HKDF：從 IKM / Salt / Info 派生金鑰',
  ),
  AppLanguage.en: ToolText(
    'HKDF Key Derivation',
    'RFC 5869 HKDF: derive keys from IKM / Salt / Info',
  ),
  AppLanguage.ja: ToolText(
    'HKDF 鍵導出',
    'RFC 5869 HKDF：IKM / Salt / Info から鍵を導出',
  ),
  AppLanguage.es: ToolText(
    'Derivación HKDF',
    'HKDF RFC 5869: deriva claves desde IKM / Salt / Info',
  ),
};
