import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../other_common.dart';
import 'ws_core.dart';
import 'ws_lang.dart';
import 'ws_strings.dart';

enum _WsStatus { idle, connecting, open, closed }

class WsDebugPage extends StatefulWidget {
  const WsDebugPage({super.key});

  @override
  State<WsDebugPage> createState() => _WsDebugPageState();
}

class _WsDebugPageState extends State<WsDebugPage> {
  final _urlCtrl = TextEditingController(text: 'ws://localhost:8080');
  final _msgCtrl = TextEditingController();
  final _hbCtrl = TextEditingController(text: '0');
  final _hbPayloadCtrl = TextEditingController(text: 'ping');
  final _logScroll = ScrollController();
  final List<LogEntry> _entries = [];
  int _seq = 0;
  _WsStatus _status = _WsStatus.idle;
  bool _pretty = true;
  bool _autoScroll = true;
  String? _urlError;
  WebSocket? _socket;
  Timer? _hbTimer;

  @override
  void dispose() {
    _hbTimer?.cancel();
    final sock = _socket;
    _socket = null;
    if (sock != null) {
      try {
        sock.close();
      } catch (_) {}
    }
    _urlCtrl.dispose();
    _msgCtrl.dispose();
    _hbCtrl.dispose();
    _hbPayloadCtrl.dispose();
    _logScroll.dispose();
    super.dispose();
  }

  void _notice(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _push(LogDir dir, String text) {
    if (!mounted) return;
    setState(() {
      _seq += 1;
      _entries.add(
        LogEntry(
          id: _seq,
          dir: dir,
          text: text,
          time: DateTime.now(),
          bytes: byteLength(text),
        ),
      );
    });
    if (_autoScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_logScroll.hasClients) return;
        _logScroll.jumpTo(_logScroll.position.maxScrollExtent);
      });
    }
  }

  String _toText(dynamic data) {
    if (data is String) return data;
    if (data is List<int>) {
      return utf8.decode(data, allowMalformed: true);
    }
    return data.toString();
  }

  int get _heartbeatSeconds =>
      clampHeartbeat(int.tryParse(_hbCtrl.text.trim()));

  void _syncHeartbeat() {
    _hbTimer?.cancel();
    _hbTimer = null;
    if (_status != _WsStatus.open) return;
    final sec = _heartbeatSeconds;
    if (sec <= 0) return;
    _hbTimer = Timer.periodic(Duration(seconds: sec), (_) {
      _send(_hbPayloadCtrl.text, silent: true);
    });
  }

  Future<void> _connect() async {
    if (_status == _WsStatus.connecting || _status == _WsStatus.open) return;
    final s = wsS;
    final v = validateWsUrl(_urlCtrl.text);
    if (!v.ok) {
      setState(() => _urlError = s.urlError(v.reason!));
      return;
    }
    final url = v.url!;
    setState(() {
      _urlError = null;
      _urlCtrl.text = url;
      _status = _WsStatus.connecting;
    });
    _push(LogDir.sys, s.connectingTo(url));
    try {
      final sock = await WebSocket.connect(url);
      if (!mounted) {
        await sock.close();
        return;
      }
      _socket = sock;
      setState(() => _status = _WsStatus.open);
      _push(LogDir.sys, s.connectionOpened);
      _syncHeartbeat();
      sock.listen(
        (data) {
          _push(LogDir.recv, formatPayload(_toText(data), _pretty));
        },
        onError: (_) {
          _push(LogDir.error, wsS.connectionError);
        },
        onDone: () {
          final code = sock.closeCode;
          if (_socket == sock) {
            _socket = null;
            _hbTimer?.cancel();
            _hbTimer = null;
            if (mounted) {
              setState(() => _status = _WsStatus.closed);
            }
            _push(LogDir.sys, wsS.closedWithCode(code));
          }
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = _WsStatus.closed);
      _push(LogDir.error, e.toString());
    }
  }

  void _disconnect() {
    if (_status != _WsStatus.open && _status != _WsStatus.connecting) return;
    _hbTimer?.cancel();
    _hbTimer = null;
    final sock = _socket;
    if (mounted) {
      setState(() => _status = _WsStatus.closed);
    }
    if (sock != null) {
      try {
        sock.close();
      } catch (_) {}
    }
  }

  void _send(String payload, {bool silent = false}) {
    final sock = _socket;
    if (sock == null || _status != _WsStatus.open) {
      if (!silent) _notice(wsS.connectFirst);
      return;
    }
    try {
      sock.add(payload);
      _push(LogDir.send, payload);
    } catch (e) {
      _push(LogDir.error, wsS.sendFailed(e.toString()));
    }
  }

  void _copyLog() {
    final s = wsS;
    if (_entries.isEmpty) {
      _notice(s.logEmpty);
      return;
    }
    copyOtherText(context, entriesToText(_entries), s.copied);
  }

  @override
  Widget build(BuildContext context) {
    final s = wsS;
    final t = toolText(kWsDebugLang);
    final stat = countEntries(_entries);
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OtherBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledField(
                  label: s.urlLabel,
                  child: ToolField(
                    fieldKey: const Key('ws-url'),
                    controller: _urlCtrl,
                    hint: 'ws://localhost:8080',
                    onChanged: (_) {
                      if (_urlError != null) setState(() => _urlError = null);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ActionButton(
                      key: const Key('ws-connect'),
                      label: s.connect,
                      icon: Icons.link_rounded,
                      color: AppColors.primary,
                      onTap: _connect,
                    ),
                    ActionButton(
                      key: const Key('ws-disconnect'),
                      label: s.disconnect,
                      icon: Icons.link_off_rounded,
                      color: AppColors.error,
                      onTap: _disconnect,
                    ),
                    _statusBadge(s),
                  ],
                ),
                if (_urlError != null) ...[
                  const SizedBox(height: 8),
                  ErrorLine(
                    message: _urlError!,
                    lineKey: const Key('ws-url-error'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(s.messageTitle),
                LabeledField(
                  label: s.messageTitle,
                  child: ToolField(
                    fieldKey: const Key('ws-message'),
                    controller: _msgCtrl,
                    hint: s.messageHint,
                    maxLines: 6,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ActionButton(
                      key: const Key('ws-send'),
                      label: s.send,
                      icon: Icons.send_rounded,
                      color: AppColors.primary,
                      onTap: () => _send(_msgCtrl.text),
                    ),
                    FilterChip(
                      key: const Key('ws-pretty'),
                      label: Text(s.pretty),
                      selected: _pretty,
                      onSelected: (v) => setState(() => _pretty = v),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(
                      width: 120,
                      child: LabeledField(
                        label: s.heartbeatInterval,
                        child: ToolField(
                          fieldKey: const Key('ws-heartbeat'),
                          controller: _hbCtrl,
                          hint: '0',
                          keyboardType: TextInputType.number,
                          onChanged: (_) {
                            setState(() {});
                            _syncHeartbeat();
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LabeledField(
                        label: s.heartbeatPayload,
                        child: ToolField(
                          fieldKey: const Key('ws-heartbeat-payload'),
                          controller: _hbPayloadCtrl,
                          hint: 'ping',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Text(
                        s.heartbeatDisabled,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OtherSectionTitle(s.logTitle),
                    Text(
                      s.statText(stat.sent, stat.recv, stat.bytes),
                      key: const Key('ws-stat'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ActionButton(
                      key: const Key('ws-copy-log'),
                      label: s.copyLog,
                      icon: Icons.copy_rounded,
                      color: AppColors.secondary,
                      onTap: _copyLog,
                    ),
                    ActionButton(
                      key: const Key('ws-clear-log'),
                      label: s.clearLog,
                      icon: Icons.clear_rounded,
                      color: AppColors.error,
                      onTap: () => setState(_entries.clear),
                    ),
                    FilterChip(
                      key: const Key('ws-auto-scroll'),
                      label: Text(s.autoScroll),
                      selected: _autoScroll,
                      onSelected: (v) => setState(() => _autoScroll = v),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  key: const Key('ws-log'),
                  height: 260,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: _entries.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            s.logEmpty,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _logScroll,
                          itemCount: _entries.length,
                          itemBuilder: (_, i) => _entryRow(_entries[i]),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(WsDebugStrings s) {
    final (text, color) = switch (_status) {
      _WsStatus.idle => (s.statusIdle, AppColors.textSecondary),
      _WsStatus.connecting => (s.statusConnecting, AppColors.warning),
      _WsStatus.open => (s.statusOpen, AppColors.primary),
      _WsStatus.closed => (s.statusClosed, AppColors.error),
    };
    return Container(
      key: const Key('ws-status'),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _entryRow(LogEntry e) {
    final color = switch (e.dir) {
      LogDir.send => AppColors.primary,
      LogDir.recv => AppColors.secondary,
      LogDir.error => AppColors.error,
      LogDir.sys => AppColors.textSecondary,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            formatTime(e.time),
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
          const SizedBox(width: 6),
          Text(
            dirMark(e.dir),
            style: TextStyle(
              color: color,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: SelectableText(
              e.text,
              style: TextStyle(
                color: e.dir == LogDir.error
                    ? AppColors.error
                    : AppColors.textPrimary,
                fontSize: 12.5,
                height: 1.45,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
