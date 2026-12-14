import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Basic Auth」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kBasicAuthLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Basic Auth', '凭据 ↔ Authorization 请求头'),
  AppLanguage.zhHant: ToolText('Basic Auth', '憑證 ↔ Authorization 標頭'),
  AppLanguage.en: ToolText('Basic Auth', 'Credentials ↔ Authorization header'),
  AppLanguage.ja: ToolText('Basic Auth', '認証情報 ↔ Authorization ヘッダー'),
  AppLanguage.es: ToolText(
    'Basic Auth',
    'Credenciales ↔ cabecera Authorization',
  ),
};
