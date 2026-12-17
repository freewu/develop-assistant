import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'subnet_tool_core.dart';
import 'subnet_tool_lang.dart';
import 'subnet_tool_strings.dart';
import '../../../widgets/result_row.dart';
import '../net_strings.dart';

class SubnetToolPage extends StatefulWidget {
  const SubnetToolPage({super.key});

  @override
  State<SubnetToolPage> createState() => _SubnetToolPageState();
}

class _SubnetToolPageState extends State<SubnetToolPage> {
  final _cidr = TextEditingController(text: kSplitSampleCidr);
  final _prefix = TextEditingController(text: kSplitSamplePrefix);

  @override
  void dispose() {
    _cidr.dispose();
    _prefix.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = splitS;
    final t = toolText(kSubnetToolLang);
    final baseParsedPrefix = int.tryParse(_cidr.text.trim().split('/').last);
    final prefix = int.tryParse(_prefix.text.trim());
    final r = splitSubnet(_cidr.text, prefix);
    List<int> quickPrefixes() {
      final b = baseParsedPrefix;
      if (b == null || b < 0 || b > 32) return const [24, 25, 26, 27, 28, 30];
      final out = <int>[];
      for (var p = b; p <= 32 && out.length < 6; p++) {
        if (p >= b && p - b <= 10) out.add(p);
      }
      return out.isEmpty ? const [24, 26, 28] : out;
    }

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
                  label: s.cidrLabel,
                  child: ToolField(
                    fieldKey: const Key('subnet-split-input'),
                    controller: _cidr,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.prefixLabel,
                  child: ToolField(
                    fieldKey: const Key('subnet-split-prefix'),
                    controller: _prefix,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final p in quickPrefixes())
                      ActionChip(
                        label: Text('/$p'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          _prefix.text = '$p';
                          setState(() {});
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (r.error != null)
            ToolCard(
              child: ErrorLine(
                message: switch (r.error!) {
                  'invalidCidr' => s.invalidCidr,
                  'invalidPrefix' => s.invalidPrefix,
                  'prefixTooSmall' => s.prefixTooSmall,
                  'tooMany' => s.tooMany,
                  _ => r.error!,
                },
                lineKey: const Key('subnet-split-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(
                    s.summaryText(r.base, r.count, r.newPrefix),
                    trailing: NetButton(
                      label: s.exportCsv,
                      icon: Icons.download_rounded,
                      onPressed: () =>
                          copyOtherText(context, splitToCsv(r), netS.copiedCsv),
                    ),
                  ),
                  NetTable(
                    minWidth: 760,
                    columns: [
                      NetColumn(s.index, width: 40, mono: true),
                      NetColumn(s.network, flex: 2, mono: true),
                      NetColumn(s.prefix, width: 54, mono: true),
                      NetColumn(s.mask, flex: 2, mono: true),
                      NetColumn(s.range, flex: 3, mono: true),
                      NetColumn(s.broadcast, flex: 2, mono: true),
                      NetColumn(s.usable, width: 68, mono: true),
                    ],
                    rows: [
                      for (final row in r.rows)
                        [
                          '${row.index}',
                          row.network,
                          '/${row.prefix}',
                          row.mask,
                          '${row.first} ~ ${row.last}',
                          row.broadcast,
                          '${row.usable}',
                        ],
                    ],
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
