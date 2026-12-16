import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kIptablesLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('iptables 规则', '生成与解析 iptables 命令，支持简单场景与完整规则'),
  AppLanguage.zhHant: ToolText('iptables 規則', '產生與解析 iptables 命令，支援簡單情境與完整規則'),
  AppLanguage.en: ToolText(
    'iptables rules',
    'Generate and parse iptables commands, simple scenes and full rules',
  ),
  AppLanguage.ja: ToolText('iptables ルール', 'iptables コマンドの生成と解析、簡単設定と詳細ルールに対応'),
  AppLanguage.es: ToolText(
    'Reglas de iptables',
    'Genera y analiza comandos iptables, escenarios simples y reglas completas',
  ),
};
