import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../codec/codec_bytes.dart';
import '../../hash/hash_widgets.dart';
import '../kmac_core.dart';
import '../kmac_strings.dart';
import 'kmac_calc_lang.dart';

/// KMAC 值计算：按 NIST SP 800-185 计算 KMAC128 / KMAC256。
class KmacCalcPage extends StatelessWidget {
  const KmacCalcPage({super.key});

  @override
  Widget build(BuildContext context) {
    final info = toolText(kValueKmacCalcLang);
    return ToolScaffold(
      title: info.name,
      subtitle: info.tagline,
      child: const _KmacBody(),
    );
  }
}

class _KmacBody extends StatefulWidget {
  const _KmacBody();

  @override
  State<_KmacBody> createState() => _KmacBodyState();
}

class _KmacBodyState extends State<_KmacBody> {
  final TextEditingController _key = TextEditingController();
  final TextEditingController _message = TextEditingController();
  final TextEditingController _custom = TextEditingController();
  final TextEditingController _outLen = TextEditingController(text: '32');
  final TextEditingController _output = TextEditingController();

  String _algo = 'KMAC128';
  String _fmt = 'hex';
  bool _xof = false;
  bool _uppercase = false;
  String _hex = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _key.addListener(_recompute);
    _message.addListener(_recompute);
    _custom.addListener(_recompute);
    _outLen.addListener(_recompute);
  }

  @override
  void dispose() {
    _key.removeListener(_recompute);
    _message.removeListener(_recompute);
    _custom.removeListener(_recompute);
    _outLen.removeListener(_recompute);
    _key.dispose();
    _message.dispose();
    _custom.dispose();
    _outLen.dispose();
    _output.dispose();
    super.dispose();
  }

  int get _capacity => _algo == 'KMAC256' ? 256 : 128;

  String _format(String hex) => _uppercase ? hex.toUpperCase() : hex;

  void _syncOutput() {
    final text = _hex.isEmpty ? '' : _format(_hex);
    _output.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  List<int> _parseInput(String text) =>
      _fmt == 'hex' ? hexToBytes(text) : utf8.encode(text);

  void _recompute() {
    if (_key.text.trim().isEmpty) {
      setState(() {
        _hex = '';
        _error = null;
        _syncOutput();
      });
      return;
    }
    final outLen = int.tryParse(_outLen.text.trim());
    if (outLen == null || outLen < kKmacOutMin || outLen > kKmacOutMax) {
      setState(() {
        _hex = '';
        _error = kmacT.outLenInvalid;
        _syncOutput();
      });
      return;
    }
    try {
      final hex = kmacHex(
        capacity: _capacity,
        key: _parseInput(_key.text),
        data: _parseInput(_message.text),
        outLen: outLen,
        custom: _custom.text,
        xof: _xof,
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
    if (_key.text.trim().isEmpty) {
      setState(() {
        _hex = '';
        _error = kmacT.keyRequired;
        _syncOutput();
      });
      return;
    }
    _recompute();
  }

  void _clear() {
    _key.clear();
    _message.clear();
    _custom.clear();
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
          content: Text('${kmacT.copied} ${kmacT.resultLabel}'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final parsedLen = int.tryParse(_outLen.text.trim());
    final outLen = (parsedLen == null || parsedLen < kKmacOutMin)
        ? 32
        : parsedLen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ToolCard(
          child: FieldRow(
            children: <Widget>[
              LabeledField(
                label: kmacT.formatLabel,
                child: ToolChoiceBar<String>(
                  keyPrefix: 'kmac-format',
                  value: _fmt,
                  options: <(String, String)>[
                    ('utf8', kmacT.utf8),
                    ('hex', kmacT.hex),
                  ],
                  onChanged: (value) {
                    setState(() => _fmt = value);
                    _recompute();
                  },
                ),
              ),
              LabeledField(
                label: kmacT.algoLabel,
                child: KeyedSubtree(
                  key: const Key('kmac-algo'),
                  child: ToolDropdown<String>(
                    value: _algo,
                    width: 130,
                    options: kKmacAlgos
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
                label: '${kmacT.outLenLabel} (${kmacT.bytesUnit})',
                child: SizedBox(
                  width: 110,
                  child: ToolField(
                    key: const Key('kmac-out-len'),
                    controller: _outLen,
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                ),
              ),
              LabeledField(
                label: kmacT.xofLabel,
                child: FilterChip(
                  key: const Key('kmac-xof'),
                  label: Text(kmacT.xofOption),
                  selected: _xof,
                  onSelected: (value) {
                    setState(() => _xof = value);
                    _recompute();
                  },
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: _xof ? AppColors.primary : AppColors.textSecondary,
                  ),
                  selectedColor: AppColors.primaryContainer,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: _xof ? AppColors.primary : AppColors.outline,
                  ),
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MonoField(
          fieldKey: const Key('kmac-key'),
          label: kmacT.keyLabel,
          hint: _fmt == 'hex' ? kmacT.keyHintHex : kmacT.keyHintText,
          controller: _key,
          copyTooltip: kmacT.copy,
          onCopy: () {
            final text = _key.text;
            if (text.isNotEmpty) {
              Clipboard.setData(ClipboardData(text: text));
            }
          },
          minLines: 2,
          maxLines: 5,
        ),
        const SizedBox(height: 10),
        MonoField(
          fieldKey: const Key('kmac-message'),
          label: kmacT.messageLabel,
          hint: _fmt == 'hex' ? kmacT.messageHintHex : kmacT.messageHintText,
          controller: _message,
          copyTooltip: kmacT.copy,
          onCopy: () {
            final text = _message.text;
            if (text.isNotEmpty) {
              Clipboard.setData(ClipboardData(text: text));
            }
          },
          minLines: 2,
          maxLines: 5,
        ),
        const SizedBox(height: 10),
        ToolCard(
          child: LabeledField(
            label: kmacT.customLabel,
            child: ToolField(
              key: const Key('kmac-custom'),
              controller: _custom,
              hint: kmacT.customHint,
            ),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ErrorLine(
              message: _error!,
              lineKey: const Key('kmac-error'),
            ),
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            FilledButton.icon(
              key: const Key('kmac-compute'),
              onPressed: _submit,
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: Text(kmacT.compute),
            ),
            HashUppercaseChip(
              key: const Key('kmac-uppercase'),
              value: _uppercase,
              onChanged: (value) {
                setState(() {
                  _uppercase = value;
                  _syncOutput();
                });
              },
            ),
            HashClearButton(key: const Key('kmac-clear'), onPressed: _clear),
          ],
        ),
        const SizedBox(height: 12),
        MonoField(
          fieldKey: const Key('kmac-result'),
          label: kmacT.resultLabel,
          hint: kmacT.resultHint(outLen, outLen * 2),
          controller: _output,
          readOnly: true,
          copyTooltip: kmacT.copy,
          onCopy: _copyResult,
          minLines: 3,
          maxLines: 8,
        ),
      ],
    );
  }
}
