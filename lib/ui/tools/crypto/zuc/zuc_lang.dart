import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「ZUC 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kZucLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('ZUC 加解密', '祖冲之序列密码 ZUC-128 / ZUC-256，密钥流异或'),
  AppLanguage.zhHant: ToolText('ZUC 加解密', '祖沖之序列密碼 ZUC-128 / ZUC-256，密鑰流互斥或'),
  AppLanguage.en: ToolText(
    'ZUC cipher',
    'ZUC-128 / ZUC-256 stream cipher, keystream XOR',
  ),
  AppLanguage.ja: ToolText('ZUC 暗号', 'ZUC-128 / ZUC-256 ストリーム暗号、鍵ストリーム XOR'),
  AppLanguage.es: ToolText(
    'Cifrado ZUC',
    'Cifrado de flujo ZUC-128 / ZUC-256 con XOR de flujo de clave',
  ),
};
