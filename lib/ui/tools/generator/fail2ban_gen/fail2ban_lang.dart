import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kFail2banLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'fail2ban 配置生成器',
    '按 sshd / Nginx 等 Jail 与封禁策略生成 jail.local，附风险检查、验证与解封命令',
  ),
  AppLanguage.zhHant: ToolText(
    'fail2ban 設定產生器',
    '按 sshd / Nginx 等 Jail 與封禁策略產生 jail.local，附風險檢查、驗證與解封指令',
  ),
  AppLanguage.en: ToolText(
    'fail2ban config generator',
    'Generate jail.local from sshd / Nginx jails and ban policy, with risk checks, verification and unban commands',
  ),
  AppLanguage.ja: ToolText(
    'fail2ban 設定生成',
    'sshd / Nginx などの Jail とブロック方針から jail.local を生成。リスク検査・検証・解除コマンド付き',
  ),
  AppLanguage.es: ToolText(
    'Generador de configuración fail2ban',
    'Genera jail.local a partir de jails sshd / Nginx y política de bloqueo, con riesgos, verificación y desbloqueo',
  ),
};
