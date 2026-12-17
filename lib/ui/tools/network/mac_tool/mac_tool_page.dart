import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'mac_tool_core.dart';
import 'mac_tool_lang.dart';
import 'mac_tool_strings.dart';
import '../../../widgets/result_row.dart';

class MacToolPage extends StatefulWidget {
  const MacToolPage({super.key});

  @override
  State<MacToolPage> createState() => _MacToolPageState();
}

class _MacToolPageState extends State<MacToolPage> {
  final _ctrl = TextEditingController(text: kMacSample);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _flags(MacRow row) {
    final s = macS;
    final flags = <String>[];
    if (row.isMulticast) flags.add(s.multicast);
    if (row.isLocal) flags.add(s.local);
    if (row.isBroadcast) flags.add(s.broadcast);
    if (row.isZero) flags.add(s.zero);
    return flags.isEmpty ? '-' : flags.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final s = macS;
    final t = toolText(kMacToolLang);
    final rows = analyzeMacBatch(_ctrl.text);
    final validCount = rows.where((r) => r.valid).length;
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
                    fieldKey: const Key('mac-tool-input'),
                    controller: _ctrl,
                    maxLines: 7,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.summary(rows.length, validCount),
                  key: const Key('mac-tool-summary'),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: NetTable(
              minWidth: 880,
              emptyText: s.empty,
              columns: [
                NetColumn(s.input, flex: 2, mono: true),
                NetColumn(s.colon, flex: 2, mono: true),
                NetColumn(s.hyphen, flex: 2, mono: true),
                NetColumn(s.cisco, flex: 2, mono: true),
                NetColumn(s.plain, flex: 2, mono: true),
                NetColumn(s.oui, width: 74, mono: true),
                NetColumn(s.flags, flex: 2),
              ],
              rows: [
                for (final row in rows)
                  row.valid
                      ? [
                          row.input,
                          row.colon,
                          row.hyphen,
                          row.cisco,
                          row.plain,
                          row.oui,
                          _flags(row),
                        ]
                      : [row.input, s.invalid, '-', '-', '-', '-', '-'],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
