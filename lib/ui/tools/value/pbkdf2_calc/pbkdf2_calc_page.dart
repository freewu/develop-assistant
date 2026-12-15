import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../hash/hash_widgets.dart';
import '../kdf_core.dart';
import '../kdf_strings.dart';
import 'pbkdf2_calc_lang.dart';

/// PBKDF2 派生密钥：输入口令、盐值与参数后实时计算派生密钥（十六进制）。
class Pbkdf2CalcPage extends StatelessWidget {
  const Pbkdf2CalcPage({super.key});

  @override
  Widget build(BuildContext context) {
    final info = toolText(kValuePbkdf2CalcLang);
    return ToolScaffold(
      title: info.name,
      subtitle: info.tagline,
      child: const _Pbkdf2Body(),
    );
  }
}

class _Pbkdf2Body extends StatefulWidget {
  const _Pbkdf2Body();

  @override
  State<_Pbkdf2Body> createState() => _Pbkdf2BodyState();
}

class _Pbkdf2BodyState extends State<_Pbkdf2Body> {
  final TextEditingController _input = TextEditingController();
  final TextEditingController _salt = TextEditingController();
  final TextEditingController _iterations = TextEditingController(text: '1000');
  final TextEditingController _keyLength = TextEditingController(text: '128');
  final TextEditingController _output = TextEditingController();

  String _algo = 'SHA256';
  bool _uppercase = false;
  String _hex = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _input.addListener(_recompute);
    _salt.addListener(_recompute);
    _iterations.addListener(_recompute);
    _keyLength.addListener(_recompute);
  }

  @override
  void dispose() {
    _input.removeListener(_recompute);
    _salt.removeListener(_recompute);
    _iterations.removeListener(_recompute);
    _keyLength.removeListener(_recompute);
    _input.dispose();
    _salt.dispose();
    _iterations.dispose();
    _keyLength.dispose();
    _output.dispose();
    super.dispose();
  }

  String _format(String hex) => _uppercase ? hex.toUpperCase() : hex;

  void _syncOutput() {
    final text = _hex.isEmpty ? '' : _format(_hex);
    _output.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _recompute() {
    final content = _input.text.trim();
    if (content.isEmpty) {
      setState(() {
        _hex = '';
        _error = null;
        _syncOutput();
      });
      return;
    }
    final iterations = int.tryParse(_iterations.text.trim());
    if (iterations == null ||
        iterations < kPbkdf2IterMin ||
        iterations > kPbkdf2IterMax) {
      setState(() {
        _hex = '';
        _error = kdfT.iterationsInvalid;
        _syncOutput();
      });
      return;
    }
    final keyBits = int.tryParse(_keyLength.text.trim());
    if (keyBits == null ||
        keyBits < kPbkdf2KeyBitsMin ||
        keyBits > kPbkdf2KeyBitsMax ||
        keyBits % 8 != 0) {
      setState(() {
        _hex = '';
        _error = kdfT.derivedBitsInvalid;
        _syncOutput();
      });
      return;
    }
    try {
      final hex = pbkdf2Derive(
        content,
        _salt.text.trim(),
        algo: _algo,
        iterations: iterations,
        keyLengthBits: keyBits,
      );
      setState(() {
        _hex = hex;
        _error = null;
        _syncOutput();
      });
    } catch (e) {
      setState(() {
        _hex = '';
        _error = describeError(e);
        _syncOutput();
      });
    }
  }

  void _clear() {
    _input.clear();
    FocusScope.of(context).unfocus();
  }

  void _fill(String password) {
    _input.text = password;
    _input.selection = TextSelection.collapsed(offset: password.length);
  }

  Future<void> _copyResult() async {
    final text = _output.text;
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${kdfT.copied} ${kdfT.derivedKeyLabel}'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        HashQuickPick(keyPrefix: 'pbkdf2', onPick: _fill),
        const SizedBox(height: 12),
        MonoField(
          fieldKey: const Key('pbkdf2-input'),
          label: kdfT.inputLabel,
          hint: kdfT.contentHint,
          controller: _input,
          copyTooltip: kdfT.copy,
          onCopy: () {
            final text = _input.text.trim();
            if (text.isNotEmpty) {
              Clipboard.setData(ClipboardData(text: text));
            }
          },
          minLines: 4,
          maxLines: 8,
        ),
        const SizedBox(height: 10),
        ToolCard(
          child: FieldRow(
            children: <Widget>[
              LabeledField(
                label: kdfT.algorithmLabel,
                child: KeyedSubtree(
                  key: const Key('pbkdf2-algo'),
                  child: ToolDropdown<String>(
                    value: _algo,
                    width: 130,
                    options: kPbkdf2Algos
                        .map((algo) => (algo, algo))
                        .toList(growable: false),
                    onChanged: (value) {
                      setState(() => _algo = value);
                      _recompute();
                    },
                  ),
                ),
              ),
              LabeledField(
                label: kdfT.saltLabel,
                child: SizedBox(
                  width: 240,
                  child: ToolField(
                    key: const Key('pbkdf2-salt'),
                    controller: _salt,
                    hint: kdfT.pbkdf2SaltHint,
                  ),
                ),
              ),
              LabeledField(
                label: kdfT.iterationsLabel,
                child: SizedBox(
                  width: 110,
                  child: ToolField(
                    key: const Key('pbkdf2-iter'),
                    controller: _iterations,
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                ),
              ),
              LabeledField(
                label: kdfT.derivedLengthLabel,
                child: SizedBox(
                  width: 120,
                  child: ToolField(
                    key: const Key('pbkdf2-key-len'),
                    controller: _keyLength,
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ErrorLine(
              message: _error!,
              lineKey: const Key('pbkdf2-error'),
            ),
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            HashUppercaseChip(
              key: const Key('pbkdf2-uppercase'),
              value: _uppercase,
              onChanged: (value) {
                setState(() {
                  _uppercase = value;
                  _syncOutput();
                });
              },
            ),
            HashClearButton(key: const Key('pbkdf2-clear'), onPressed: _clear),
          ],
        ),
        const SizedBox(height: 12),
        MonoField(
          fieldKey: const Key('pbkdf2-result'),
          label: kdfT.derivedKeyLabel,
          hint: kdfT.pbkdf2ResultHint,
          controller: _output,
          readOnly: true,
          copyTooltip: kdfT.copy,
          onCopy: _copyResult,
          minLines: 4,
          maxLines: 8,
        ),
      ],
    );
  }
}
