import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kSshKeyGenLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('SSH 密钥生成器', '本地生成 Ed25519 / RSA / ECDSA 密钥对'),
  AppLanguage.zhHant: ToolText('SSH 金鑰產生器', '本機產生 Ed25519 / RSA / ECDSA 金鑰對'),
  AppLanguage.en: ToolText(
    'SSH Key Generator',
    'Generate Ed25519 / RSA / ECDSA key pairs locally',
  ),
  AppLanguage.ja: ToolText(
    'SSH 鍵ジェネレーター',
    'Ed25519 / RSA / ECDSA の鍵ペアをローカルで生成',
  ),
  AppLanguage.es: ToolText(
    'Generador de claves SSH',
    'Genera pares de claves Ed25519 / RSA / ECDSA localmente',
  ),
};
