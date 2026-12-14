import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「RSA 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kRsaLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('RSA 加解密', 'RSA-OAEP + SHA-256，PEM 密钥，超长明文自动分段'),
  AppLanguage.zhHant: ToolText('RSA 加解密', 'RSA-OAEP + SHA-256，PEM 密鑰，超長明文自動分段'),
  AppLanguage.en: ToolText('RSA cipher', 'RSA-OAEP with SHA-256 and PEM keys, long input split into blocks'),
  AppLanguage.ja: ToolText('RSA 暗号', 'RSA-OAEP + SHA-256、PEM 鍵、長い平文は自動分割'),
  AppLanguage.es: ToolText('Cifrado RSA', 'RSA-OAEP con SHA-256 y claves PEM, entrada larga en bloques'),
};
