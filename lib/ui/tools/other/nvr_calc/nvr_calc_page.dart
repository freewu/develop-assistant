import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../other_common.dart';
import 'nvr_calc_lang.dart';
import 'nvr_calc_strings.dart';
import 'nvr_core.dart';

class NvrCalcPage extends StatefulWidget {
  const NvrCalcPage({super.key});

  @override
  State<NvrCalcPage> createState() => _NvrCalcPageState();
}

class _NvrCalcPageState extends State<NvrCalcPage> {
  final _camerasCtrl = TextEditingController(text: '4');
  final _bitrateCtrl = TextEditingController(text: '4');
  final _hoursCtrl = TextEditingController(text: '24');
  final _daysCtrl = TextEditingController(text: '30');
  final _overheadCtrl = TextEditingController(text: '10');
  int _diskTb = 4;

  @override
  void dispose() {
    for (final c in [
      _camerasCtrl,
      _bitrateCtrl,
      _hoursCtrl,
      _daysCtrl,
      _overheadCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _num(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', ''));

  NvrResult? _calc() {
    final cameras = _num(_camerasCtrl);
    final bitrate = _num(_bitrateCtrl);
    final hours = _num(_hoursCtrl);
    final days = _num(_daysCtrl);
    final overhead = _num(_overheadCtrl);
    if (cameras == null ||
        bitrate == null ||
        hours == null ||
        days == null ||
        overhead == null) {
      return null;
    }
    return calcNvr(
      NvrInput(
        cameras: cameras,
        bitrateMbps: bitrate,
        hoursPerDay: hours,
        days: days,
        overheadPct: overhead,
      ),
    );
  }

  void _applyPreset(NvrPreset p) {
    final i = p.input;
    _camerasCtrl.text = _fmt(i.cameras);
    _bitrateCtrl.text = _fmt(i.bitrateMbps);
    _hoursCtrl.text = _fmt(i.hoursPerDay);
    _daysCtrl.text = _fmt(i.days);
    _overheadCtrl.text = _fmt(i.overheadPct);
    setState(() {});
  }

  String _fmt(double n) => n == n.roundToDouble() ? '${n.round()}' : '$n';

  @override
  Widget build(BuildContext context) {
    final s = nvrS;
    final t = toolText(kNvrCalcLang);
    final r = _calc();
    final disks = r == null ? 0 : diskCount(r.gbTotal, _diskTb.toDouble());
    final diskTotalGb = disks * _diskTb * kGbPerTb;
    final spareGb = diskTotalGb - (r?.gbTotal ?? 0);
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
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _field('nvr-cameras', s.cameras, _camerasCtrl, '4', 125),
                    _field('nvr-bitrate', s.bitrate, _bitrateCtrl, '4', 145),
                    _field('nvr-hours', s.hours, _hoursCtrl, '24', 145),
                    _field('nvr-days', s.days, _daysCtrl, '30', 125),
                    _field(
                      'nvr-overhead',
                      s.overhead,
                      _overheadCtrl,
                      '10',
                      120,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: s.diskSize,
                  child: ToolDropdown<int>(
                    key: const Key('nvr-disk-size'),
                    value: _diskTb,
                    width: 140,
                    options: [for (final tb in kDiskSizesTb) ('$tb TB', tb)],
                    onChanged: (v) => setState(() => _diskTb = v),
                  ),
                ),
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
                    for (var i = 0; i < kNvrPresets.length; i++)
                      ActionChip(
                        key: Key('nvr-preset-$i'),
                        label: Text(s.presetName(kNvrPresets[i].id)),
                        onPressed: () => _applyPreset(kNvrPresets[i]),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (r == null)
            ToolCard(
              child: ErrorLine(
                message: s.invalid,
                lineKey: const Key('nvr-error'),
              ),
            )
          else
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(s.results),
                  _row(s.hourLabel, formatCapacity(r.gbPerCamPerHour), 'hour'),
                  _row(s.dayLabel, formatCapacity(r.gbPerCamPerDay), 'day'),
                  _row(
                    s.dayAllLabel,
                    formatCapacity(r.gbPerDayTotal),
                    'day-all',
                  ),
                  _row(s.rawLabel, formatCapacity(r.gbRaw), 'raw'),
                  _row(s.totalLabel, formatCapacity(r.gbTotal), 'total'),
                  _row(s.disksLabel, '$disks × $_diskTb TB', 'disks'),
                  _row(
                    s.diskTotalLabel,
                    formatCapacity(diskTotalGb),
                    'disk-total',
                  ),
                  _row(s.spareLabel, formatCapacity(spareGb), 'spare'),
                ],
              ),
            ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(s.bitrateReference),
                Row(
                  children: [
                    _th(s.colResolution, flex: 3),
                    _th(s.colPixels, flex: 2),
                    _th(s.h264, flex: 2),
                    _th(s.h265, flex: 2),
                  ],
                ),
                const Divider(height: 10),
                for (final row in kBitrateReference)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(flex: 3, child: _td(row.name)),
                        Expanded(flex: 2, child: _td(row.pixels)),
                        Expanded(flex: 2, child: _td('${_fmt(row.h264)} Mbps')),
                        Expanded(flex: 2, child: _td('${_fmt(row.h265)} Mbps')),
                      ],
                    ),
                  ),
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
    valueKey: Key('nvr-$key'),
    copyTooltip: nvrS.copied,
    onCopy: () => copyOtherText(context, value, nvrS.copied),
    labelWidth: 160,
  );

  Widget _th(String text, {int flex = 1}) => Expanded(
    flex: flex,
    child: Text(
      text,
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _td(String text) => SelectableText(
    text,
    style: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 12.5,
      fontFamily: 'monospace',
    ),
  );
}
