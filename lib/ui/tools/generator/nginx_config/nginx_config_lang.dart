import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kNginxConfigLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('nginx 配置', '生成可直接放入 vhost 目录的 nginx 站点配置'),
  AppLanguage.zhHant: ToolText('nginx 設定', '產生可直接放入 vhost 目錄的 nginx 站點設定'),
  AppLanguage.en: ToolText(
    'nginx config',
    'Generate an nginx site config ready for the vhost directory',
  ),
  AppLanguage.ja: ToolText('nginx 設定', 'vhost ディレクトリに置ける nginx サイト設定を生成'),
  AppLanguage.es: ToolText(
    'Configuración nginx',
    'Genera una configuración de sitio nginx lista para el directorio vhost',
  ),
};
