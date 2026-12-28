import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kSudoersLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'sudoers 配置生成器',
    '按用户/组、主机与命令白名单生成 /etc/sudoers.d 片段，附风险检查与安全部署步骤',
  ),
  AppLanguage.zhHant: ToolText(
    'sudoers 設定產生器',
    '按使用者/群組、主機與指令白名單產生 /etc/sudoers.d 片段，附風險檢查與安全部署步驟',
  ),
  AppLanguage.en: ToolText(
    'sudoers config generator',
    'Generate /etc/sudoers.d snippets from user/group, hosts and command allowlists, with risk checks and safe deploy steps',
  ),
  AppLanguage.ja: ToolText(
    'sudoers 設定生成',
    'ユーザー/グループ・ホスト・コマンド許可リストから /etc/sudoers.d スニペットを生成。リスク検査と安全な適用手順付き',
  ),
  AppLanguage.es: ToolText(
    'Generador de configuración sudoers',
    'Genera fragmentos de /etc/sudoers.d desde usuario/grupo, hosts y lista blanca de comandos, con riesgos y despliegue seguro',
  ),
};
