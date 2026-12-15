import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../complement_core.dart';
import '../value_strings.dart';
import 'complement_calc_lang.dart';

/// 原码 / 反码 / 补码计算：十进制与三种编码互转，支持 1~64 位宽度。
class ComplementCalcPage extends StatelessWidget {
  const ComplementCalcPage({super.key});

  @override
  Widget build(BuildContext context) {
    final info = toolText(kValueComplementCalcLang);
    return ToolScaffold(
      title: info.name,
      subtitle: info.tagline,
      child: const _ComplementBody(),
    );
  }
}

class _ComplementBody extends StatefulWidget {
  const _ComplementBody();

  @override
  State<_ComplementBody> createState() => _ComplementBodyState();
}

class _ComplementBodyState extends State<_ComplementBody> {
  final TextEditingController _bits = TextEditingController(text: '8');
  final TextEditingController _input = TextEditingController();
  String _mode = 'encode';
  String _kind = 'tc';

  @override
  void initState() {
    super.initState();
    _bits.addListener(_refresh);
    _input.addListener(_refresh);
  }

  @override
  void dispose() {
    _bits.removeListener(_refresh);
    _input.removeListener(_refresh);
    _bits.dispose();
    _input.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _copy(String value) {
    if (value.isEmpty || value == '—') return;
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${valueT.copied}: $value'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  int? get _bitsValue {
    final n = int.tryParse(_bits.text.trim());
    if (n == null || n < kMinBits || n > kMaxBits) return null;
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final bits = _bitsValue;
    final inputText = _input.text.trim();
    final v = valueT;

    String? error;
    EncodeResult? enc;
    DecodeResult? dec;
    EncodeResult? encOfDec;

    if (bits == null) {
      error = v.bitWidthError;
    } else if (inputText.isNotEmpty) {
      if (_mode == 'encode') {
        final r = encodeNumber(inputText, bits);
        if (r.ok) {
          enc = r;
        } else {
          error = r.error;
        }
      } else {
        final r = decodeNumber(inputText, bits, _kind);
        if (r.ok) {
          dec = r;
          encOfDec = encodeNumber(r.decimal, bits);
        } else {
          error = r.error;
        }
      }
    }

    final rangeBits = bits ?? 8;
    final signed = signedRangeText(rangeBits);
    final unsigned = unsignedRangeText(rangeBits);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FieldRow(
          children: <Widget>[
            ToolChoiceBar<String>(
              keyPrefix: 'complement-mode',
              value: _mode,
              options: <(String, String)>[
                ('encode', v.complementEncodeTab),
                ('decode', v.complementDecodeTab),
              ],
              onChanged: (mode) => setState(() {
                _mode = mode;
                _input.clear();
              }),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            SizedBox(
              width: 120,
              child: LabeledField(
                label: v.bitWidth,
                child: ToolField(
                  key: const Key('complement-bits'),
                  controller: _bits,
                  hint: '1~64',
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                '(bit)',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    _Tag(text: v.signedRange(signed)),
                    _Tag(text: v.unsignedRange(unsigned)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_mode == 'encode')
          LabeledField(
            label: v.decimalInteger,
            child: ToolField(
              key: const Key('complement-input'),
              controller: _input,
              hint: v.encodeHint(signed),
            ),
          )
        else ...<Widget>[
          LabeledField(
            label: v.encodingType,
            child: Align(
              alignment: Alignment.centerLeft,
              child: ToolChoiceBar<String>(
                keyPrefix: 'complement-kind',
                value: _kind,
                options: <(String, String)>[
                  ('tc', v.typeTc),
                  ('hex', v.typeHex),
                  ('sm', v.typeSm),
                  ('oc', v.typeOc),
                ],
                onChanged: (kind) => setState(() => _kind = kind),
              ),
            ),
          ),
          const SizedBox(height: 10),
          LabeledField(
            label: _kind == 'hex' ? v.typeHex : v.typeBinary,
            child: ToolField(
              key: const Key('complement-input'),
              controller: _input,
              hint: _kind == 'hex'
                  ? v.decodeHexHint(rangeBits, (rangeBits + 3) ~/ 4)
                  : v.decodeBinHint(
                      rangeBits,
                      _kind == 'tc'
                          ? v.typeTc
                          : _kind == 'sm'
                          ? v.typeSm
                          : v.typeOc,
                    ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              error,
              key: const Key('complement-error'),
              style: TextStyle(
                color: AppColors.error,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (error == null && inputText.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              v.emptyResult,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
            ),
          ),
        if (enc != null) ...<Widget>[
          ResultRow(
            label: v.smLabel,
            labelWidth: 132,
            value: enc.smOcUnavailable ? v.smOcUnavailable(rangeBits) : enc.sm,
            valueKey: const Key('complement-result-sm'),
            copyTooltip: v.copy,
            onCopy: () => _copy(enc!.sm),
          ),
          ResultRow(
            label: v.ocLabel,
            labelWidth: 132,
            value: enc.smOcUnavailable ? v.smOcUnavailable(rangeBits) : enc.oc,
            valueKey: const Key('complement-result-oc'),
            copyTooltip: v.copy,
            onCopy: () => _copy(enc!.oc),
          ),
          ResultRow(
            label: v.tcBinLabel,
            labelWidth: 132,
            value: enc.tc,
            valueKey: const Key('complement-result-tc'),
            copyTooltip: v.copy,
            onCopy: () => _copy(enc!.tc),
          ),
          ResultRow(
            label: v.tcHexLabel,
            labelWidth: 132,
            value: '0x${enc.tcHex}',
            valueKey: const Key('complement-result-hex'),
            copyTooltip: v.copy,
            onCopy: () => _copy('0x${enc!.tcHex}'),
          ),
        ],
        if (dec != null && encOfDec != null) ...<Widget>[
          ResultRow(
            label: v.decimalResult,
            labelWidth: 132,
            value: dec.decimal,
            valueKey: const Key('complement-result-dec'),
            copyTooltip: v.copy,
            onCopy: () => _copy(dec!.decimal),
          ),
          ResultRow(
            label: v.tcBinLabel,
            labelWidth: 132,
            value: dec.binary,
            valueKey: const Key('complement-result-bin'),
            copyTooltip: v.copy,
            onCopy: () => _copy(dec!.binary),
          ),
          ResultRow(
            label: v.tcHexLabel,
            labelWidth: 132,
            value: '0x${dec.hex}',
            valueKey: const Key('complement-result-hex'),
            copyTooltip: v.copy,
            onCopy: () => _copy('0x${dec!.hex}'),
          ),
          ResultRow(
            label: v.smLabel,
            labelWidth: 132,
            value: encOfDec.smOcUnavailable ? '—' : encOfDec.sm,
            valueKey: const Key('complement-result-sm'),
            copyTooltip: v.copy,
            onCopy: () => _copy(encOfDec!.sm),
          ),
          ResultRow(
            label: v.ocLabel,
            labelWidth: 132,
            value: encOfDec.smOcUnavailable ? '—' : encOfDec.oc,
            valueKey: const Key('complement-result-oc'),
            copyTooltip: v.copy,
            onCopy: () => _copy(encOfDec!.oc),
          ),
        ],
        const SizedBox(height: 6),
        Text(
          v.complementNote,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            height: 1.7,
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 11.5,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
