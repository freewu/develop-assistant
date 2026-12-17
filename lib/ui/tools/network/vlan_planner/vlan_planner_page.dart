import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import '../net_widgets.dart';
import 'vlan_planner_core.dart';
import 'vlan_planner_lang.dart';
import 'vlan_planner_strings.dart';
import '../../../widgets/result_row.dart';

class VlanPlannerPage extends StatefulWidget {
  const VlanPlannerPage({super.key});

  @override
  State<VlanPlannerPage> createState() => _VlanPlannerPageState();
}

class _VlanPlannerPageState extends State<VlanPlannerPage> {
  final _base = TextEditingController(text: kVlanPlanSampleCidr);
  final _start = TextEditingController(text: kVlanPlanSampleStart);
  final _count = TextEditingController(text: kVlanPlanSampleCount);
  final _prefix = TextEditingController();
  String _vendor = 'cisco';

  @override
  void dispose() {
    _base.dispose();
    _start.dispose();
    _count.dispose();
    _prefix.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = vlanPlannerS;
    final t = toolText(kVlanPlannerLang);
    final r = planVlans(
      _base.text,
      int.tryParse(_start.text.trim()),
      int.tryParse(_count.text.trim()),
      _prefix.text.trim().isEmpty ? null : int.tryParse(_prefix.text.trim()),
    );
    final error = _prefix.text.trim().isNotEmpty &&
            int.tryParse(_prefix.text.trim()) == null
        ? 'invalidPrefix'
        : r.error;
    final config = error == null ? buildVlanConfig(r.rows, _vendor) : '';
    String errorText(String code) => switch (code) {
      'invalidCidr' => s.invalidCidr,
      'invalidCount' => s.invalidCount,
      'invalidVlan' => s.invalidVlan,
      'vlanOverflow' => s.vlanOverflow,
      'invalidPrefix' => s.invalidPrefix,
      'prefixTooSmall' => s.prefixTooSmall,
      'notEnoughSubnets' => s.notEnoughSubnets,
      _ => s.invalidCidr,
    };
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
                  label: s.baseLabel,
                  child: ToolField(
                    fieldKey: const Key('vlan-plan-base'),
                    controller: _base,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: LabeledField(
                        label: s.startLabel,
                        child: ToolField(
                          fieldKey: const Key('vlan-plan-start'),
                          controller: _start,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LabeledField(
                        label: s.countLabel,
                        child: ToolField(
                          fieldKey: const Key('vlan-plan-count'),
                          controller: _count,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.prefixLabel,
                  child: ToolField(
                    fieldKey: const Key('vlan-plan-prefix'),
                    controller: _prefix,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (error != null)
            ToolCard(
              child: ErrorLine(
                message: errorText(error),
                lineKey: const Key('vlan-plan-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(
                    s.plan,
                    trailing: NetButton(
                      label: s.exportCsv,
                      icon: Icons.download_rounded,
                      onPressed: () =>
                          copyOtherText(context, planToCsv(r.rows), netS.copiedCsv),
                    ),
                  ),
                  Text(
                    s.summaryText(r.base, r.count, r.newPrefix),
                    key: const Key('vlan-plan-summary'),
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  NetTable(
                    minWidth: 900,
                    columns: [
                      NetColumn(s.vlanId, width: 56, mono: true),
                      NetColumn(s.name, width: 80, mono: true),
                      NetColumn(s.cidr, flex: 2, mono: true),
                      NetColumn(s.mask, flex: 2, mono: true),
                      NetColumn(s.gateway, flex: 2, mono: true),
                      NetColumn(s.range, flex: 3, mono: true),
                      NetColumn(s.broadcast, flex: 2, mono: true),
                      NetColumn(s.usable, width: 70, mono: true),
                    ],
                    rows: [
                      for (final row in r.rows)
                        [
                          '${row.vlanId}',
                          row.name,
                          row.cidr,
                          row.mask,
                          row.first,
                          '${row.first} ~ ${row.last}',
                          row.broadcast,
                          '${row.usable}',
                        ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(
                    s.config,
                    trailing: NetButton(
                      label: s.copyConfig,
                      icon: Icons.copy_rounded,
                      onPressed: () =>
                          copyOtherText(context, config, netS.copiedConfig),
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    children: [
                      ChoiceChip(
                        label: Text(s.cisco),
                        selected: _vendor == 'cisco',
                        onSelected: (_) => setState(() => _vendor = 'cisco'),
                      ),
                      ChoiceChip(
                        label: Text(s.huawei),
                        selected: _vendor == 'huawei',
                        onSelected: (_) => setState(() => _vendor = 'huawei'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    config,
                    key: const Key('vlan-plan-config'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
