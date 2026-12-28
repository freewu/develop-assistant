import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kSshdGenLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'sshd_config 生成器',
    '按安全基线生成 sshd_config 配置片段，并给出校验、语法检查与重载命令',
  ),
  AppLanguage.zhHant: ToolText(
    'sshd_config 產生器',
    '依安全基線產生 sshd_config 設定片段，並提供校驗、語法檢查與重載指令',
  ),
  AppLanguage.en: ToolText(
    'sshd_config Generator',
    'Generate an sshd_config snippet from security baselines with validation, syntax check and reload commands',
  ),
  AppLanguage.ja: ToolText(
    'sshd_config ジェネレーター',
    'セキュリティ基準に沿った sshd_config スニペットを生成し、検証・構文チェック・再読み込みコマンドを提示',
  ),
  AppLanguage.es: ToolText(
    'Generador de sshd_config',
    'Genera un fragmento de sshd_config con base de seguridad, validación, comprobación de sintaxis y recarga',
  ),
};
