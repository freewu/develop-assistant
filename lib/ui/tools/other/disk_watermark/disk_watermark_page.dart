import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../ops_widgets.dart';
import '../other_common.dart';
import 'disk_watermark_core.dart';
import 'disk_watermark_lang.dart';
import 'disk_watermark_strings.dart';

class DiskWatermarkPage extends StatefulWidget {
  const DiskWatermarkPage({super.key});

  @override
  State<DiskWatermarkPage> createState() => _DiskWatermarkPageState();
}

class _DiskWatermarkPageState extends State<DiskWatermarkPage> {
  final _totalCtrl = TextEditingController(text: '2048');
  final _usedCtrl = TextEditingController(text: '62');
  final _rateCtrl = TextEditingController(text: '5');
  final _thresholdCtrl = TextEditingController(text: '85');
  final _sustainCtrl = TextEditingController(text: '180');
  final _dateCtrl = TextEditingController();
  UsedMode _usedMode = UsedMode.percent;
  RateUnit _rateUnit = RateUnit.gbPerDay;

  @override
  void dispose() {
    _totalCtrl.dispose();
    _usedCtrl.dispose();
    _rateCtrl.dispose();
    _thresholdCtrl.dispose();
    _sustainCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  double _num(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '')) ?? 0;

  DiskInput get _input => DiskInput(
    totalGb: _num(_totalCtrl),
    usedMode: _usedMode,
    usedValue: _num(_usedCtrl),
    rateUnit: _rateUnit,
    rateValue: _num(_rateCtrl),
    thresholdPercent: _num(_thresholdCtrl),
    sustainDays: _num(_sustainCtrl),
    baseDate: _dateCtrl.text.trim(),
  );

  @override
  Widget build(BuildContext context) {
    final s = diskS;
    final t = toolText(kDiskWatermarkLang);
    final input = _input;
    final r = computeDiskWatermark(input);
    final thresholdPct = input.thresholdPercent.round().clamp(0, 100);
    final sustainDays = math.max(1, input.sustainDays.round());
    final invalidDate =
        input.baseDate.isNotEmpty && parseDiskDate(input.baseDate) == null;
    final canProject = r.dailyGb > 0 && r.totalGb > 0;

    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(s.capacityTitle),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: <Widget>[
                    _field('disk-total', s.total, _totalCtrl, 140),
                    _field('disk-used', s.used, _usedCtrl, 140),
                    SizedBox(
                      width: 210,
                      child: LabeledField(
                        label: s.usedModeLabel,
                        child: ToolChoiceBar<UsedMode>(
                          value: _usedMode,
                          keyPrefix: 'disk-used-mode',
                          options: <(UsedMode, String)>[
                            (UsedMode.percent, s.byPercent),
                            (UsedMode.capacity, s.byCapacity),
                          ],
                          onChanged: (v) => setState(() => _usedMode = v),
                        ),
                      ),
                    ),
                    _field('disk-rate', s.rate, _rateCtrl, 130),
                    SizedBox(
                      width: 220,
                      child: LabeledField(
                        label: s.rateUnitLabel,
                        child: ToolChoiceBar<RateUnit>(
                          value: _rateUnit,
                          keyPrefix: 'disk-rate-unit',
                          options: <(RateUnit, String)>[
                            for (final u in RateUnit.values)
                              (u, s.rateUnitName(u)),
                          ],
                          onChanged: (v) => setState(() => _rateUnit = v),
                        ),
                      ),
                    ),
                    _field('disk-threshold', s.threshold, _thresholdCtrl, 140),
                    _field('disk-sustain', s.sustainDays, _sustainCtrl, 140),
                    SizedBox(
                      width: 170,
                      child: LabeledField(
                        label: s.baseDate,
                        child: ToolField(
                          fieldKey: const Key('disk-base-date'),
                          controller: _dateCtrl,
                          hint: 'yyyy-mm-dd',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  s.rateHint,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.45,
                  ),
                ),
                if (invalidDate) ...<Widget>[
                  const SizedBox(height: 8),
                  OpsNotice(
                    message: s.dateInvalid,
                    isError: true,
                    lineKey: const Key('disk-date-error'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(s.resultTitle),
                _row(
                  s,
                  s.current,
                  '${formatCapacity(r.usedGb)} (${r.usedPercent.toStringAsFixed(1)}%)',
                  'disk-current',
                ),
                _row(s, s.freeSpace, formatCapacity(r.remainingGb), 'disk-free'),
                _row(
                  s,
                  s.thresholdLabel,
                  '${formatCapacity(r.thresholdGb)} ($thresholdPct%)',
                  'disk-threshold-value',
                ),
                _row(s, s.daily, '${formatCapacity(r.dailyGb)}/d', 'disk-daily'),
                _row(s, s.monthly, formatCapacity(r.monthlyGb), 'disk-monthly'),
                _row(s, s.yearly, formatCapacity(r.yearlyGb), 'disk-yearly'),
                if (!canProject) ...<Widget>[
                  const SizedBox(height: 4),
                  OpsNotice(
                    message: s.noGrowth,
                    lineKey: const Key('disk-no-growth'),
                  ),
                ] else ...<Widget>[
                  _row(
                    s,
                    s.toThreshold(thresholdPct),
                    _timeline(s, r.daysToThreshold, r.thresholdDate),
                    'disk-to-threshold',
                  ),
                  _row(
                    s,
                    s.full,
                    _timeline(s, r.daysToFull, r.fullDate),
                    'disk-to-full',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(s.budgetTitle),
                OpsValueRow(
                  label: s.sustainLimit(sustainDays),
                  value: '${formatCapacity(r.maxDailyToSustain)}/d',
                  valueKey: const Key('disk-sustain-limit'),
                ),
                const SizedBox(height: 4),
                OpsNotice(
                  message:
                      '${formatCapacity(r.dailyGb)}/d${r.overBudget ? s.overBudget : s.withinBudget}',
                  isError: r.overBudget,
                  lineKey: const Key('disk-budget-status'),
                ),
                const SizedBox(height: 8),
                OpsValueRow(
                  label: s.suggested(sustainDays),
                  value: formatCapacity(r.suggestedTotalGb),
                  valueKey: const Key('disk-suggested'),
                ),
                const SizedBox(height: 4),
                OpsNotice(
                  message: s.extra(r.extraGb, sustainDays, thresholdPct),
                  lineKey: const Key('disk-extra'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(s.commands),
                OpsCodeBlock(
                  text: s.commandsText,
                  copyLabel: s.copy,
                  copiedLabel: s.copied,
                  textKey: const Key('disk-commands'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeline(DiskWatermarkStrings s, double? days, String date) {
    if (days == null) return '—';
    final d = splitDuration(days);
    final span = d.months.isEmpty
        ? '${d.days} ${s.days}'
        : '${d.months} ${s.months} (${d.days} ${s.days})';
    return date.isEmpty ? span : '$span · $date';
  }

  Widget _field(
    String key,
    String label,
    TextEditingController ctrl,
    double width,
  ) => SizedBox(
    width: width,
    child: LabeledField(
      label: label,
      child: ToolField(
        fieldKey: Key(key),
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
      ),
    ),
  );

  Widget _row(
    DiskWatermarkStrings s,
    String label,
    String value,
    String key,
  ) => ResultRow(
    label: label,
    value: value,
    valueKey: Key(key),
    copyTooltip: s.copied,
    onCopy: () => copyOtherText(context, value, s.copied),
    labelWidth: 180,
  );
}
