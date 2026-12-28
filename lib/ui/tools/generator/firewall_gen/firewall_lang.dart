import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kFirewallLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '防火墙规则生成器',
    '按默认策略与放行规则生成 iptables / nftables 脚本，附风险检查与持久化命令',
  ),
  AppLanguage.zhHant: ToolText(
    '防火牆規則產生器',
    '按預設策略與放行規則產生 iptables / nftables 腳本，附風險檢查與持久化指令',
  ),
  AppLanguage.en: ToolText(
    'Firewall rule generator',
    'Generate iptables / nftables scripts from policy and allow rules with risk checks',
  ),
  AppLanguage.ja: ToolText(
    'ファイアウォールルール生成',
    '既定ポリシーと許可ルールから iptables / nftables スクリプトを生成。リスク検査と永続化コマンド付き',
  ),
  AppLanguage.es: ToolText(
    'Generador de reglas de firewall',
    'Genera scripts de iptables / nftables según la política y reglas de permiso, con comprobación de riesgos',
  ),
};
