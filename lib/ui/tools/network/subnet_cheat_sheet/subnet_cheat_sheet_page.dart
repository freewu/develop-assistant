import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import '../net_widgets.dart';
import 'subnet_cheat_sheet_core.dart';
import 'subnet_cheat_sheet_lang.dart';
import 'subnet_cheat_sheet_strings.dart';
import '../../../widgets/result_row.dart';

class SubnetCheatSheetPage extends StatefulWidget {
  const SubnetCheatSheetPage({super.key});

  @override
  State<SubnetCheatSheetPage> createState() => _SubnetCheatSheetPageState();
}

class _SubnetCheatSheetPageState extends State<SubnetCheatSheetPage> {
  final _filter = TextEditingController();
  final _all = buildCheatSheet();

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  List<CheatRow> get _rows {
    final q = _filter.text.trim().replaceAll('/', '');
    if (q.isEmpty) return _all;
    return _all.where((r) => r.prefix.toString().startsWith(q)).toList();
  }

  String _bits(String binary) {
    final buf = StringBuffer();
    for (var i = 0; i < binary.length; i += 8) {
      if (i > 0) buf.write(' ');
      buf.write(binary.substring(i, i + 8));
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final s = cheatS;
    final t = toolText(kSubnetCheatSheetLang);
    final rows = _rows;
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
                  label: s.filterLabel,
                  child: ToolField(
                    fieldKey: const Key('subnet-cheat-filter'),
                    controller: _filter,
                    hint: s.filterHint,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                NetActions(
                  children: [
                    NetButton(
                      label: s.all,
                      onPressed: () {
                        _filter.clear();
                        setState(() {});
                      },
                    ),
                    NetButton(
                      label: netS.exportCsv,
                      icon: Icons.copy_rounded,
                      onPressed: () => copyOtherText(
                        context,
                        cheatToCsv(rows),
                        netS.copiedCsv,
                      ),
                    ),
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
                NetTable(
                  minWidth: 700,
                  emptyText: s.noMatch,
                  columns: [
                    NetColumn(s.prefix, width: 56),
                    NetColumn(s.mask, flex: 2, mono: true),
                    NetColumn(s.wildcard, flex: 2, mono: true),
                    NetColumn(s.total, flex: 2, mono: true),
                    NetColumn(s.usable, flex: 2, mono: true),
                    NetColumn(s.binary, flex: 4, mono: true),
                  ],
                  rows: [
                    for (final r in rows)
                      [
                        '/${r.prefix}',
                        r.mask,
                        r.wildcard,
                        '${r.total}',
                        '${r.usable}',
                        _bits(r.binary),
                      ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
