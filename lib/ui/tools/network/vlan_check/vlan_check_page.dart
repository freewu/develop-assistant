import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'vlan_check_core.dart';
import 'vlan_check_lang.dart';
import 'vlan_check_strings.dart';
import '../../../widgets/result_row.dart';

class VlanCheckPage extends StatefulWidget {
  const VlanCheckPage({super.key});

  @override
  State<VlanCheckPage> createState() => _VlanCheckPageState();
}

class _VlanCheckPageState extends State<VlanCheckPage> {
  final _ctrl = TextEditingController(text: kVlanSample);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = vlanCheckS;
    final t = toolText(kVlanCheckLang);
    final r = checkVlanBatch(_ctrl.text);
    String levelLabel(String level) => switch (level) {
      'standard' => s.levelStandard,
      'reserved' => s.levelReserved,
      'extended' => s.levelExtended,
      _ => s.levelInvalid,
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
                  label: s.inputLabel,
                  child: ToolField(
                    fieldKey: const Key('vlan-check-input'),
                    controller: _ctrl,
                    maxLines: 7,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.summaryText(
                    r.total,
                    r.valid,
                    r.invalid,
                    r.duplicates,
                    r.reserved,
                  ),
                  key: const Key('vlan-check-summary'),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: NetTable(
              minWidth: 560,
              emptyText: s.empty,
              columns: [
                NetColumn(s.vlan, width: 78, mono: true),
                NetColumn(s.level, width: 78),
                NetColumn(s.duplicate, width: 72),
                NetColumn(s.note, flex: 3),
              ],
              rows: [
                for (final row in r.rows)
                  [
                    row.vlan == null ? row.raw : '${row.vlan}',
                    levelLabel(row.level),
                    row.duplicate ? s.yes : s.no,
                    row.note,
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
