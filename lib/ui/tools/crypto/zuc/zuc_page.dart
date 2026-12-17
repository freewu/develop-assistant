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
import '../zuc_cipher.dart';
import 'zuc_lang.dart';

/// ZUC 支持的两种参数集。
enum ZucAlgorithm {
  zuc128,
  zuc256;

  String get label => switch (this) {
    ZucAlgorithm.zuc128 => 'ZUC-128',
    ZucAlgorithm.zuc256 => 'ZUC-256',
  };

  int get keyBytes => this == ZucAlgorithm.zuc128 ? 16 : 32;

  int get ivBytes => this == ZucAlgorithm.zuc128 ? 16 : 23;
}

/// 祖冲之序列密码（ZUC）加解密页。
class ZucPage extends StatelessWidget {
  const ZucPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kZucLang);
    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: const _ZucBody(),
    );
  }
}

class _ZucBody extends StatefulWidget {
  const _ZucBody();

  @override
  State<_ZucBody> createState() => _ZucBodyState();
}

class _ZucBodyState extends State<_ZucBody> {
  final TextEditingController _content = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _key = TextEditingController();
  final TextEditingController _iv = TextEditingController();

  ZucAlgorithm _algorithm = ZucAlgorithm.zuc128;
  CipherFormat _format = CipherFormat.hex;
  String? _error;

  @override
  void dispose() {
    _content.dispose();
    _result.dispose();
    _key.dispose();
    _iv.dispose();
    super.dispose();
  }

  String get _keyHint => _algorithm == ZucAlgorithm.zuc128
      ? cryptoT.zucKeyHint128
      : cryptoT.zucKeyHint256;

  String get _ivHint => _algorithm == ZucAlgorithm.zuc128
      ? cryptoT.zucIvHint128
      : cryptoT.zucIvHint256;

  void _clear() {
    _content.clear();
    _result.clear();
    setState(() => _error = null);
    FocusScope.of(context).unfocus();
  }

  void _run(bool encrypt) {
    final text = _content.text.trim();
    if (text.isEmpty) {
      setState(() => _error = cryptoT.noContent);
      return;
    }
    try {
      final key = hexToBytes(_key.text);
      if (key.length != _algorithm.keyBytes) {
        throw StateError('${cryptoT.keyLabel}: ${_algorithm.keyBytes * 2} hex');
      }
      final iv = hexToBytes(_iv.text);
      if (iv.length != _algorithm.ivBytes) {
        throw StateError('${cryptoT.ivLabel}: ${_algorithm.ivBytes * 2} hex');
      }

      if (encrypt) {
        final data = utf8.encode(text);
        final out = switch (_algorithm) {
          ZucAlgorithm.zuc128 => zuc128Process(data, key, iv),
          ZucAlgorithm.zuc256 => zuc256Process(data, key, iv),
        };
        _result.text = switch (_format) {
          CipherFormat.hex => bytesToHex(out),
          CipherFormat.base64 => bytesToBase64(out),
        };
      } else {
        final data = switch (_format) {
          CipherFormat.hex => hexToBytes(text),
          CipherFormat.base64 => base64ToBytes(text),
        };
        final out = switch (_algorithm) {
          ZucAlgorithm.zuc128 => zuc128Process(data, key, iv),
          ZucAlgorithm.zuc256 => zuc256Process(data, key, iv),
        };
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
          fieldKey: const Key('zuc-input'),
          onCopy: () => _copy(_content.text),
          copyTooltip: cryptoT.copy,
          minLines: 4,
          maxLines: 10,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: 200,
              child: AppSelect<ZucAlgorithm>(
                key: const Key('zuc-algorithm'),
                label: cryptoT.zucAlgorithmLabel,
                value: _algorithm,
                items: ZucAlgorithm.values,
                labelOf: (algorithm) => algorithm.label,
                onChanged: (algorithm) => setState(() {
                  _algorithm = algorithm;
                  _error = null;
                }),
              ),
            ),
            SizedBox(
              width: 200,
              child: AppSelect<CipherFormat>(
                key: const Key('zuc-format'),
                label: cryptoT.formatLabel,
                value: _format,
                items: CipherFormat.values,
                labelOf: (format) => format.label,
                onChanged: (format) => setState(() => _format = format),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final keyField = MonoField(
              label: cryptoT.keyLabel,
              hint: _keyHint,
              controller: _key,
              fieldKey: const Key('zuc-key'),
              onCopy: () => _copy(_key.text),
              copyTooltip: cryptoT.copy,
              minLines: 2,
              maxLines: 3,
            );
            final ivField = MonoField(
              label: cryptoT.ivLabel,
              hint: _ivHint,
              controller: _iv,
              fieldKey: const Key('zuc-iv'),
              onCopy: () => _copy(_iv.text),
              copyTooltip: cryptoT.copy,
              minLines: 2,
              maxLines: 3,
            );
            if (constraints.maxWidth < 720) {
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
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ActionButton(
              key: const Key('zuc-encrypt'),
              label: cryptoT.encrypt,
              icon: Icons.lock_outline_rounded,
              color: AppColors.primary,
              onTap: () => _run(true),
            ),
            ActionButton(
              key: const Key('zuc-decrypt'),
              label: cryptoT.decrypt,
              icon: Icons.lock_open_rounded,
              color: AppColors.secondary,
              onTap: () => _run(false),
            ),
            TextButton.icon(
              key: const Key('zuc-clear'),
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
          ErrorLine(message: _error!, lineKey: const Key('zuc-error')),
        ],
        const SizedBox(height: 12),
        MonoField(
          label: cryptoT.resultLabel,
          hint: cryptoT.resultHint,
          controller: _result,
          fieldKey: const Key('zuc-output'),
          onCopy: () => _copy(_result.text),
          copyTooltip: cryptoT.copy,
          minLines: 4,
          maxLines: 10,
          readOnly: true,
        ),
      ],
    );
  }
}
