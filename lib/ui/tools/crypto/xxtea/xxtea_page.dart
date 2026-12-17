import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/app_select.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../codec/codec_bytes.dart';
import '../cipher_core.dart';
import '../crypto_strings.dart';
import '../xxtea_cipher.dart';
import 'xxtea_lang.dart';

/// XXTEA 加解密页：XXTEA 没有分组模式与填充，所以不用对称加解密工作台，
/// 只保留内容 / 密钥 / 编码三样。
class XxteaPage extends StatelessWidget {
  const XxteaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kXxteaLang);
    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: const _XxteaBody(),
    );
  }
}

class _XxteaBody extends StatefulWidget {
  const _XxteaBody();

  @override
  State<_XxteaBody> createState() => _XxteaBodyState();
}

class _XxteaBodyState extends State<_XxteaBody> {
  final TextEditingController _content = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _key = TextEditingController();

  CipherFormat _format = CipherFormat.base64;
  String? _error;

  @override
  void dispose() {
    _content.dispose();
    _result.dispose();
    _key.dispose();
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
    if (_key.text.isEmpty) {
      setState(() => _error = cryptoT.noKey);
      return;
    }
    final key = utf8.encode(_key.text);
    try {
      if (encrypt) {
        final out = xxteaEncrypt(utf8.encode(text), key);
        _result.text = switch (_format) {
          CipherFormat.hex => bytesToHex(out),
          CipherFormat.base64 => bytesToBase64(out),
        };
      } else {
        final data = switch (_format) {
          CipherFormat.hex => hexToBytes(text),
          CipherFormat.base64 => base64ToBytes(text),
        };
        final out = xxteaDecrypt(data, key);
        _result.text = utf8.decode(out, allowMalformed: true);
      }
      setState(() => _error = null);
    } on Object catch (error) {
      setState(() => _error = cryptoT.failed(describeError(error)));
    }
  }

  Future<void> _copy(String value) async {
    if (value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value));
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonoField(
          label: cryptoT.contentLabel,
          hint: cryptoT.contentHint,
          controller: _content,
          fieldKey: const Key('xxtea-input'),
          onCopy: () => _copy(_content.text),
          copyTooltip: cryptoT.copy,
          minLines: 5,
          maxLines: 12,
        ),
        const SizedBox(height: 12),
        MonoField(
          label: cryptoT.keyLabel,
          hint: cryptoT.keyHint('16'),
          controller: _key,
          fieldKey: const Key('xxtea-key'),
          onCopy: () => _copy(_key.text),
          copyTooltip: cryptoT.copy,
          minLines: 1,
          maxLines: 1,
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 168,
          child: AppSelect<CipherFormat>(
            key: const Key('xxtea-format'),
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
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ActionButton(
              key: const Key('xxtea-encrypt'),
              label: cryptoT.encrypt,
              icon: Icons.lock_outline_rounded,
              color: AppColors.primary,
              onTap: () => _run(true),
            ),
            ActionButton(
              key: const Key('xxtea-decrypt'),
              label: cryptoT.decrypt,
              icon: Icons.lock_open_rounded,
              color: AppColors.secondary,
              onTap: () => _run(false),
            ),
            TextButton.icon(
              key: const Key('xxtea-clear'),
              onPressed: _clear,
              icon: const Icon(Icons.delete_outline_rounded, size: 16),
              label: Text(cryptoT.clear),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          ErrorLine(message: _error!, lineKey: const Key('xxtea-error')),
        ],
        const SizedBox(height: 12),
        MonoField(
          label: cryptoT.resultLabel,
          hint: cryptoT.resultHint,
          controller: _result,
          fieldKey: const Key('xxtea-output'),
          onCopy: () => _copy(_result.text),
          copyTooltip: cryptoT.copy,
          minLines: 5,
          maxLines: 12,
          readOnly: true,
        ),
      ],
    );
  }
}
