import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kSsNetstatParserLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'ss / netstat 输出解析',
    '粘贴 ss 或 netstat 输出，解析监听端口、连接状态与进程归属，标出暴露风险与异常连接',
  ),
  AppLanguage.zhHant: ToolText(
    'ss / netstat 輸出解析',
    '貼上 ss 或 netstat 輸出，解析監聽連接埠、連線狀態與行程歸屬，標出暴露風險與異常連線',
  ),
  AppLanguage.en: ToolText(
    'ss / netstat output parser',
    'Paste ss or netstat output to parse listening ports, connection states and process ownership, highlighting exposure risks and abnormal connections',
  ),
  AppLanguage.ja: ToolText(
    'ss / netstat 出力パーサー',
    'ss や netstat の出力を貼り付けて、待ち受けポート・接続状態・プロセスを解析し、露出リスクと異常な接続を検出',
  ),
  AppLanguage.es: ToolText(
    'Analizador de salida ss / netstat',
    'Pega la salida de ss o netstat para analizar puertos en escucha, estados de conexión y procesos, marcando riesgos de exposición y conexiones anómalas',
  ),
};
