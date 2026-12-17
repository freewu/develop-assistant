import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import '../net_widgets.dart';
import 'route_sum_core.dart';
import 'route_sum_lang.dart';
import 'route_sum_strings.dart';
import '../../../widgets/result_row.dart';

class RouteSumPage extends StatefulWidget {
  const RouteSumPage({super.key});

  @override
  State<RouteSumPage> createState() => _RouteSumPageState();
}

class _RouteSumPageState extends State<RouteSumPage> {
  final _ctrl = TextEditingController(text: kRouteSumSample);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _csv(RouteSumResult r) {
    final lines = <String>['Network,Prefix,Range,Addresses'];
    for (final s in r.summary) {
      lines.add('${s.cidr},/${s.prefix},${s.start} - ${s.end},${s.total}');
    }
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final s = routeSumS;
    final t = toolText(kRouteSumLang);
    final r = summarizeRoutes(_ctrl.text);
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
                    fieldKey: const Key('route-sum-input'),
                    controller: _ctrl,
                    maxLines: 7,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.countText(
                    r.inputRows.length + r.invalid.length,
                    r.summary.length,
                    r.invalid.length,
                  ),
                  key: const Key('route-sum-summary'),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                if (r.invalid.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  NetNotice(isError: true, message: '${s.invalid}: ${r.invalid.join(', ')}'),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(
                  s.summary,
                  trailing: r.summary.isEmpty
                      ? null
                      : NetButton(
                          label: s.exportCsv,
                          icon: Icons.download_rounded,
                          onPressed: () =>
                              copyOtherText(context, _csv(r), netS.copiedCsv),
                        ),
                ),
                Text(
                  s.addressesText(r.summaryAddresses),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 6),
                NetTable(
                  minWidth: 520,
                  emptyText: s.noSummary,
                  columns: [
                    NetColumn(s.cidr, flex: 2, mono: true),
                    NetColumn(s.range, flex: 3, mono: true),
                    NetColumn(s.total, width: 96, mono: true),
                  ],
                  rows: [
                    for (final row in r.summary)
                      [row.cidr, '${row.start} ~ ${row.end}', '${row.total}'],
                  ],
                ),
                if (r.inputRows.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  OtherSectionTitle(s.input),
                  NetTable(
                    minWidth: 520,
                    columns: [
                      NetColumn(s.input, flex: 2, mono: true),
                      NetColumn(s.cidr, flex: 2, mono: true),
                      NetColumn(s.range, flex: 3, mono: true),
                    ],
                    rows: [
                      for (final row in r.inputRows)
                        [row.input, row.cidr, '${row.start} ~ ${row.end}'],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
