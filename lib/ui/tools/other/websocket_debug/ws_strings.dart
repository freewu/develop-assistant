import '../../../../l10n/app_language.dart';
import '../../../../l10n/app_i18n.dart';
import 'ws_core.dart';

class WsDebugStrings {
  const WsDebugStrings(this.language);

  final AppLanguage language;

  static WsDebugStrings of(AppLanguage language) => WsDebugStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '支持 ws:// 与 wss://（http/https 会自动转换）。消息支持 JSON 美化，可开启定时心跳发送。',
    '支援 ws:// 與 wss://（http/https 會自動轉換）。訊息支援 JSON 美化，可開啟定時心跳傳送。',
    'Supports ws:// and wss:// (http/https is converted automatically). Messages can be JSON-pretty-printed and sent with a heartbeat timer.',
    'ws:// と wss:// に対応（http/https は自動変換）。メッセージは JSON 整形でき、定期ハートビート送信も可能です。',
    'Admite ws:// y wss:// (http/https se convierten automáticamente). Los mensajes se pueden formatear como JSON y enviar con latido periódico.',
  );
  String get urlLabel =>
      _t('服务地址', '服務位址', 'Server URL', 'サーバー URL', 'URL del servidor');
  String get connect => _t('连接', '連線', 'Connect', '接続', 'Conectar');
  String get disconnect => _t('断开', '斷開', 'Disconnect', '切断', 'Desconectar');
  String get statusIdle => _t('未连接', '未連線', 'Idle', '未接続', 'Sin conexión');
  String get statusConnecting =>
      _t('连接中…', '連線中…', 'Connecting…', '接続中…', 'Conectando…');
  String get statusOpen => _t('已连接', '已連線', 'Open', '接続済み', 'Conectado');
  String get statusClosed => _t('已断开', '已斷開', 'Closed', '切断済み', 'Desconectado');
  String get urlEmpty => _t(
    '地址不能为空',
    '位址不能為空',
    'The URL cannot be empty',
    'アドレスは必須です',
    'La URL no puede estar vacía',
  );
  String get urlScheme => _t(
    '地址需以 ws:// 或 wss:// 开头 (http/https 会自动转换)',
    '位址需以 ws:// 或 wss:// 開頭 (http/https 會自動轉換)',
    'The URL must start with ws:// or wss:// (http/https is converted automatically)',
    'アドレスは ws:// または wss:// で始まる必要があります (http/https は自動変換)',
    'La URL debe empezar por ws:// o wss:// (http/https se convierte)',
  );
  String get urlInvalid => _t(
    '地址格式不正确',
    '位址格式不正確',
    'Invalid URL',
    'アドレスの形式が正しくありません',
    'URL no válida',
  );
  String get messageTitle => _t('发送内容', '傳送內容', 'Message', '送信内容', 'Mensaje');
  String get messageHint => _t(
    '消息内容 (点击发送按钮发送)',
    '訊息內容 (點擊傳送按鈕傳送)',
    'Message content (press Send to send)',
    'メッセージ内容（送信ボタンで送信）',
    'Contenido del mensaje (pulsa Enviar)',
  );
  String get send => _t('发送', '傳送', 'Send', '送信', 'Enviar');
  String get connectFirst =>
      _t('请先连接', '請先連線', 'Connect first', '先に接続してください', 'Conecta primero');
  String get pretty =>
      _t('JSON 美化', 'JSON 美化', 'Pretty JSON', 'JSON 整形', 'Formatear JSON');
  String get heartbeatInterval => _t(
    '心跳间隔 (秒)',
    '心跳間隔 (秒)',
    'Heartbeat interval (s)',
    'ハートビート間隔 (秒)',
    'Intervalo de latido (s)',
  );
  String get heartbeatPayload => _t(
    '心跳内容',
    '心跳內容',
    'Heartbeat payload',
    'ハートビート内容',
    'Contenido del latido',
  );
  String get heartbeatDisabled =>
      _t('0 = 关闭心跳', '0 = 關閉心跳', '0 = disabled', '0 = 無効', '0 = desactivado');
  String get logTitle => _t('日志', '日誌', 'Log', 'ログ', 'Registro');
  String get copyLog =>
      _t('复制日志', '複製日誌', 'Copy log', 'ログをコピー', 'Copiar registro');
  String get clearLog =>
      _t('清空日志', '清空日誌', 'Clear log', 'ログを消去', 'Borrar registro');
  String get autoScroll =>
      _t('自动滚动', '自動捲動', 'Auto scroll', '自動スクロール', 'Desplazamiento auto');
  String get logEmpty => _t(
    '日志为空',
    '日誌為空',
    'The log is empty',
    'ログは空です',
    'El registro está vacío',
  );
  String get copied => _t(
    '已复制到剪贴板',
    '已複製到剪貼簿',
    'Copied to clipboard',
    'クリップボードにコピーしました',
    'Copiado al portapapeles',
  );
  String get connectionOpened => _t(
    '连接已建立',
    '連線已建立',
    'Connection opened',
    '接続を確立しました',
    'Conexión establecida',
  );
  String get connectionError =>
      _t('连接出错', '連線錯誤', 'Connection error', '接続エラー', 'Error de conexión');
  String connectingTo(String url) => _t(
    '正在连接 $url …',
    '正在連線 $url …',
    'Connecting to $url …',
    '$url に接続しています…',
    'Conectando a $url …',
  );
  String closedWithCode(int? code) => _t(
    '连接已关闭 (code ${code ?? '-'})',
    '連線已關閉 (code ${code ?? '-'})',
    'Connection closed (code ${code ?? '-'})',
    '接続が閉じられました (code ${code ?? '-'})',
    'Conexión cerrada (código ${code ?? '-'})',
  );
  String sendFailed(String msg) => _t(
    '发送失败: $msg',
    '傳送失敗: $msg',
    'Send failed: $msg',
    '送信失敗: $msg',
    'Error al enviar: $msg',
  );
  String statText(int sent, int recv, int bytes) => _t(
    '发送 $sent / 接收 $recv / 合计 $bytes 字节',
    '傳送 $sent / 接收 $recv / 合計 $bytes 位元組',
    '$sent sent / $recv received / $bytes bytes',
    '送信 $sent / 受信 $recv / 合計 $bytes バイト',
    '$sent enviados / $recv recibidos / $bytes bytes',
  );
  String urlError(WsUrlReason reason) => switch (reason) {
    WsUrlReason.empty => urlEmpty,
    WsUrlReason.scheme => urlScheme,
    WsUrlReason.invalid => urlInvalid,
  };
}

WsDebugStrings get wsS => WsDebugStrings.of(appLanguage);
