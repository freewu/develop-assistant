import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Cisco Type 7」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kCiscoType7Lang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Cisco Type 7', 'Cisco IOS 密码 Type 7：公开密钥表 XOR，仅供老设备互操作'),
  AppLanguage.zhHant: ToolText('Cisco Type 7', 'Cisco IOS 密碼 Type 7：公開密鑰表 XOR，僅供舊設備互通'),
  AppLanguage.en: ToolText('Cisco type 7', 'Cisco IOS type 7 passwords: XOR with a public key, interop only'),
  AppLanguage.ja: ToolText('Cisco Type 7', 'Cisco IOS の Type 7 パスワード：公開鍵表との XOR（相互接続用）'),
  AppLanguage.es: ToolText('Cisco Type 7', 'Contraseñas Cisco IOS tipo 7: XOR con clave pública, solo interoperabilidad'),
};
