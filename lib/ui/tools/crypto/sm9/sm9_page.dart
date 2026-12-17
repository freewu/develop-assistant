import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/app_select.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_scaffold.dart';
import '../crypto_strings.dart';
import '../sm9_cipher.dart';
import 'sm9_lang.dart';

/// SM9 的两种用途：加密 / 解密，或签名 / 验签。
enum Sm9Mode {
  encrypt,
  sign;

  bool get isEncrypt => this == Sm9Mode.encrypt;

  String get label => isEncrypt ? cryptoT.sm9ModeEnc : cryptoT.sm9ModeSign;
}

/// SM9 标识密码页：主密钥 / 用户私钥管理与加解密、签名验签。
class Sm9Page extends StatelessWidget {
  const Sm9Page({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kSm9Lang);
    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: const _Sm9Body(),
    );
  }
}

class _Sm9Body extends StatefulWidget {
  const _Sm9Body();

  @override
  State<_Sm9Body> createState() => _Sm9BodyState();
}

class _Sm9BodyState extends State<_Sm9Body> {
  final TextEditingController _content = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _id = TextEditingController();
  final TextEditingController _masterKey = TextEditingController();
  final TextEditingController _publicKey = TextEditingController();
  final TextEditingController _userKey = TextEditingController();

  Sm9Mode _mode = Sm9Mode.encrypt;
  String? _error;
  bool? _verified;

  @override
  void dispose() {
    _content.dispose();
    _result.dispose();
    _id.dispose();
    _masterKey.dispose();
    _publicKey.dispose();
    _userKey.dispose();
    super.dispose();
  }

  void _resetFeedback() {
    setState(() {
      _error = null;
      _verified = null;
    });
  }

  void _clear() {
    _content.clear();
    _result.clear();
    setState(() {
      _error = null;
      _verified = null;
    });
    FocusScope.of(context).unfocus();
  }

  void _setMode(Sm9Mode mode) {
    if (mode == _mode) return;
    // 两种用途的密钥与结果格式不同（Ppube/de 是 G1/G2 点，Ppubs/ds 相反），
    // 切过去时清掉按旧用途算出来的字段，避免拿着错类型的密钥继续算。
    setState(() {
      _mode = mode;
      _publicKey.clear();
      _userKey.clear();
      _result.clear();
      _error = null;
      _verified = null;
    });
  }

  String _derivePublicFrom(String masterKey) => _mode.isEncrypt
      ? sm9EncMasterPublicKey(masterKey)
      : sm9SignMasterPublicKey(masterKey);

  /// 取主公钥；没填但填了主私钥时顺手推导出来。
  String _resolvePublicKey() {
    var publicKey = _publicKey.text.trim();
    if (publicKey.isEmpty && _masterKey.text.trim().isNotEmpty) {
      publicKey = _derivePublicFrom(_masterKey.text.trim());
      _publicKey.text = publicKey;
    }
    if (publicKey.isEmpty) {
      throw StateError(cryptoT.sm9PublicKeyLabel);
    }
    return publicKey;
  }

  void _generate() {
    final master = sm9GenerateMasterKey();
    _masterKey.text = master;
    _publicKey.text = _derivePublicFrom(master);
    _userKey.clear();
    _result.clear();
    _resetFeedback();
  }

  void _derivePublic() {
    final master = _masterKey.text.trim();
    if (master.isEmpty) {
      setState(() => _error = cryptoT.sm9MasterKeyLabel);
      return;
    }
    try {
      _publicKey.text = _derivePublicFrom(master);
      _resetFeedback();
    } on Object catch (error) {
      setState(() => _error = cryptoT.failed(describeError(error)));
    }
  }

  void _extractUserKey() {
    final master = _masterKey.text.trim();
    if (master.isEmpty) {
      setState(() => _error = cryptoT.sm9MasterKeyLabel);
      return;
    }
    final id = _id.text.trim();
    if (id.isEmpty) {
      setState(() => _error = cryptoT.sm9IdLabel);
      return;
    }
    try {
      _userKey.text = _mode.isEncrypt
          ? sm9ExtractEncUserKey(master, id)
          : sm9ExtractSignUserKey(master, id);
      _resetFeedback();
    } on Object catch (error) {
      setState(() => _error = cryptoT.failed(describeError(error)));
    }
  }

  void _runEncrypt() {
    final content = _content.text;
    if (content.trim().isEmpty) {
      setState(() => _error = cryptoT.noContent);
      return;
    }
    final id = _id.text.trim();
    if (id.isEmpty) {
      setState(() => _error = cryptoT.sm9IdLabel);
      return;
    }
    try {
      final publicKey = _resolvePublicKey();
      _result.text = sm9Encrypt(publicKey, id, content);
      _resetFeedback();
    } on Object catch (error) {
      setState(() => _error = cryptoT.failed(describeError(error)));
    }
  }

  void _runDecrypt() {
    final content = _content.text.trim();
    if (content.isEmpty) {
      setState(() => _error = cryptoT.noContent);
      return;
    }
    final id = _id.text.trim();
    if (id.isEmpty) {
      setState(() => _error = cryptoT.sm9IdLabel);
      return;
    }
    final userKey = _userKey.text.trim();
    if (userKey.isEmpty) {
      setState(() => _error = cryptoT.sm9UserKeyLabel);
      return;
    }
    try {
      _result.text = sm9DecryptText(userKey, id, content);
      _resetFeedback();
    } on Object catch (error) {
      setState(() => _error = cryptoT.failed(describeError(error)));
    }
  }

  void _runSign() {
    final message = _content.text;
    if (message.trim().isEmpty) {
      setState(() => _error = cryptoT.noContent);
      return;
    }
    final userKey = _userKey.text.trim();
    if (userKey.isEmpty) {
      setState(() => _error = cryptoT.sm9UserKeyLabel);
      return;
    }
    try {
      final publicKey = _resolvePublicKey();
      _result.text = sm9Sign(publicKey, userKey, message);
      _resetFeedback();
    } on Object catch (error) {
      setState(() => _error = cryptoT.failed(describeError(error)));
    }
  }

  void _runVerify() {
    final message = _content.text;
    if (message.trim().isEmpty) {
      setState(() => _error = cryptoT.noContent);
      return;
    }
    final signature = _result.text.trim();
    if (signature.isEmpty) {
      setState(() => _error = cryptoT.sm9SignatureLabel);
      return;
    }
    final id = _id.text.trim();
    if (id.isEmpty) {
      setState(() => _error = cryptoT.sm9IdLabel);
      return;
    }
    try {
      final publicKey = _resolvePublicKey();
      final ok = sm9Verify(publicKey, id, message, signature);
      setState(() {
        _error = null;
        _verified = ok;
      });
    } on Object catch (error) {
      setState(() {
        _error = cryptoT.failed(describeError(error));
        _verified = null;
      });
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
    final isEncrypt = _mode.isEncrypt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonoField(
          label: cryptoT.contentLabel,
          hint: isEncrypt
              ? cryptoT.sm9EncContentHint
              : cryptoT.sm9SignContentHint,
          controller: _content,
          fieldKey: const Key('sm9-input'),
          onCopy: () => _copy(_content.text),
          copyTooltip: cryptoT.copy,
          minLines: 4,
          maxLines: 10,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final modeField = SizedBox(
              width: 200,
              child: AppSelect<Sm9Mode>(
                key: const Key('sm9-mode'),
                label: cryptoT.sm9ModeLabel,
                value: _mode,
                items: Sm9Mode.values,
                labelOf: (mode) => mode.label,
                onChanged: _setMode,
              ),
            );
            final idField = MonoField(
              label: cryptoT.sm9IdLabel,
              hint: cryptoT.sm9IdHint,
              controller: _id,
              fieldKey: const Key('sm9-id'),
              onCopy: () => _copy(_id.text),
              copyTooltip: cryptoT.copy,
              minLines: 1,
              maxLines: 2,
            );
            if (constraints.maxWidth < 560) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [modeField, const SizedBox(height: 12), idField],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                modeField,
                const SizedBox(width: 12),
                Expanded(child: idField),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final masterField = MonoField(
              label: cryptoT.sm9MasterKeyLabel,
              hint: cryptoT.sm9MasterKeyHint,
              controller: _masterKey,
              fieldKey: const Key('sm9-master-key'),
              onCopy: () => _copy(_masterKey.text),
              copyTooltip: cryptoT.copy,
              minLines: 2,
              maxLines: 4,
            );
            final publicField = MonoField(
              label: cryptoT.sm9PublicKeyLabel,
              hint: isEncrypt
                  ? cryptoT.sm9PublicKeyHintEnc
                  : cryptoT.sm9PublicKeyHintSign,
              controller: _publicKey,
              fieldKey: const Key('sm9-public-key'),
              onCopy: () => _copy(_publicKey.text),
              copyTooltip: cryptoT.copy,
              minLines: 2,
              maxLines: 4,
            );
            if (constraints.maxWidth < 720) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  masterField,
                  const SizedBox(height: 12),
                  publicField,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: masterField),
                const SizedBox(width: 12),
                Expanded(child: publicField),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        MonoField(
          label: cryptoT.sm9UserKeyLabel,
          hint: isEncrypt
              ? cryptoT.sm9UserKeyHintEnc
              : cryptoT.sm9UserKeyHintSign,
          controller: _userKey,
          fieldKey: const Key('sm9-user-key'),
          onCopy: () => _copy(_userKey.text),
          copyTooltip: cryptoT.copy,
          minLines: 2,
          maxLines: 4,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ActionButton(
              key: Key(isEncrypt ? 'sm9-encrypt' : 'sm9-sign'),
              label: isEncrypt ? cryptoT.encrypt : cryptoT.sm9SignLabel,
              icon: isEncrypt
                  ? Icons.lock_outline_rounded
                  : Icons.draw_outlined,
              color: AppColors.primary,
              onTap: isEncrypt ? _runEncrypt : _runSign,
            ),
            ActionButton(
              key: Key(isEncrypt ? 'sm9-decrypt' : 'sm9-verify'),
              label: isEncrypt ? cryptoT.decrypt : cryptoT.sm9VerifyLabel,
              icon: isEncrypt
                  ? Icons.lock_open_rounded
                  : Icons.fact_check_outlined,
              color: AppColors.secondary,
              onTap: isEncrypt ? _runDecrypt : _runVerify,
            ),
            OutlinedButton.icon(
              key: const Key('sm9-derive'),
              onPressed: _derivePublic,
              icon: const Icon(Icons.alt_route_rounded, size: 16),
              label: Text(cryptoT.sm9DeriveLabel),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                side: BorderSide(color: AppColors.outline),
                textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
              ),
            ),
            OutlinedButton.icon(
              key: const Key('sm9-extract'),
              onPressed: _extractUserKey,
              icon: const Icon(Icons.badge_outlined, size: 16),
              label: Text(cryptoT.sm9ExtractLabel),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                side: BorderSide(color: AppColors.outline),
                textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
              ),
            ),
            TextButton.icon(
              key: const Key('sm9-generate'),
              onPressed: _generate,
              icon: const Icon(Icons.autorenew_rounded, size: 16),
              label: Text(cryptoT.sm9GenerateLabel),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
              ),
            ),
            TextButton.icon(
              key: const Key('sm9-clear'),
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
          ErrorLine(message: _error!, lineKey: const Key('sm9-error')),
        ],
        if (_verified != null) ...[
          const SizedBox(height: 10),
          _VerifyLine(ok: _verified!),
        ],
        const SizedBox(height: 12),
        MonoField(
          label: isEncrypt ? cryptoT.resultLabel : cryptoT.sm9SignatureLabel,
          hint: isEncrypt ? cryptoT.sm9EncResultHint : cryptoT.sm9SignatureHint,
          controller: _result,
          fieldKey: const Key('sm9-output'),
          onCopy: () => _copy(_result.text),
          copyTooltip: cryptoT.copy,
          minLines: 4,
          maxLines: 10,
          readOnly: isEncrypt,
        ),
      ],
    );
  }
}

/// 验签结论行：通过为品牌色，不通过为错误色。
class _VerifyLine extends StatelessWidget {
  const _VerifyLine({required this.ok});

  final bool ok;

  @override
  Widget build(BuildContext context) {
    final color = ok ? AppColors.primary : AppColors.error;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          ok ? Icons.check_circle_outline_rounded : Icons.highlight_off_rounded,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            ok ? cryptoT.sm9VerifyOk : cryptoT.sm9VerifyFail,
            key: const Key('sm9-status'),
            style: TextStyle(color: color, fontSize: 11.5, height: 1.4),
          ),
        ),
      ],
    );
  }
}
