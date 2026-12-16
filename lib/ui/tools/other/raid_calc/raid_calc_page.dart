import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../other_common.dart';
import 'raid_calc_lang.dart';
import 'raid_calc_strings.dart';
import 'raid_core.dart';

class RaidCalcPage extends StatefulWidget {
  const RaidCalcPage({super.key});

  @override
  State<RaidCalcPage> createState() => _RaidCalcPageState();
}

class _RaidCalcPageState extends State<RaidCalcPage> {
  final _disksCtrl = TextEditingController(text: '4');
  final _capCtrl = TextEditingController(text: '4000');
  final _spareCtrl = TextEditingController(text: '0');
  final _groupCtrl = TextEditingController(text: '4');
  RaidLevel _level = RaidLevel.raid5;

  @override
  void dispose() {
    _disksCtrl.dispose();
    _capCtrl.dispose();
    _spareCtrl.dispose();
    _groupCtrl.dispose();
    super.dispose();
  }

  double? _num(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', ''));

  RaidOutcome? _calc() {
    final disks = _num(_disksCtrl);
    final cap = _num(_capCtrl);
    final spare = _num(_spareCtrl);
    final group = _num(_groupCtrl);
    if (disks == null || cap == null || spare == null || group == null) {
      return null;
    }
    return calcRaid(
      RaidInput(
        level: _level,
        disks: disks,
        capGb: cap,
        spare: spare,
        groupSize: group,
      ),
    );
  }

  void _applyPreset(RaidPreset p) {
    final i = p.input;
    _disksCtrl.text = _fmt(i.disks);
    _capCtrl.text = _fmt(i.capGb);
    _spareCtrl.text = _fmt(i.spare);
    _groupCtrl.text = _fmt(i.groupSize);
    setState(() => _level = i.level);
  }

  String _fmt(double n) => n == n.roundToDouble() ? '${n.round()}' : '$n';

  @override
  Widget build(BuildContext context) {
    final s = raidS;
    final t = toolText(kRaidCalcLang);
    final outcome = _calc();
    final r = outcome?.result;
    final err = outcome?.error;
    final disks = _num(_disksCtrl);
    final cap = _num(_capCtrl);
    final spare = _num(_spareCtrl);
    final group = _num(_groupCtrl);
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OtherBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(s.inputTitle),
                LabeledField(
                  label: s.level,
                  child: ToolDropdown<RaidLevel>(
                    key: const Key('raid-level'),
                    value: _level,
                    width: 160,
                    options: [
                      for (final lv in kRaidLevels) (raidLevelName(lv), lv),
                    ],
                    onChanged: (v) => setState(() => _level = v),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _field('raid-disks', s.disks, _disksCtrl, '4', 110),
                    _field('raid-cap', s.capGb, _capCtrl, '4000', 120),
                    _field('raid-spare', s.spare, _spareCtrl, '0', 105),
                    _field('raid-group', s.groupSize, _groupCtrl, '4', 100),
                  ],
                ),
                if (kRaidLevelInfo[_level]!.groupMin != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    s.groupSizeHint,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  s.presets,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < kRaidPresets.length; i++)
                      ActionChip(
                        key: Key('raid-preset-$i'),
                        label: Text(s.presetName(kRaidPresets[i].id)),
                        onPressed: () => _applyPreset(kRaidPresets[i]),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (r != null)
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(s.results),
                  _row(s.usableLabel, formatRaidCapacity(r.usableGb), 'usable'),
                  _row(
                    s.usableTiB,
                    '${r.usableTiB.toStringAsFixed(2)} TiB',
                    'tib',
                  ),
                  _row(s.rawLabel, formatRaidCapacity(r.rawGb), 'raw'),
                  _row(
                    s.overheadLabel,
                    formatRaidCapacity(r.overheadGb),
                    'overhead',
                  ),
                  _row(
                    s.utilLabel,
                    formatRaidPercent(r.utilizationPct),
                    'util',
                  ),
                  _row(s.dataDisksLabel, '${r.dataDisks}', 'data'),
                  _row(s.parityDisksLabel, '${r.parityDisks}', 'parity'),
                  if (r.groups > 0)
                    _row(
                      s.groupsLabel,
                      '${r.groups} × ${r.groupSize}',
                      'groups',
                    ),
                  _row(
                    s.toleranceLabel,
                    s.toleranceValue(r.tolerance),
                    'tolerance',
                  ),
                  if (r.leftoverDisks > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        s.leftover(r.leftoverDisks),
                        key: const Key('raid-leftover'),
                        style: TextStyle(
                          color: AppColors.warning,
                          fontSize: 12,
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        s.noLeftover,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            )
          else
            ToolCard(
              child: ErrorLine(
                message: err != null
                    ? s.errorText(err)
                    : s.errorText(const RaidError('disks')),
                lineKey: const Key('raid-error'),
              ),
            ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(s.compareTitle),
                _tableHeader([
                  (s.colLevel, 2),
                  (s.colUsable, 3),
                  (s.colUtil, 2),
                  (s.colTolerance, 3),
                  (s.colStatus, 3),
                ]),
                const Divider(height: 10),
                for (final lv in kRaidLevels)
                  _compareRow(s, lv, disks, cap, spare, group),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(s.infoTitle),
                _tableHeader([
                  (s.colLevel, 2),
                  (s.colMinDisks, 2),
                  (s.colFormula, 4),
                  (s.colTolerance, 3),
                  (s.colScenario, 4),
                ]),
                const Divider(height: 10),
                for (final lv in kRaidLevels) _infoRow(s, lv),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(
    String key,
    String label,
    TextEditingController ctrl,
    String hint,
    double width,
  ) => SizedBox(
    width: width,
    child: LabeledField(
      label: label,
      child: ToolField(
        fieldKey: Key(key),
        controller: ctrl,
        hint: hint,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
      ),
    ),
  );

  Widget _row(String label, String value, String key) => ResultRow(
    label: label,
    value: value,
    valueKey: Key('raid-$key'),
    copyTooltip: raidS.copied,
    onCopy: () => copyOtherText(context, value, raidS.copied),
    labelWidth: 150,
  );

  Widget _tableHeader(List<(String, int)> cols) => Row(
    children: [
      for (final (text, flex) in cols)
        Expanded(
          flex: flex,
          child: Text(
            text,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
    ],
  );

  Widget _compareRow(
    RaidCalcStrings s,
    RaidLevel lv,
    double? disks,
    double? cap,
    double? spare,
    double? group,
  ) {
    final info = kRaidLevelInfo[lv]!;
    RaidOutcome? out;
    if (disks != null && cap != null && spare != null && group != null) {
      final gs = info.groupMin != null
          ? autoGroupSize(
              lv,
              (disks - spare) > 0 ? disks - spare : 0,
            ).toDouble()
          : group;
      out = calcRaid(
        RaidInput(
          level: lv,
          disks: disks,
          capGb: cap,
          spare: spare,
          groupSize: gs,
        ),
      );
    }
    final res = out?.result;
    final isCurrent = lv == _level;
    final usable = res == null ? '—' : formatRaidCapacity(res.usableGb);
    final util = res == null ? '—' : formatRaidPercent(res.utilizationPct);
    final tol = res == null ? '—' : '${res.tolerance}';
    final status = res != null
        ? (isCurrent ? s.currentPlan : s.buildable)
        : (out?.error != null ? s.errorText(out!.error!) : s.failLabel);
    final color = res == null
        ? AppColors.error
        : (isCurrent ? AppColors.primary : AppColors.textSecondary);
    final style = TextStyle(color: AppColors.textPrimary, fontSize: 12);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              raidLevelName(lv),
              style: style.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(flex: 3, child: SelectableText(usable, style: style)),
          Expanded(flex: 2, child: SelectableText(util, style: style)),
          Expanded(flex: 3, child: Text(tol, style: style)),
          Expanded(
            flex: 3,
            child: Text(
              status,
              style: style.copyWith(color: color, fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(RaidCalcStrings s, RaidLevel lv) {
    final info = kRaidLevelInfo[lv]!;
    final style = TextStyle(color: AppColors.textPrimary, fontSize: 12);
    final subStyle = TextStyle(color: AppColors.textSecondary, fontSize: 11.5);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              raidLevelName(lv),
              style: style.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(flex: 2, child: Text('${info.minDisks}', style: style)),
          Expanded(
            flex: 4,
            child: SelectableText(
              info.formula,
              style: style.copyWith(fontFamily: 'monospace', fontSize: 11.5),
            ),
          ),
          Expanded(flex: 3, child: Text(s.levelTolerance(lv), style: subStyle)),
          Expanded(flex: 4, child: Text(s.levelScenario(lv), style: subStyle)),
        ],
      ),
    );
  }
}
