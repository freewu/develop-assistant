import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_scaffold.dart';
import '../crypto_strings.dart';
import '../sm2_cipher.dart';
import 'sm2_lang.dart';

/// SM2 国密加解密页：HEX 密钥，C1C3C2 密文。
class Sm2Page extends StatelessWidget {
  const Sm2Page({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kSm2Lang);
    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: const _Sm2Body(),
    );
  }
}

class _Sm2Body extends StatefulWidget {
  const _Sm2Body();

  @override
  State<_Sm2Body> createState() => _Sm2BodyState();
}

class _Sm2BodyState extends State<_Sm2Body> {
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

  void _generate() {
    final pair = sm2GenerateKeyPair();
    _privateKey.text = pair.privateKey;
    _publicKey.text = pair.publicKey;
    setState(() => _error = null);
  }

  void _derivePublic() {
    final privateKey = _privateKey.text.trim();
    if (privateKey.isEmpty) {
      setState(() => _error = cryptoT.privateKeyLabel);
      return;
    }
    try {
      _publicKey.text = sm2DerivePublicKey(privateKey);
      setState(() => _error = null);
    } on Object catch (error) {
      setState(() => _error = cryptoT.failed(describeError(error)));
    }
  }

  void _run(bool encrypt) {
    final text = _content.text.trim();
    if (text.isEmpty) {
      setState(() => _error = cryptoT.noContent);
      return;
    }
    try {
      if (encrypt) {
        var publicKey = _publicKey.text.trim();
        if (publicKey.isEmpty && _privateKey.text.trim().isNotEmpty) {
          publicKey = sm2DerivePublicKey(_privateKey.text.trim());
          _publicKey.text = publicKey;
        }
        if (publicKey.isEmpty) throw StateError(cryptoT.publicKeyLabel);
        _result.text = sm2EncryptText(text, publicKey);
      } else {
        if (_privateKey.text.trim().isEmpty) {
          throw StateError(cryptoT.privateKeyLabel);
        }
        _result.text = sm2DecryptText(text, _privateKey.text.trim());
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
          hint: cryptoT.sm2ContentHint,
          controller: _content,
          fieldKey: const Key('sm2-input'),
          onCopy: () => _copy(_content.text),
          copyTooltip: cryptoT.copy,
          minLines: 4,
          maxLines: 10,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final publicField = MonoField(
              label: cryptoT.sm2PublicKeyLabel,
              hint: cryptoT.sm2PublicKeyHint,
              controller: _publicKey,
              fieldKey: const Key('sm2-public-key'),
              onCopy: () => _copy(_publicKey.text),
              copyTooltip: cryptoT.copy,
              minLines: 2,
              maxLines: 6,
            );
            final privateField = MonoField(
              label: cryptoT.sm2PrivateKeyLabel,
              hint: cryptoT.sm2PrivateKeyHint,
              controller: _privateKey,
              fieldKey: const Key('sm2-private-key'),
              onCopy: () => _copy(_privateKey.text),
              copyTooltip: cryptoT.copy,
              minLines: 2,
              maxLines: 6,
            );
            if (constraints.maxWidth < 720) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  privateField,
                  const SizedBox(height: 12),
                  publicField,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: privateField),
                const SizedBox(width: 12),
                Expanded(child: publicField),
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
              key: const Key('sm2-encrypt'),
              label: cryptoT.encrypt,
              icon: Icons.lock_outline_rounded,
              color: AppColors.primary,
              onTap: () => _run(true),
            ),
            ActionButton(
              key: const Key('sm2-decrypt'),
              label: cryptoT.decrypt,
              icon: Icons.lock_open_rounded,
              color: AppColors.secondary,
              onTap: () => _run(false),
            ),
            OutlinedButton.icon(
              key: const Key('sm2-derive'),
              onPressed: _derivePublic,
              icon: const Icon(Icons.alt_route_rounded, size: 16),
              label: Text(cryptoT.sm2DeriveLabel),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                side: BorderSide(color: AppColors.outline),
                textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
              ),
            ),
            TextButton.icon(
              key: const Key('sm2-generate'),
              onPressed: _generate,
              icon: const Icon(Icons.autorenew_rounded, size: 16),
              label: Text(cryptoT.sm2GenerateLabel),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
              ),
            ),
            TextButton.icon(
              key: const Key('sm2-clear'),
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
          ErrorLine(message: _error!, lineKey: const Key('sm2-error')),
        ],
        const SizedBox(height: 12),
        MonoField(
          label: cryptoT.resultLabel,
          hint: cryptoT.sm2ResultHint,
          controller: _result,
          fieldKey: const Key('sm2-output'),
          onCopy: () => _copy(_result.text),
          copyTooltip: cryptoT.copy,
          minLines: 4,
          maxLines: 12,
          readOnly: true,
        ),
      ],
    );
  }
}
