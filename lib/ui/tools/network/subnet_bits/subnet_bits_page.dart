import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import 'subnet_bits_core.dart';
import 'subnet_bits_lang.dart';
import 'subnet_bits_strings.dart';

class SubnetBitsPage extends StatefulWidget {
  const SubnetBitsPage({super.key});

  @override
  State<SubnetBitsPage> createState() => _SubnetBitsPageState();
}

class _SubnetBitsPageState extends State<SubnetBitsPage> {
  final _ctrl = TextEditingController(text: kBitsSamples.first);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = subnetBitsS;
    final t = toolText(kSubnetBitsLang);
    final r = buildSubnetBits(_ctrl.text);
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
                LabeledField(
                  label: s.inputLabel,
                  child: ToolField(
                    fieldKey: const Key('subnet-bits-input'),
                    controller: _ctrl,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final sample in kBitsSamples)
                      ActionChip(
                        label: Text(sample),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          _ctrl.text = sample;
                          setState(() {});
                        },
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
                lineKey: const Key('subnet-bits-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(netS.results),
                  _row(s.family, r.family, 'family'),
                  _row(s.address, r.address, 'address'),
                  _row(s.network, r.networkCidr, 'network'),
                  _row(s.prefix, '/${r.prefix}', 'prefix'),
                  _row(s.totalBits, '${r.totalBits}', 'total-bits'),
                  _row(s.networkBits, '${r.prefix}', 'network-bits'),
                  _row(s.hostBits, '${r.totalBits - r.prefix}', 'host-bits'),
                  _row(s.addressBinary, r.addressBinary, 'address-binary'),
                  _row(s.networkBinary, r.networkBinary, 'network-binary'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(
                    s.networkLegend,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _legendDot(AppColors.primary, s.networkBits),
                        const SizedBox(width: 10),
                        _legendDot(AppColors.surfaceHigher, s.hostBits),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 2,
                    runSpacing: 4,
                    children: [for (final cell in r.bits) _bitCell(cell, s)],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: AppColors.outline),
        ),
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
      ),
    ],
  );

  Widget _bitCell(BitCell cell, SubnetBitsStrings s) => Tooltip(
    message: '${s.bit} #${cell.position} = ${cell.bit}',
    child: Container(
      width: 16,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cell.isNetwork ? AppColors.primary : AppColors.surfaceHigher,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: Text(
        cell.bit,
        style: TextStyle(
          fontSize: 10,
          fontFamily: 'monospace',
          fontWeight: FontWeight.w700,
          color: cell.isNetwork ? AppColors.onPrimary : AppColors.textPrimary,
        ),
      ),
    ),
  );

  Widget _row(String label, String value, String key) => ResultRow(
    label: label,
    value: value,
    copyTooltip: netS.copy,
    onCopy: () => copyOtherText(context, value, netS.copied),
    valueKey: Key('subnet-bits-$key'),
    labelWidth: 112,
  );
}
