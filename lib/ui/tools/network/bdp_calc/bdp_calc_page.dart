import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import 'bdp_calc_lang.dart';
import 'bdp_calc_strings.dart';
import 'bdp_core.dart';

class BdpCalcPage extends StatefulWidget {
  const BdpCalcPage({super.key});

  @override
  State<BdpCalcPage> createState() => _BdpCalcPageState();
}

class _BdpCalcPageState extends State<BdpCalcPage> {
  final _bwCtrl = TextEditingController(text: '100');
  final _rttCtrl = TextEditingController(text: '40');
  BandwidthUnit _unit = BandwidthUnit.mbit;

  @override
  void dispose() {
    _bwCtrl.dispose();
    _rttCtrl.dispose();
    super.dispose();
  }

  BdpResult? _calc() {
    final bw = double.tryParse(_bwCtrl.text.trim().replaceAll(',', ''));
    final rtt = double.tryParse(_rttCtrl.text.trim());
    if (bw == null || rtt == null) return null;
    return calcBdp(bw, _unit, rtt);
  }

  void _applyPreset(BdpPreset p) {
    _bwCtrl.text = p.bandwidth == p.bandwidth.roundToDouble()
        ? '${p.bandwidth.round()}'
        : '${p.bandwidth}';
    _rttCtrl.text = p.rttMs == p.rttMs.roundToDouble()
        ? '${p.rttMs.round()}'
        : '${p.rttMs}';
    setState(() => _unit = p.unit);
  }

  @override
  Widget build(BuildContext context) {
    final s = bdpS;
    final t = toolText(kBdpCalcLang);
    final r = _calc();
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
                  label: s.bandwidth,
                  child: ToolField(
                    fieldKey: const Key('bdp-bandwidth'),
                    controller: _bwCtrl,
                    hint: '100',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final u in kBandwidthUnits)
                      ChoiceChip(
                        key: Key('bdp-unit-${u.name}'),
                        label: Text(bandwidthUnitLabel(u)),
                        selected: _unit == u,
                        onSelected: (_) => setState(() => _unit = u),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.rtt,
                  child: ToolField(
                    fieldKey: const Key('bdp-rtt'),
                    controller: _rttCtrl,
                    hint: '40',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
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
                    for (var i = 0; i < kBdpPresets.length; i++)
                      ActionChip(
                        key: Key('bdp-preset-$i'),
                        label: Text(s.presetName(kBdpPresets[i].id)),
                        onPressed: () => _applyPreset(kBdpPresets[i]),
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
                lineKey: const Key('bdp-error'),
              ),
            )
          else
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(s.results),
                  _row(
                    s.bandwidthLabel,
                    formatBandwidth(r.bandwidthBps),
                    'bandwidth',
                  ),
                  _row(s.bdpBits, formatBits(r.bdpBits), 'bits'),
                  _row(s.bdpBytes, formatBytesIec(r.bdpBytes), 'bytes'),
                  _row(s.inFlight, '${r.inFlightPackets}', 'inflight'),
                  _row(
                    s.recommendWindow,
                    '${formatBytesIec(r.recommendWindowBytes)} (${formatBdpInt(r.recommendWindowBytes)} B)',
                    'window',
                  ),
                  _row(
                    s.needScale,
                    r.needWindowScale ? s.yes : s.no,
                    'scale-needed',
                  ),
                  _row(s.scaleFactor, '${r.windowScale}', 'scale-factor'),
                ],
              ),
            ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(s.rttReference),
                for (final (scene, desc, value) in s.rttRows)
                  _refRow(scene, desc, value),
                const SizedBox(height: 12),
                OtherSectionTitle(s.bandwidthReference),
                for (final (scene, desc, value) in s.bandwidthRows)
                  _refRow(scene, desc, value),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, String key) => ResultRow(
    label: label,
    value: value,
    valueKey: Key('bdp-$key'),
    copyTooltip: bdpS.copied,
    onCopy: () => copyOtherText(context, value, bdpS.copied),
    labelWidth: 150,
  );

  Widget _refRow(String scene, String desc, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                scene,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                desc,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontFamily: 'monospace',
          ),
        ),
      ],
    ),
  );
}
