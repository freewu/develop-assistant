// WebSocket 调试纯逻辑层：地址校验、心跳钳制、日志统计与文本格式化。

import 'dart:convert';

enum LogDir { send, recv, sys, error }

class LogEntry {
  const LogEntry({
    required this.id,
    required this.dir,
    required this.text,
    required this.time,
    required this.bytes,
  });

  final int id;
  final LogDir dir;
  final String text;
  final DateTime time;
  final int bytes;
}

const kHeartbeatMin = 0;
const kHeartbeatMax = 600;

/// 心跳间隔钳制到 [0, 600] 的整数（非法值回退 0 = 关闭）。
int clampHeartbeat(num? v) {
  if (v == null || !v.isFinite) return 0;
  return v.round().clamp(kHeartbeatMin, kHeartbeatMax);
}

enum WsUrlReason { empty, scheme, invalid }

class WsUrlResult {
  const WsUrlResult.ok(this.url) : ok = true, reason = null;
  const WsUrlResult.err(this.reason) : ok = false, url = null;

  final bool ok;
  final String? url;
  final WsUrlReason? reason;
}

/// 校验并规整 WebSocket 地址：
/// - http:// / https:// 自动转换为 ws:// / wss://
/// - 其它协议视为不支持，空地址 / 非法地址分别返回原因
WsUrlResult validateWsUrl(String? input) {
  var s = (input ?? '').trim();
  if (s.isEmpty) return const WsUrlResult.err(WsUrlReason.empty);
  if (RegExp(r'^https?://', caseSensitive: false).hasMatch(s)) {
    s = s.replaceFirst(RegExp(r'^http:', caseSensitive: false), 'ws:');
    s = s.replaceFirst(RegExp(r'^https:', caseSensitive: false), 'wss:');
  }
  if (!RegExp(r'^wss?://', caseSensitive: false).hasMatch(s)) {
    return const WsUrlResult.err(WsUrlReason.scheme);
  }
  final u = Uri.tryParse(s);
  if (u == null || u.host.isEmpty) {
    return const WsUrlResult.err(WsUrlReason.invalid);
  }
  return WsUrlResult.ok(u.toString());
}

/// UTF-8 字节数。
int byteLength(String text) {
  var n = 0;
  for (final rune in text.runes) {
    n += rune <= 0x7f
        ? 1
        : rune <= 0x7ff
        ? 2
        : rune <= 0xffff
        ? 3
        : 4;
  }
  return n;
}

/// JSON 美化：合法 JSON 才缩进，否则原样返回。
String formatPayload(String text, bool pretty) {
  if (!pretty) return text;
  final s = text.trim();
  if (s.isEmpty || (s[0] != '{' && s[0] != '[')) return text;
  try {
    return const JsonEncoder.withIndent('  ').convert(jsonDecode(s));
  } catch (_) {
    return text;
  }
}

class LogStat {
  const LogStat({required this.sent, required this.recv, required this.bytes});
  final int sent;
  final int recv;
  final int bytes;
}

LogStat countEntries(Iterable<LogEntry> entries) {
  var sent = 0;
  var recv = 0;
  var bytes = 0;
  for (final e in entries) {
    if (e.dir == LogDir.send) {
      sent++;
    } else if (e.dir == LogDir.recv) {
      recv++;
    }
    bytes += e.bytes;
  }
  return LogStat(sent: sent, recv: recv, bytes: bytes);
}

String _pad(int n, [int len = 2]) => n.toString().padLeft(len, '0');

/// 时间戳 → HH:mm:ss.SSS
String formatTime(DateTime ts) {
  final d = ts.toLocal();
  return '${_pad(d.hour)}:${_pad(d.minute)}:${_pad(d.second)}.${_pad(d.millisecond, 3)}';
}

String dirMark(LogDir dir) => switch (dir) {
  LogDir.send => '↑',
  LogDir.recv => '↓',
  LogDir.error => '!',
  LogDir.sys => '·',
};

/// 日志导出为文本（每行：时间 方向 内容）。
String entriesToText(Iterable<LogEntry> entries, {bool withTime = true}) {
  return entries
      .map(
        (e) =>
            '${withTime ? '[${formatTime(e.time)}] ' : ''}${dirMark(e.dir)} ${e.text}',
      )
      .join('\n');
}
