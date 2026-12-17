import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../other_common.dart';
import 'number_convert_core.dart';
import 'number_convert_lang.dart';
import 'number_convert_strings.dart';

/// 进制转换页。
class NumberConvertPage extends StatefulWidget {
  const NumberConvertPage({super.key});

  @override
  State<NumberConvertPage> createState() => _NumberConvertPageState();
}

class _NumberConvertPageState extends State<NumberConvertPage> {
  final TextEditingController _input = TextEditingController();

  NumberInputType _type = NumberInputType.dec;
  bool _upper = false;
  bool _grouped = false;
  NumberConversion? _result;
  bool _invalid = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _recompute() {
    final trimmed = _input.text.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _result = null;
        _invalid = false;
      });
      return;
    }
    final value = translateDecimal(trimmed, _type);
    setState(() {
      _invalid = value == null;
      _result = value == null
          ? null
          : convertNumber(value, upper: _upper, grouped: _grouped);
    });
  }

  void _switchType(NumberInputType type) {
    if (type == _type) return;
    setState(() {
      _type = type;
      _input.clear();
      _result = null;
      _invalid = false;
    });
  }

  void _clear() {
    _input.clear();
    setState(() {
      _result = null;
      _invalid = false;
    });
  }

  Widget _row(
    BuildContext context,
    NumberConvertStrings s,
    NumberInputType type,
    String value,
    Key key,
  ) {
    final label = s.unitLabel(type);
    return ResultRow(
      label: label,
      value: value,
      copyTooltip: s.copied,
      onCopy: () => copyOtherText(context, value, s.copied),
      valueKey: key,
      labelWidth: 96,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = numS;
    final t = toolText(kNumberConvertLang);
    final result = _result;

    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OtherBanner(message: s.banner),
          const SizedBox(height: 12),
          OtherSectionTitle(s.inputTitle),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ToolChoiceBar<NumberInputType>(
                  value: _type,
                  options: <(NumberInputType, String)>[
                    for (final type in kNumberInputTypes)
                      (type, s.unitLabel(type)),
                  ],
                  onChanged: _switchType,
                  keyPrefix: 'number-type',
                ),
                const SizedBox(height: 10),
                MonoField(
                  label: '${s.inputLabel} (${_type.code})',
                  hint: s.placeholder(_type),
                  controller: _input,
                  onCopy: () => copyOtherText(context, _input.text, s.copied),
                  copyTooltip: s.copied,
                  minLines: 2,
                  maxLines: 4,
                  fieldKey: const Key('number-input'),
                  onChanged: (_) => _recompute(),
                ),
                if (_invalid) ...[
                  const SizedBox(height: 8),
                  ErrorLine(
                    message: s.formatError,
                    lineKey: const Key('number-error'),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilterChip(
                      key: const Key('number-upper'),
                      label: Text(s.upperLabel),
                      selected: _upper,
                      onSelected: (value) {
                        setState(() => _upper = value);
                        _recompute();
                      },
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: _upper
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      selectedColor: AppColors.primaryContainer,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: _upper ? AppColors.primary : AppColors.outline,
                      ),
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                    ),
                    FilterChip(
                      key: const Key('number-group'),
                      label: Text(s.groupedLabel),
                      selected: _grouped,
                      onSelected: (value) {
                        setState(() => _grouped = value);
                        _recompute();
                      },
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: _grouped
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      selectedColor: AppColors.primaryContainer,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: _grouped ? AppColors.primary : AppColors.outline,
                      ),
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                    ),
                    OutlinedButton.icon(
                      key: const Key('number-clear'),
                      onPressed: _clear,
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: Text(s.clear),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: BorderSide(
                          color: AppColors.error.withValues(alpha: 0.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OtherSectionTitle(s.resultsTitle),
          _row(
            context,
            s,
            NumberInputType.bin,
            result?.bin ?? '',
            const Key('number-result-bin'),
          ),
          _row(
            context,
            s,
            NumberInputType.oct,
            result?.oct ?? '',
            const Key('number-result-oct'),
          ),
          _row(
            context,
            s,
            NumberInputType.dec,
            result?.dec ?? '',
            const Key('number-result-dec'),
          ),
          _row(
            context,
            s,
            NumberInputType.hex,
            result?.hex ?? '',
            const Key('number-result-hex'),
          ),
        ],
      ),
    );
  }
}
