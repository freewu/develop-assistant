import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_scaffold.dart';
import '../crypto_strings.dart';
import '../rsa_cipher.dart';
import 'rsa_lang.dart';

/// RSA 加解密页：公钥加密 / 私钥解密，密钥直接粘贴 PEM。
class RsaPage extends StatelessWidget {
  const RsaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kRsaLang);
    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: const _RsaBody(),
    );
  }
}

class _RsaBody extends StatefulWidget {
  const _RsaBody();

  @override
  State<_RsaBody> createState() => _RsaBodyState();
}

class _RsaBodyState extends State<_RsaBody> {
  final TextEditingController _content = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _publicKey = TextEditingController();
  final TextEditingController _privateKey = TextEditingController();

  String? _error;

  @override
  void dispose() {
    _content.dispose();
    _result.dispose();
    _publicKey.dispose();
    _privateKey.dispose();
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
    final pem = encrypt ? _publicKey.text : _privateKey.text;
    if (pem.trim().isEmpty) {
      setState(
        () => _error = encrypt ? cryptoT.publicKeyLabel : cryptoT.privateKeyLabel,
      );
      return;
    }
    try {
      _result.text = encrypt
          ? rsaEncryptText(pem, text)
          : rsaDecryptText(pem, text);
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
          fieldKey: const Key('rsa-input'),
          onCopy: () => _copy(_content.text),
          copyTooltip: cryptoT.copy,
          minLines: 4,
          maxLines: 10,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final publicField = MonoField(
              label: cryptoT.publicKeyLabel,
              hint: cryptoT.publicKeyHint,
              controller: _publicKey,
              fieldKey: const Key('rsa-public-key'),
              onCopy: () => _copy(_publicKey.text),
              copyTooltip: cryptoT.copy,
              minLines: 3,
              maxLines: 8,
            );
            final privateField = MonoField(
              label: cryptoT.privateKeyLabel,
              hint: cryptoT.privateKeyHint,
              controller: _privateKey,
              fieldKey: const Key('rsa-private-key'),
              onCopy: () => _copy(_privateKey.text),
              copyTooltip: cryptoT.copy,
              minLines: 3,
              maxLines: 8,
            );
            if (constraints.maxWidth < 720) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  publicField,
                  const SizedBox(height: 12),
                  privateField,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: publicField),
                const SizedBox(width: 12),
                Expanded(child: privateField),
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
              key: const Key('rsa-encrypt'),
              label: cryptoT.encrypt,
              icon: Icons.lock_outline_rounded,
              color: AppColors.primary,
              onTap: () => _run(true),
            ),
            ActionButton(
              key: const Key('rsa-decrypt'),
              label: cryptoT.decrypt,
              icon: Icons.lock_open_rounded,
              color: AppColors.secondary,
              onTap: () => _run(false),
            ),
            TextButton.icon(
              key: const Key('rsa-clear'),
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
          ErrorLine(message: _error!, lineKey: const Key('rsa-error')),
        ],
        const SizedBox(height: 12),
        MonoField(
          label: cryptoT.resultLabel,
          hint: cryptoT.resultHint,
          controller: _result,
          fieldKey: const Key('rsa-output'),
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
