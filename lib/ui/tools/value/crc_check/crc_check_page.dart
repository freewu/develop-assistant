import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/app_select.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../byte_utils.dart';
import '../crc_core.dart';
import '../value_strings.dart';
import 'crc_check_lang.dart';

/// CRC 校验：选择算法后实时计算输入数据的 CRC 值（HEX / DEC / OCT / BIN）。
class CrcCheckPage extends StatelessWidget {
  const CrcCheckPage({super.key});

  @override
  Widget build(BuildContext context) {
    final info = toolText(kValueCrcCheckLang);
    return ToolScaffold(
      title: info.name,
      subtitle: info.tagline,
      child: const _CrcBody(),
    );
  }
}

class _CrcBody extends StatefulWidget {
  const _CrcBody();

  @override
  State<_CrcBody> createState() => _CrcBodyState();
}

class _CrcBodyState extends State<_CrcBody> {
  final TextEditingController _input = TextEditingController();
  String _mode = 'hex';
  String _algoName = 'CRC-16/MODBUS';

  @override
  void initState() {
    super.initState();
    _input.addListener(_refresh);
  }

  @override
  void dispose() {
    _input.removeListener(_refresh);
    _input.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _copy(String value) {
    if (value.isEmpty) return;
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${valueT.copied}: $value'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final algo = findCrcAlgo(_algoName);
    final input = _input.text;
    String? error;
    var bytes = const <int>[];
    CrcResult? result;
    if (input.trim().isNotEmpty) {
      try {
        bytes = parseInput(input, _mode);
        result = formatCrc(computeCrc(bytes, algo), algo.width);
      } catch (e) {
        error = describeError(e);
      }
    }

    final params = <(String, String)>[
      (valueT.crcWidthLabel, '${algo.width}'),
      (valueT.crcPolyLabel, '0x${algo.poly.toUpperCase()}'),
      (valueT.crcInitLabel, '0x${algo.init.toUpperCase()}'),
      (valueT.crcXorOutLabel, '0x${algo.xorout.toUpperCase()}'),
      (valueT.crcReflectLabel, algo.refin ? valueT.yes : valueT.no),
      (valueT.crcCheckLabel, algo.check.toUpperCase()),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FieldRow(
          children: <Widget>[
            Text(
              valueT.inputFormat,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
            ),
            ToolChoiceBar<String>(
              keyPrefix: 'crc-mode',
              value: _mode,
              options: <(String, String)>[
                ('hex', valueT.hex),
                ('ascii', valueT.ascii),
              ],
              onChanged: (mode) => setState(() => _mode = mode),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ToolCard(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              KeyedSubtree(
                key: const Key('crc-algo'),
                child: AppSelect<String>(
                  label: valueT.algorithmLabel,
                  value: _algoName,
                  items: kCrcAlgos.map((a) => a.name).toList(growable: false),
                  labelOf: (name) => name,
                  onChanged: (name) => setState(() => _algoName = name),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'poly = ${polyFormula(algo)}',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 8),
              ToolChoiceBar<String>(
                keyPrefix: 'crc-algo-quick',
                value: _algoName,
                options: const <(String, String)>[
                  ('CRC-16/MODBUS', 'CRC-16/MODBUS'),
                  ('CRC-16/CCITT-FALSE', 'CRC-16/CCITT-FALSE'),
                  ('CRC-16/XMODEM', 'CRC-16/XMODEM'),
                  ('CRC-32/ISO-HDLC', 'CRC-32/ISO-HDLC'),
                ],
                onChanged: (name) => setState(() => _algoName = name),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final (label, value) in params)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$label: $value',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MonoField(
          label: valueT.contentLabel,
          hint: _mode == 'hex'
              ? valueT.crcInputHintHex
              : valueT.crcInputHintAscii,
          controller: _input,
          fieldKey: const Key('crc-input'),
          onCopy: () => _copy(_input.text.trim()),
          copyTooltip: valueT.copy,
          minLines: 5,
          maxLines: 5,
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            FilledButton.tonalIcon(
              key: const Key('crc-clear'),
              onPressed: input.isEmpty ? null : _input.clear,
              icon: const Icon(Icons.clear_all_rounded, size: 17),
              label: Text(valueT.clear),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              error,
              key: const Key('crc-error'),
              style: TextStyle(
                color: AppColors.error,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (result == null && error == null && input.trim().isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              valueT.emptyResult,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
            ),
          ),
        ResultRow(
          label: 'HEX',
          value: result?.hex ?? '—',
          valueKey: const Key('crc-result-hex'),
          copyTooltip: valueT.copy,
          onCopy: () => _copy(result?.hex ?? ''),
        ),
        ResultRow(
          label: 'DEC',
          value: result?.dec ?? '—',
          valueKey: const Key('crc-result-dec'),
          copyTooltip: valueT.copy,
          onCopy: () => _copy(result?.dec ?? ''),
        ),
        ResultRow(
          label: 'OCT',
          value: result?.oct ?? '—',
          valueKey: const Key('crc-result-oct'),
          copyTooltip: valueT.copy,
          onCopy: () => _copy(result?.oct ?? ''),
        ),
        ResultRow(
          label: 'BIN',
          value: result?.bin ?? '—',
          valueKey: const Key('crc-result-bin'),
          copyTooltip: valueT.copy,
          onCopy: () => _copy(result?.bin ?? ''),
        ),
        ResultRow(
          label: valueT.dataLength,
          value: result == null ? '—' : valueT.byteCount(bytes.length),
          valueKey: const Key('crc-result-len'),
          copyTooltip: valueT.copy,
          onCopy: () => _copy(''),
        ),
      ],
    );
  }
}
