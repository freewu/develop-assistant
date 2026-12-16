import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kWsDebugLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('WebSocket 调试', '连接 WebSocket、收发消息、记录日志与心跳'),
  AppLanguage.zhHant: ToolText('WebSocket 偵錯', '連線 WebSocket、收發訊息、記錄日誌與心跳'),
  AppLanguage.en: ToolText(
    'WebSocket Debugger',
    'Connect WebSockets, send/receive messages, log and heartbeat',
  ),
  AppLanguage.ja: ToolText(
    'WebSocket デバッガー',
    'WebSocket へ接続し、送受信・ログ・ハートビートを管理',
  ),
  AppLanguage.es: ToolText(
    'Depurador WebSocket',
    'Conecta WebSockets, envía y recibe mensajes, registra y mantiene latidos',
  ),
};
