import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「SM9 标识密码」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kSm9Lang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('SM9 标识密码', '国密 GM/T 0044，基于标识的加解密与签名'),
  AppLanguage.zhHant: ToolText('SM9 標識密碼', '國密 GM/T 0044，基於標識的加解密與簽名'),
  AppLanguage.en: ToolText(
    'SM9 identity cipher',
    'Chinese GM/T 0044 identity-based encryption and signatures',
  ),
  AppLanguage.ja: ToolText('SM9 識別暗号', '中国標準 GM/T 0044、識別子ベースの暗号化と署名'),
  AppLanguage.es: ToolText(
    'Cifrado de identidad SM9',
    'Estándar chino GM/T 0044: cifrado y firma basados en identidad',
  ),
};
