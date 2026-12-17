import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_theme.dart';
import '../../widgets/app_select.dart';
import '../../widgets/tool_scaffold.dart';
import '../codec/codec_bytes.dart';
import 'cipher_core.dart';
import 'crypto_strings.dart';

/// 对称加解密工具共用的页面：内容 → 密钥 / 偏移量 → 模式 / 填充 / 编码 → 加密 / 解密。
///
/// AES、DES、3DES、RC2、Blowfish、RC4、ChaCha20 都只是 [spec] 不同，界面完全一样，
/// 所以页面本身写在这里，各工具目录里只留 `<tool>_page.dart`（传 spec 与文案）。
class CipherToolPage extends StatelessWidget {
  const CipherToolPage({
    super.key,
    required this.spec,
    required this.title,
    this.subtitle,
  });

  final CipherSpec spec;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: title,
      subtitle: subtitle,
      child: _CipherBody(spec: spec),
    );
  }
}

class _CipherBody extends StatefulWidget {
  const _CipherBody({required this.spec});

  final CipherSpec spec;

  @override
  State<_CipherBody> createState() => _CipherBodyState();
}

class _CipherBodyState extends State<_CipherBody> {
  final TextEditingController _content = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _key = TextEditingController();
  final TextEditingController _iv = TextEditingController();

  late CipherMode _mode = widget.spec.modes.first;
  late CipherPadding _padding = widget.spec.paddings.first;
  CipherFormat _format = CipherFormat.base64;

  /// 上一次操作的错误，成功时清空。
  String? _error;

  /// 当前模式需不需要 IV（ECB 不需要）。
  int? get _ivLength => widget.spec.ivLengthFor(_mode);

  @override
  void dispose() {
    _content.dispose();
    _result.dispose();
    _key.dispose();
    _iv.dispose();
    super.dispose();
  }

  void _clear() {
    _content.clear();
    _result.clear();
    setState(() => _error = null);
    FocusScope.of(context).unfocus();
  }

  void _run(bool encrypt) {
    final text = _content.text;
    if (text.trim().isEmpty) {
      setState(() => _error = cryptoT.noContent);
      return;
    }
    final key = utf8.encode(_key.text);
    if (key.isEmpty) {
      setState(() => _error = cryptoT.noKey);
      return;
    }
    final anyLength = widget.spec.anyKeyLength;
    final keyOk = anyLength
        ? key.length <= 256
        : widget.spec.keyLengths.contains(key.length);
    if (!keyOk) {
      setState(
        () => _error = cryptoT.badKey(widget.spec.keyLengthHint, key.length),
      );
      return;
    }

    final ivLength = _ivLength;
    Uint8List? iv;
    if (ivLength != null) {
      iv = _parseIv(_iv.text, ivLength);
      if (iv == null) {
        final actual = utf8.encode(_iv.text).length;
        setState(() => _error = cryptoT.badIv(ivLength, actual));
        return;
      }
    }

    try {
      final data = encrypt
          ? Uint8List.fromList(utf8.encode(text))
          : _decodeCipherText(text);
      final out = cipherProcess(
        widget.spec,
        CipherRequest(
          encrypt: encrypt,
          data: data,
          key: Uint8List.fromList(key),
          iv: iv,
          mode: _mode,
          padding: _padding,
        ),
      );
      _result.text = encrypt
          ? _encodeCipherText(out)
          : utf8.decode(out, allowMalformed: true);
      setState(() => _error = null);
    } on FormatException {
      setState(() => _error = cryptoT.badInput);
    } on Object catch (error) {
      setState(() => _error = cryptoT.failed('$error'));
    }
  }

  /// 偏移量：优先按 UTF-8 文本取字节（与 magic-tools 一致），
  /// 长度不对但恰好是等长 HEX 时按 HEX 解析。
  Uint8List? _parseIv(String text, int expected) {
    final utf8Bytes = utf8.encode(text);
    if (utf8Bytes.length == expected) return Uint8List.fromList(utf8Bytes);
    try {
      final bytes = hexToBytes(text);
      if (bytes.length == expected) return bytes;
    } on FormatException {
      return null;
    }
    return null;
  }

  Uint8List _decodeCipherText(String text) => switch (_format) {
    CipherFormat.hex => hexToBytes(text),
    CipherFormat.base64 => base64ToBytes(text),
  };

  String _encodeCipherText(Uint8List bytes) => switch (_format) {
    CipherFormat.hex => bytesToHex(bytes),
    CipherFormat.base64 => bytesToBase64(bytes),
  };

  Future<void> _copy() async {
    if (_result.text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _result.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${cryptoT.copied} ${cryptoT.resultLabel}'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CipherField(
          key: const Key('cipher-input'),
          label: cryptoT.contentLabel,
          hint: cryptoT.contentHint,
          controller: _content,
          minLines: 5,
          maxLines: 12,
        ),
        const SizedBox(height: 12),
        _keyAndIv(showIv: !spec.stream && spec.ivLength != null),
        if (!spec.stream) ...[
          const SizedBox(height: 12),
          _selects(),
        ],
        const SizedBox(height: 12),
        _actions(),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 14,
                color: AppColors.error,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  _error!,
                  key: const Key('cipher-error'),
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        _CipherField(
          key: const Key('cipher-output'),
          label: cryptoT.resultLabel,
          hint: cryptoT.resultHint,
          controller: _result,
          minLines: 5,
          maxLines: 12,
          readOnly: true,
        ),
      ],
    );
  }

  /// 密钥 + 偏移量：宽度够就并排，手机竖屏上下摆。
  Widget _keyAndIv({required bool showIv}) {
    final ivLength = _ivLength;
    final keyField = _CipherField(
      key: const Key('cipher-key'),
      label: cryptoT.keyLabel,
      hint: widget.spec.anyKeyLength
          ? cryptoT.anyKeyHint
          : cryptoT.keyHint(widget.spec.keyLengthHint),
      controller: _key,
      minLines: 1,
      maxLines: 1,
      animate: true,
    );
    if (!showIv || ivLength == null) return keyField;
    final ivField = _CipherField(
      key: const Key('cipher-iv'),
      label: cryptoT.ivLabel,
      hint: cryptoT.ivHint(ivLength),
      controller: _iv,
      minLines: 1,
      maxLines: 1,
      animate: true,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [keyField, const SizedBox(height: 12), ivField],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: keyField),
            const SizedBox(width: 12),
            Expanded(child: ivField),
          ],
        );
      },
    );
  }

  /// 模式 / 填充 / 编码下拉，一行放不下自动换行。
  Widget _selects() {
    final spec = widget.spec;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        SizedBox(
          width: 168,
          child: AppSelect<CipherMode>(
            key: const Key('cipher-mode'),
            label: cryptoT.modeLabel,
            value: _mode,
            items: spec.modes,
            labelOf: (mode) => mode.label,
            onChanged: (mode) => setState(() {
              _mode = mode;
              _error = null;
            }),
          ),
        ),
        SizedBox(
          width: 168,
          child: AppSelect<CipherPadding>(
            key: const Key('cipher-padding'),
            label: cryptoT.paddingLabel,
            value: _padding,
            items: spec.paddings,
            labelOf: (padding) => padding.label,
            onChanged: (padding) => setState(() {
              _padding = padding;
              _error = null;
            }),
          ),
        ),
        SizedBox(
          width: 168,
          child: AppSelect<CipherFormat>(
            key: const Key('cipher-format'),
            label: cryptoT.formatLabel,
            value: _format,
            items: CipherFormat.values,
            labelOf: (format) => format.label,
            onChanged: (format) => setState(() {
              _format = format;
              _error = null;
            }),
          ),
        ),
      ],
    );
  }

  Widget _actions() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.icon(
          key: const Key('cipher-encrypt'),
          onPressed: () => _run(true),
          icon: const Icon(Icons.lock_outline_rounded, size: 16),
          label: Text(cryptoT.encrypt),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            textStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              fontFamily: appTextFontFamily(context),
            ),
          ),
        ),
        FilledButton.icon(
          key: const Key('cipher-decrypt'),
          onPressed: () => _run(false),
          icon: const Icon(Icons.lock_open_rounded, size: 16),
          label: Text(cryptoT.decrypt),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.onPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            textStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              fontFamily: appTextFontFamily(context),
            ),
          ),
        ),
        IconButton(
          key: const Key('cipher-copy'),
          tooltip: cryptoT.copy,
          onPressed: _copy,
          visualDensity: VisualDensity.compact,
          iconSize: 17,
          color: AppColors.textSecondary,
          icon: const Icon(Icons.copy_rounded),
        ),
        TextButton.icon(
          key: const Key('cipher-clear'),
          onPressed: _clear,
          icon: const Icon(Icons.delete_outline_rounded, size: 16),
          label: Text(cryptoT.clear),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
          ),
        ),
      ],
    );
  }
}

/// 带标题的多行输入框；[animate] 为 true 时用单行紧凑样式（密钥 / 偏移量）。
class _CipherField extends StatelessWidget {
  const _CipherField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.minLines,
    required this.maxLines,
    this.readOnly = false,
    this.animate = false,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final int minLines;
  final int maxLines;
  final bool readOnly;

  /// 单行输入框（密钥、偏移量）用，标题与字段间距更小。
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
        ),
        SizedBox(height: animate ? 4 : 6),
        TextField(
          controller: controller,
          readOnly: readOnly,
          minLines: minLines,
          maxLines: maxLines,
          style: TextStyle(
            fontSize: 13,
            height: 1.45,
            color: AppColors.textPrimary,
            fontFamily: 'monospace',
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.surface,
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontFamily: 'monospace',
            ),
            contentPadding: EdgeInsets.fromLTRB(
              12,
              animate ? 10 : 12,
              12,
              animate ? 10 : 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}
