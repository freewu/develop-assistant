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
import 'hkdf_calc_lang.dart';

/// HKDF 派生密钥：从 IKM / Salt / Info 派生指定长度的密钥。
class HkdfCalcPage extends StatelessWidget {
  const HkdfCalcPage({super.key});

  @override
  Widget build(BuildContext context) {
    final info = toolText(kValueHkdfCalcLang);
    return ToolScaffold(
      title: info.name,
      subtitle: info.tagline,
      child: const _HkdfBody(),
    );
  }
}

class _HkdfBody extends StatefulWidget {
  const _HkdfBody();

  @override
  State<_HkdfBody> createState() => _HkdfBodyState();
}

class _HkdfBodyState extends State<_HkdfBody> {
  final TextEditingController _ikm = TextEditingController();
  final TextEditingController _salt = TextEditingController();
  final TextEditingController _info = TextEditingController();
  final TextEditingController _outLen = TextEditingController(text: '32');
  final TextEditingController _output = TextEditingController();

  String _algo = 'SHA-256';
  String _fmt = 'utf8';
  bool _uppercase = false;
  String _hex = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _ikm.addListener(_recompute);
    _salt.addListener(_recompute);
    _info.addListener(_recompute);
    _outLen.addListener(_recompute);
  }

  @override
  void dispose() {
    _ikm.removeListener(_recompute);
    _salt.removeListener(_recompute);
    _info.removeListener(_recompute);
    _outLen.removeListener(_recompute);
    _ikm.dispose();
    _salt.dispose();
    _info.dispose();
    _outLen.dispose();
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
    if (_ikm.text.trim().isEmpty) {
      setState(() {
        _hex = '';
        _error = null;
        _syncOutput();
      });
      return;
    }
    final outLen = int.tryParse(_outLen.text.trim());
    if (outLen == null || outLen < 1 || outLen > 8160) {
      setState(() {
        _hex = '';
        _error = kdfT.hkdfOutLenInvalid;
        _syncOutput();
      });
      return;
    }
    try {
      final ikm = parseHkdfInput(_ikm.text, _fmt);
      final salt = parseHkdfInput(_salt.text, _fmt);
      final info = parseHkdfInput(_info.text, _fmt);
      final hex = hkdfDeriveHex(
        _algo,
        ikm: ikm,
        salt: salt,
        info: info,
        outLen: outLen,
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

  void _submit() {
    if (_ikm.text.trim().isEmpty) {
      setState(() {
        _error = kdfT.ikmRequired;
        _hex = '';
        _syncOutput();
      });
      return;
    }
    _recompute();
  }

  void _clear() {
    _ikm.clear();
    _salt.clear();
    _info.clear();
    setState(() {
      _hex = '';
      _error = null;
      _syncOutput();
    });
    FocusScope.of(context).unfocus();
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
          content: Text('${kdfT.copied} ${kdfT.resultLabel}'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final outLen = int.tryParse(_outLen.text.trim()) ?? 32;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ToolCard(
          child: FieldRow(
            children: <Widget>[
              LabeledField(
                label: kdfT.hkdfFormatLabel,
                child: ToolChoiceBar<String>(
                  keyPrefix: 'hkdf-format',
                  value: _fmt,
                  options: <(String, String)>[
                    ('utf8', kdfT.hkdfUtf8),
                    ('hex', kdfT.hkdfHex),
                  ],
                  onChanged: (value) {
                    setState(() => _fmt = value);
                    _recompute();
                  },
                ),
              ),
              LabeledField(
                label: kdfT.hkdfAlgoLabel,
                child: KeyedSubtree(
                  key: const Key('hkdf-algo'),
                  child: ToolDropdown<String>(
                    value: _algo,
                    width: 130,
                    options: kHkdfAlgos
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
                label: '${kdfT.hkdfOutLenLabel} (${kdfT.bytesUnit})',
                child: SizedBox(
                  width: 110,
                  child: ToolField(
                    key: const Key('hkdf-out-len'),
                    controller: _outLen,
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
        const SizedBox(height: 10),
        MonoField(
          fieldKey: const Key('hkdf-ikm'),
          label: kdfT.hkdfIkmLabel,
          hint: _fmt == 'hex' ? kdfT.hkdfIkmHexHint : kdfT.hkdfIkmTextHint,
          controller: _ikm,
          copyTooltip: kdfT.copy,
          onCopy: () {
            final text = _ikm.text.trim();
            if (text.isNotEmpty) {
              Clipboard.setData(ClipboardData(text: text));
            }
          },
          minLines: 2,
          maxLines: 5,
        ),
        const SizedBox(height: 10),
        ToolCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LabeledField(
                label: kdfT.hkdfSaltLabel,
                child: ToolField(
                  key: const Key('hkdf-salt'),
                  controller: _salt,
                  hint: kdfT.hkdfSaltHint,
                ),
              ),
              const SizedBox(height: 10),
              LabeledField(
                label: kdfT.hkdfInfoLabel,
                child: ToolField(
                  key: const Key('hkdf-info'),
                  controller: _info,
                  hint: kdfT.hkdfInfoHint,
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
              lineKey: const Key('hkdf-error'),
            ),
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            FilledButton.icon(
              key: const Key('hkdf-compute'),
              onPressed: _submit,
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: Text(kdfT.hkdfCompute),
            ),
            HashUppercaseChip(
              key: const Key('hkdf-uppercase'),
              value: _uppercase,
              onChanged: (value) {
                setState(() {
                  _uppercase = value;
                  _syncOutput();
                });
              },
            ),
            HashClearButton(key: const Key('hkdf-clear'), onPressed: _clear),
          ],
        ),
        const SizedBox(height: 12),
        MonoField(
          fieldKey: const Key('hkdf-result'),
          label: kdfT.resultLabel,
          hint: kdfT.hkdfResultHint(outLen, outLen * 2),
          controller: _output,
          readOnly: true,
          copyTooltip: kdfT.copy,
          onCopy: _copyResult,
          minLines: 4,
          maxLines: 10,
        ),
      ],
    );
  }
}
