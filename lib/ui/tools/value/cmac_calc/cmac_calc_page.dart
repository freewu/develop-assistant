import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../codec/codec_bytes.dart';
import '../../hash/hash_widgets.dart';
import '../cmac_core.dart';
import '../cmac_strings.dart';
import 'cmac_calc_lang.dart';

/// CMAC 值计算：按 RFC 4493 / SP 800-38B 计算 AES-CMAC 标签。
class CmacCalcPage extends StatelessWidget {
  const CmacCalcPage({super.key});

  @override
  Widget build(BuildContext context) {
    final info = toolText(kValueCmacCalcLang);
    return ToolScaffold(
      title: info.name,
      subtitle: info.tagline,
      child: const _CmacBody(),
    );
  }
}

class _CmacBody extends StatefulWidget {
  const _CmacBody();

  @override
  State<_CmacBody> createState() => _CmacBodyState();
}

class _CmacBodyState extends State<_CmacBody> {
  final TextEditingController _message = TextEditingController();
  final TextEditingController _key = TextEditingController();
  final TextEditingController _output = TextEditingController();

  int _bits = 128;
  String _fmt = 'utf8';
  bool _uppercase = false;
  String _hex = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _message.addListener(_recompute);
    _key.addListener(_recompute);
  }

  @override
  void dispose() {
    _message.removeListener(_recompute);
    _key.removeListener(_recompute);
    _message.dispose();
    _key.dispose();
    _output.dispose();
    super.dispose();
  }

  int get _keyBytes => _bits ~/ 8;

  String _format(String hex) => _uppercase ? hex.toUpperCase() : hex;

  void _syncOutput() {
    final text = _hex.isEmpty ? '' : _format(_hex);
    _output.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  Uint8List _parseKey() {
    final raw = _key.text;
    if (raw.trim().isEmpty) {
      throw FormatException(cmacT.keyRequired);
    }
    final bytes = _keyBytes;
    if (_fmt == 'hex') {
      final clean = raw.replaceAll(RegExp(r'\s+'), '');
      final chars = bytes * 2;
      if (clean.length != chars) {
        throw FormatException(cmacT.keyHexInvalid(chars, bytes));
      }
      return hexToBytes(clean);
    }
    final data = utf8.encode(raw);
    if (data.length != bytes) {
      throw FormatException(cmacT.keyTextInvalid(bytes, data.length));
    }
    return Uint8List.fromList(data);
  }

  List<int> _parseMessage() =>
      _fmt == 'hex' ? hexToBytes(_message.text) : utf8.encode(_message.text);

  void _recompute() {
    if (_key.text.trim().isEmpty) {
      setState(() {
        _hex = '';
        _error = null;
        _syncOutput();
      });
      return;
    }
    try {
      final tag = cmacTag(_parseKey(), _parseMessage());
      final hex = bytesToHex(tag);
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
        _error = cmacT.keyRequired;
        _syncOutput();
      });
      return;
    }
    _recompute();
  }

  void _clear() {
    _message.clear();
    _key.clear();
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
          content: Text('${cmacT.copied} ${cmacT.resultLabel}'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _keyBytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ToolCard(
          child: FieldRow(
            children: <Widget>[
              LabeledField(
                label: cmacT.formatLabel,
                child: ToolChoiceBar<String>(
                  keyPrefix: 'cmac-format',
                  value: _fmt,
                  options: <(String, String)>[
                    ('utf8', cmacT.utf8),
                    ('hex', cmacT.hex),
                  ],
                  onChanged: (value) {
                    setState(() => _fmt = value);
                    _recompute();
                  },
                ),
              ),
              LabeledField(
                label: cmacT.keyBitsLabel,
                child: KeyedSubtree(
                  key: const Key('cmac-bits'),
                  child: ToolDropdown<int>(
                    value: _bits,
                    width: 140,
                    options: <(String, int)>[
                      for (final bits in <int>[128, 192, 256])
                        ('AES-$bits', bits),
                    ],
                    onChanged: (value) {
                      setState(() => _bits = value);
                      _recompute();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MonoField(
          fieldKey: const Key('cmac-message'),
          label: cmacT.messageLabel,
          hint: _fmt == 'hex' ? cmacT.messageHintHex : cmacT.messageHintText,
          controller: _message,
          copyTooltip: cmacT.copy,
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
        MonoField(
          fieldKey: const Key('cmac-key'),
          label: cmacT.keyLabel,
          hint: _fmt == 'hex'
              ? cmacT.keyHintHex(bytes * 2)
              : cmacT.keyHintText(bytes),
          controller: _key,
          copyTooltip: cmacT.copy,
          onCopy: () {
            final text = _key.text;
            if (text.isNotEmpty) {
              Clipboard.setData(ClipboardData(text: text));
            }
          },
          minLines: 1,
          maxLines: 3,
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ErrorLine(
              message: _error!,
              lineKey: const Key('cmac-error'),
            ),
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            FilledButton.icon(
              key: const Key('cmac-compute'),
              onPressed: _submit,
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: Text(cmacT.compute),
            ),
            HashUppercaseChip(
              key: const Key('cmac-uppercase'),
              value: _uppercase,
              onChanged: (value) {
                setState(() {
                  _uppercase = value;
                  _syncOutput();
                });
              },
            ),
            HashClearButton(key: const Key('cmac-clear'), onPressed: _clear),
          ],
        ),
        const SizedBox(height: 12),
        MonoField(
          fieldKey: const Key('cmac-result'),
          label: cmacT.resultLabel,
          hint: cmacT.resultHint,
          controller: _output,
          readOnly: true,
          copyTooltip: cmacT.copy,
          onCopy: _copyResult,
          minLines: 1,
          maxLines: 3,
        ),
      ],
    );
  }
}
