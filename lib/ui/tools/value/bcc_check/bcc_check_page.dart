import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../byte_utils.dart';
import '../check_core.dart';
import '../value_strings.dart';
import 'bcc_check_lang.dart';

/// BCC 异或校验：输入 HEX / 文本，实时算出单字节 BCC，可与期望值比对。
class BccCheckPage extends StatelessWidget {
  const BccCheckPage({super.key});

  @override
  Widget build(BuildContext context) {
    final info = toolText(kValueBccCheckLang);
    return ToolScaffold(
      title: info.name,
      subtitle: info.tagline,
      child: const _BccBody(),
    );
  }
}

class _BccBody extends StatefulWidget {
  const _BccBody();

  @override
  State<_BccBody> createState() => _BccBodyState();
}

class _BccBodyState extends State<_BccBody> {
  final TextEditingController _input = TextEditingController();
  final TextEditingController _expected = TextEditingController();
  String _mode = 'hex';

  @override
  void initState() {
    super.initState();
    _input.addListener(_refresh);
    _expected.addListener(_refresh);
  }

  @override
  void dispose() {
    _input.removeListener(_refresh);
    _expected.removeListener(_refresh);
    _input.dispose();
    _expected.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _clear() {
    _input.clear();
    _expected.clear();
  }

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
    final input = _input.text;
    String? error;
    var bytes = const <int>[];
    if (input.trim().isNotEmpty) {
      try {
        bytes = parseInput(input, _mode);
      } catch (e) {
        error = describeError(e);
      }
    }
    final hasResult = error == null && bytes.isNotEmpty;
    final raw = hasResult ? bccXor(bytes) : null;
    final hex = raw == null ? '' : byteToHex(raw);

    // 期望值比对（十六进制 1-2 位）
    final expectedText = _expected.text.trim();
    var compare = '';
    if (hasResult && expectedText.isNotEmpty) {
      final exp = parseExpectedByte(expectedText);
      if (exp == -1) {
        compare = 'fmt-error';
      } else if (exp >= 0) {
        compare = exp == raw ? 'match' : 'mismatch';
      }
    }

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
              keyPrefix: 'bcc-mode',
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
        MonoField(
          label: valueT.contentLabel,
          hint: _mode == 'hex'
              ? valueT.bccInputHintHex
              : valueT.bccInputHintAscii,
          controller: _input,
          fieldKey: const Key('bcc-input'),
          onCopy: () => _copy(_input.text.trim()),
          copyTooltip: valueT.copy,
          minLines: 5,
          maxLines: 5,
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            FilledButton.tonalIcon(
              key: const Key('bcc-clear'),
              onPressed: input.isEmpty && _expected.text.isEmpty
                  ? null
                  : _clear,
              icon: const Icon(Icons.clear_all_rounded, size: 17),
              label: Text(valueT.clear),
            ),
          ],
        ),
        if (hasResult) ...<Widget>[
          const SizedBox(height: 10),
          FieldRow(
            children: <Widget>[
              Text(
                valueT.expectedLabel,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                ),
              ),
              SizedBox(
                width: 150,
                child: ToolField(
                  key: const Key('bcc-expected'),
                  controller: _expected,
                  hint: valueT.expectedHint,
                ),
              ),
              if (compare == 'match')
                Text(
                  valueT.checkPass,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else if (compare == 'mismatch')
                Text(
                  valueT.checkFail(
                    expectedText
                        .replaceFirst(RegExp(r'^0x', caseSensitive: false), '')
                        .padLeft(2, '0')
                        .toUpperCase(),
                  ),
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else if (compare == 'fmt-error')
                Text(
                  valueT.expectedFormatError,
                  style: TextStyle(color: AppColors.warning, fontSize: 12.5),
                )
              else
                Text(
                  valueT.expectedIdle,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              error,
              key: const Key('bcc-error'),
              style: TextStyle(
                color: AppColors.error,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (!hasResult && error == null && input.trim().isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              valueT.emptyResult,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
            ),
          ),
        ResultRow(
          label: 'HEX',
          value: hex.isEmpty ? '—' : hex,
          valueKey: const Key('bcc-result-hex'),
          copyTooltip: valueT.copy,
          onCopy: () => _copy(hex),
        ),
        ResultRow(
          label: 'DEC',
          value: raw == null ? '—' : byteToDec(raw),
          valueKey: const Key('bcc-result-dec'),
          copyTooltip: valueT.copy,
          onCopy: () => _copy(raw == null ? '' : byteToDec(raw)),
        ),
        ResultRow(
          label: 'OCT',
          value: raw == null ? '—' : byteToOct(raw),
          valueKey: const Key('bcc-result-oct'),
          copyTooltip: valueT.copy,
          onCopy: () => _copy(raw == null ? '' : byteToOct(raw)),
        ),
        ResultRow(
          label: 'BIN',
          value: raw == null ? '—' : byteToBin(raw),
          valueKey: const Key('bcc-result-bin'),
          copyTooltip: valueT.copy,
          onCopy: () => _copy(raw == null ? '' : byteToBin(raw)),
        ),
        ResultRow(
          label: valueT.dataLength,
          value: hasResult ? valueT.byteCount(bytes.length) : '—',
          valueKey: const Key('bcc-result-len'),
          copyTooltip: valueT.copy,
          onCopy: () => _copy(''),
        ),
      ],
    );
  }
}
