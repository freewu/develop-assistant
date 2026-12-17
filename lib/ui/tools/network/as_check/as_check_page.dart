import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'as_check_core.dart';
import 'as_check_lang.dart';
import 'as_check_strings.dart';
import '../../../widgets/result_row.dart';
import '../net_strings.dart';

class AsCheckPage extends StatefulWidget {
  const AsCheckPage({super.key});

  @override
  State<AsCheckPage> createState() => _AsCheckPageState();
}

class _AsCheckPageState extends State<AsCheckPage> {
  final _ctrl = TextEditingController(text: kAsSample);
  final _peer = TextEditingController(text: '203.0.113.2');
  String _vendor = 'cisco';

  @override
  void dispose() {
    _ctrl.dispose();
    _peer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = asS;
    final t = toolText(kAsCheckLang);
    final r = checkAsBatch(_ctrl.text);
    final firstValid = r.rows.where((row) => row.valid && row.asn != null).firstOrNull;
    final config = firstValid == null
        ? ''
        : buildBgpConfig(firstValid.asn!, _peer.text.trim(), _vendor);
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
                    fieldKey: const Key('as-check-input'),
                    controller: _ctrl,
                    maxLines: 8,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.summaryText(r.rows.length, r.valid, r.invalid, r.privateCount),
                  key: const Key('as-check-summary'),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(s.results),
                NetTable(
                  minWidth: 720,
                  emptyText: s.empty,
                  columns: [
                    NetColumn(s.raw, flex: 2, mono: true),
                    NetColumn(s.asn, flex: 2, mono: true),
                    NetColumn(s.kind, width: 84),
                    NetColumn(s.asplain, flex: 2, mono: true),
                    NetColumn(s.asdot, width: 96, mono: true),
                    NetColumn(s.note, flex: 4),
                  ],
                  rows: [
                    for (final row in r.rows)
                      [
                        row.raw,
                        row.asn?.toString() ?? '-',
                        s.kindLabel(row.kind),
                        row.asplain.isEmpty ? '-' : row.asplain,
                        row.asdot.isEmpty ? '-' : row.asdot,
                        s.noteFor(AsRowKindView(row.asn, row.kind)),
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
                  s.bgpConfig,
                  trailing: Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        label: Text(s.vendorCisco),
                        visualDensity: VisualDensity.compact,
                        selected: _vendor == 'cisco',
                        onSelected: (_) => setState(() => _vendor = 'cisco'),
                      ),
                      ChoiceChip(
                        label: Text(s.vendorHuawei),
                        visualDensity: VisualDensity.compact,
                        selected: _vendor == 'huawei',
                        onSelected: (_) => setState(() => _vendor = 'huawei'),
                      ),
                      NetButton(
                        label: s.copyConfig,
                        icon: Icons.copy_rounded,
                        onPressed: config.isEmpty
                            ? null
                            : () => copyOtherText(context, config, netS.copiedConfig),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                LabeledField(
                  label: s.peerIp,
                  child: ToolField(
                    fieldKey: const Key('as-check-peer'),
                    controller: _peer,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigher,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: SelectableText(
                    config.isEmpty ? netS.none : config,
                    key: const Key('as-check-config'),
                    style: TextStyle(fontSize: 12, fontFamily: 'monospace', height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
