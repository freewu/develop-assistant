import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kSystemdGenLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Systemd Unit 生成器',
    '按表单生成 .service 文件与安装命令，含依赖、重启策略、环境变量与资源限制。',
  ),
  AppLanguage.zhHant: ToolText(
    'Systemd Unit 產生器',
    '依表單產生 .service 檔案與安裝指令，包含相依性、重啟策略、環境變數與資源限制。',
  ),
  AppLanguage.en: ToolText(
    'Systemd Unit Generator',
    'Generate a .service unit file and install commands with dependencies, restart policy, environment variables and resource limits.',
  ),
  AppLanguage.ja: ToolText(
    'Systemd Unit ジェネレーター',
    'フォームから .service ファイルとインストールコマンドを生成。依存関係、再起動ポリシー、環境変数、リソース制限に対応。',
  ),
  AppLanguage.es: ToolText(
    'Generador de Systemd Unit',
    'Genera un archivo .service y comandos de instalación con dependencias, política de reinicio, variables de entorno y límites de recursos.',
  ),
};
