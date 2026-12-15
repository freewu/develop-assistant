import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../hash/hash_widgets.dart';
import '../bcrypt_core.dart';
import '../bcrypt_strings.dart';
import 'bcrypt_calc_lang.dart';

/// BCrypt 值计算：用随机盐生成 BCrypt 哈希，并校验口令与哈希是否匹配。
class BcryptCalcPage extends StatelessWidget {
  const BcryptCalcPage({super.key});

  @override
  Widget build(BuildContext context) {
    final info = toolText(kValueBcryptCalcLang);
    return ToolScaffold(
      title: info.name,
      subtitle: info.tagline,
      child: const _BcryptBody(),
    );
  }
}

class _BcryptBody extends StatefulWidget {
  const _BcryptBody();

  @override
  State<_BcryptBody> createState() => _BcryptBodyState();
}

class _BcryptBodyState extends State<_BcryptBody> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _hashCtrl = TextEditingController();
  final TextEditingController _verifyPassword = TextEditingController();
  final TextEditingController _verifyHash = TextEditingController();

  int _cost = kBcryptDefaultCost;
  bool _busy = false;
  bool _checking = false;
  String _hash = '';
  String? _genError;
  String? _verifyError;
  bool? _match;

  @override
  void dispose() {
    _password.dispose();
    _hashCtrl.dispose();
    _verifyPassword.dispose();
    _verifyHash.dispose();
    super.dispose();
  }

  void _syncHash() {
    _hashCtrl.value = TextEditingValue(
      text: _hash,
      selection: TextSelection.collapsed(offset: _hash.length),
    );
  }

  Future<void> _generate() async {
    if (_password.text.isEmpty) return;
    setState(() {
      _busy = true;
      _genError = null;
    });
    // 先渲染「生成中…」，再执行成本较高的同步 BCrypt 计算。
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    try {
      final hash = genBcrypt(_password.text, cost: _cost);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _hash = hash;
        _genError = null;
        _syncHash();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _hash = '';
        _genError = bcryptT.generateFailed(describeError(e));
        _syncHash();
      });
    }
  }

  Future<void> _verify() async {
    final password = _verifyPassword.text;
    final hash = _verifyHash.text.trim();
    if (password.isEmpty || hash.isEmpty) return;
    if (!isValidBcryptHash(hash)) {
      setState(() {
        _match = null;
        _verifyError = bcryptT.invalidHash;
      });
      return;
    }
    setState(() {
      _checking = true;
      _verifyError = null;
      _match = null;
    });
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    try {
      final same = verifyBcrypt(password, hash);
      if (!mounted) return;
      setState(() {
        _checking = false;
        _match = same;
        _verifyError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _match = null;
        _verifyError = bcryptT.verifyFailed(describeError(e));
      });
    }
  }

  void _clear() {
    _password.clear();
    _verifyPassword.clear();
    _verifyHash.clear();
    setState(() {
      _hash = '';
      _genError = null;
      _verifyError = null;
      _match = null;
      _syncHash();
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> _copyHash() async {
    final text = _hash;
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(bcryptT.copied),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final verifyHash = _verifyHash.text.trim();
    final targetCost = isValidBcryptHash(verifyHash)
        ? bcryptCostOf(verifyHash)
        : null;
    final canGenerate = _password.text.isNotEmpty && !_busy;
    final canVerify =
        _verifyPassword.text.isNotEmpty && verifyHash.isNotEmpty && !_checking;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ToolCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.info_outline_rounded,
                size: 17,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  bcryptT.info,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _sectionTitle(bcryptT.generateSection),
        ToolCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LabeledField(
                label: bcryptT.passwordLabel,
                child: ToolField(
                  key: const Key('bcrypt-password'),
                  controller: _password,
                  hint: bcryptT.passwordHint,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(height: 10),
              FieldRow(
                children: <Widget>[
                  LabeledField(
                    label: bcryptT.costLabel,
                    child: KeyedSubtree(
                      key: const Key('bcrypt-cost'),
                      child: ToolDropdown<int>(
                        value: _cost,
                        width: 110,
                        options: <(String, int)>[
                          for (
                            var cost = kBcryptCostMin;
                            cost <= kBcryptCostMax;
                            cost++
                          )
                            (cost.toString(), cost),
                        ],
                        onChanged: (value) => setState(() => _cost = value),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  FilledButton.icon(
                    key: const Key('bcrypt-generate'),
                    onPressed: canGenerate ? _generate : null,
                    icon: _busy
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.lock_rounded, size: 17),
                    label: Text(
                      _busy ? bcryptT.generating : bcryptT.generateButton,
                    ),
                  ),
                  HashClearButton(
                    key: const Key('bcrypt-clear'),
                    onPressed: _clear,
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_genError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ErrorLine(
              message: _genError!,
              lineKey: const Key('bcrypt-error'),
            ),
          ),
        const SizedBox(height: 10),
        MonoField(
          fieldKey: const Key('bcrypt-result'),
          label: bcryptT.resultLabel,
          hint: bcryptT.resultHint,
          controller: _hashCtrl,
          readOnly: true,
          copyTooltip: bcryptT.copy,
          onCopy: _copyHash,
          minLines: 1,
          maxLines: 3,
        ),
        const SizedBox(height: 16),
        _sectionTitle(bcryptT.verifySection),
        ToolCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              FieldRow(
                children: <Widget>[
                  LabeledField(
                    label: bcryptT.verifyPasswordLabel,
                    child: SizedBox(
                      width: 220,
                      child: ToolField(
                        key: const Key('bcrypt-verify-password'),
                        controller: _verifyPassword,
                        hint: bcryptT.verifyPasswordHint,
                        onChanged: (_) => setState(() {
                          _match = null;
                          _verifyError = null;
                        }),
                      ),
                    ),
                  ),
                  LabeledField(
                    label: bcryptT.hashLabel,
                    child: SizedBox(
                      width: 380,
                      child: ToolField(
                        key: const Key('bcrypt-verify-hash'),
                        controller: _verifyHash,
                        hint: bcryptT.hashHint,
                        onChanged: (_) => setState(() {
                          _match = null;
                          _verifyError = null;
                        }),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  FilledButton.tonalIcon(
                    key: const Key('bcrypt-verify-btn'),
                    onPressed: canVerify ? _verify : null,
                    icon: _checking
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.verified_rounded, size: 17),
                    label: Text(
                      _checking ? bcryptT.verifying : bcryptT.verifyButton,
                    ),
                  ),
                ],
              ),
              if (_match != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Container(
                    key: const Key('bcrypt-match'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: (_match! ? AppColors.primary : AppColors.error)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _match! ? AppColors.primary : AppColors.error,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          _match!
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          size: 16,
                          color: _match! ? AppColors.primary : AppColors.error,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _match!
                                ? bcryptT.matchMessage
                                : bcryptT.mismatchMessage,
                            style: TextStyle(
                              color: _match!
                                  ? AppColors.primary
                                  : AppColors.error,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (_verifyError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: ErrorLine(
                    message: _verifyError!,
                    lineKey: const Key('bcrypt-verify-error'),
                  ),
                ),
              if (targetCost != null && targetCost != _cost)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    bcryptT.costMismatch(targetCost, _cost),
                    key: const Key('bcrypt-cost-hint'),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
