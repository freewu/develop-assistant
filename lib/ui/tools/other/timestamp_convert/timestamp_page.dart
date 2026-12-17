import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_scaffold.dart';
import '../other_common.dart';
import 'timestamp_core.dart';
import 'timestamp_lang.dart';
import 'timestamp_strings.dart';

/// 时间戳转换页。
class TimestampConvertPage extends StatefulWidget {
  const TimestampConvertPage({super.key});

  @override
  State<TimestampConvertPage> createState() => _TimestampConvertPageState();
}

class _TimestampConvertPageState extends State<TimestampConvertPage> {
  final TextEditingController _input = TextEditingController();

  DateTime? _date;
  bool _invalid = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _parse(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _date = null;
        _invalid = false;
      });
      return;
    }
    final parsed = parseTimestampInput(trimmed);
    setState(() {
      _date = parsed;
      _invalid = parsed == null;
    });
  }

  void _applyPreset(String key) {
    final value = timePresetValue(key, DateTime.now());
    _input.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    _parse(value);
  }

  void _clear() {
    _input.clear();
    setState(() {
      _date = null;
      _invalid = false;
    });
  }

  Widget _row(
    BuildContext context,
    TimestampStrings s,
    String label,
    String value,
    Key key, {
    double labelWidth = 150,
  }) {
    return ResultRow(
      label: label,
      value: value,
      copyTooltip: s.copied,
      onCopy: () => copyOtherText(context, value, s.copied),
      valueKey: key,
      labelWidth: labelWidth,
    );
  }

  Widget _satCard(
    BuildContext context,
    TimestampStrings s, {
    required String title,
    required String prefix,
    required WeekTow value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ToolCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OtherSectionTitle(title),
            _row(
              context,
              s,
              s.weekTow,
              s.weekTowText(value),
              Key('time-$prefix-week'),
            ),
            _row(
              context,
              s,
              s.weekTowCsv,
              '${value.week}, ${value.tow}',
              Key('time-$prefix-csv'),
            ),
            ResultRow(
              label: s.total,
              value: '${value.total}',
              copyTooltip: s.copied,
              onCopy: () => copyOtherText(context, '${value.total}', s.copied),
              valueKey: Key('time-$prefix-total'),
              labelWidth: 150,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = timeS;
    final language = appLanguage;
    final t = toolText(kTimestampLang);
    final details = _date == null
        ? null
        : computeTimestampDetails(_date!, locale: language.code);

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
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final key in kTimePresetKeys)
                      ActionChip(
                        key: Key('time-preset-$key'),
                        label: Text(s.presetLabel(key)),
                        onPressed: () => _applyPreset(key),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: AppColors.textPrimary,
                        ),
                        backgroundColor: AppColors.surfaceHigh,
                        side: BorderSide(color: AppColors.outline),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                MonoField(
                  label: s.inputLabel,
                  hint: s.placeholder,
                  controller: _input,
                  onCopy: () => copyOtherText(context, _input.text, s.copied),
                  copyTooltip: s.copied,
                  minLines: 2,
                  maxLines: 4,
                  fieldKey: const Key('time-input'),
                  onChanged: _parse,
                ),
                if (_invalid) ...[
                  const SizedBox(height: 8),
                  ErrorLine(
                    message: s.invalid,
                    lineKey: const Key('time-error'),
                  ),
                ],
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    key: const Key('time-clear'),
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
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OtherSectionTitle(s.resultsTitle),
          if (details == null)
            ToolCard(
              child: Text(
                s.emptyHint,
                key: const Key('time-empty'),
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                ),
              ),
            )
          else ...[
            _row(context, s, s.ts10, details.ts10, const Key('time-ts10')),
            _row(context, s, s.ts13, details.ts13, const Key('time-ts13')),
            _row(context, s, s.iso8601, details.iso8601, const Key('time-iso')),
            _row(
              context,
              s,
              s.locale,
              details.locale,
              const Key('time-locale'),
            ),
            _row(context, s, s.utc, details.utc, const Key('time-utc')),
            _row(
              context,
              s,
              s.custom,
              details.custom,
              const Key('time-custom'),
            ),
            _row(
              context,
              s,
              s.dateOnly,
              details.dateOnly,
              const Key('time-date'),
            ),
            _satCard(
              context,
              s,
              title: s.gps,
              prefix: 'gps',
              value: details.gps,
            ),
            _satCard(
              context,
              s,
              title: s.bdt,
              prefix: 'bdt',
              value: details.bdt,
            ),
            _satCard(
              context,
              s,
              title: s.gst,
              prefix: 'gst',
              value: details.gst,
            ),
            _row(
              context,
              s,
              s.glonass,
              details.glonass,
              const Key('time-glonass'),
            ),
            _row(
              context,
              s,
              s.jd,
              details.julian.jd.toStringAsFixed(6),
              const Key('time-jd'),
            ),
            _row(
              context,
              s,
              s.mjd,
              details.julian.mjd.toStringAsFixed(6),
              const Key('time-mjd'),
            ),
          ],
        ],
      ),
    );
  }
}
