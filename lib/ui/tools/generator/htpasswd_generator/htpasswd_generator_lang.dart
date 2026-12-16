import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「htpasswd 生成」卡片的多语言文案。
const Map<AppLanguage, ToolText> kHtpasswdGeneratorLang =
    <AppLanguage, ToolText>{
      AppLanguage.zhHans: ToolText(
        'htpasswd 生成',
        '生成 Apache / Nginx Basic Auth 密码行',
      ),
      AppLanguage.zhHant: ToolText(
        'htpasswd 產生',
        '產生 Apache / Nginx Basic Auth 密碼行',
      ),
      AppLanguage.en: ToolText(
        'htpasswd generator',
        'Create Apache / Nginx Basic Auth password lines',
      ),
      AppLanguage.ja: ToolText(
        'htpasswd 生成',
        'Apache / Nginx Basic 認証のパスワード行を生成',
      ),
      AppLanguage.es: ToolText(
        'Generador htpasswd',
        'Genera líneas de contraseña para autenticación básica Apache / Nginx',
      ),
    };
