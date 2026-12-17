import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import '../netaddr.dart';
import 'cidr_overlap_core.dart';
import 'cidr_overlap_lang.dart';
import 'cidr_overlap_strings.dart';
import '../../../widgets/result_row.dart';
import '../net_strings.dart';

class CidrOverlapPage extends StatefulWidget {
  const CidrOverlapPage({super.key});

  @override
  State<CidrOverlapPage> createState() => _CidrOverlapPageState();
}

class _CidrOverlapPageState extends State<CidrOverlapPage> {
  final _ctrl = TextEditingController(text: kCidrOverlapSample);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = cidrOverlapS;
    final t = toolText(kCidrOverlapLang);
    final r = detectCidrOverlaps(_ctrl.text);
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
                    fieldKey: const Key('cidr-overlap-input'),
                    controller: _ctrl,
                    maxLines: 8,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      s.summaryText(
                        r.rows.length,
                        r.totalValid,
                        r.pairs.length,
                        r.groups.length,
                      ),
                      key: const Key('cidr-overlap-summary'),
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    NetButton(
                      label: s.exportCsv,
                      icon: Icons.download_rounded,
                      onPressed: r.rows.isEmpty
                          ? null
                          : () => copyOtherText(
                              context,
                              overlapReportCsv(r),
                              netS.copiedCsv,
                            ),
                    ),
                  ],
                ),
                if (r.invalid.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  NetNotice(
                    isError: true,
                    message: '${netS.invalidLines}: ${r.invalid.join(', ')}',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(s.input),
                NetTable(
                  minWidth: 680,
                  emptyText: s.noP,
                  columns: [
                    NetColumn(s.input, flex: 2, mono: true),
                    NetColumn(s.cidr, flex: 2, mono: true),
                    NetColumn(s.prefix, width: 56, mono: true),
                    NetColumn(s.range, flex: 3, mono: true),
                    NetColumn(s.size, width: 84, mono: true),
                  ],
                  rows: [
                    for (final row in r.rows)
                      row.valid
                          ? [
                              row.input,
                              row.cidr,
                              '/${row.prefix}',
                              '${intToIpv4(row.start)} ~ ${intToIpv4(row.end)}',
                              '${row.size}',
                            ]
                          : [row.input, '-', '-', '-', s.invalid],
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
                OtherSectionTitle(s.pairs),
                NetTable(
                  minWidth: 680,
                  emptyText: s.noPairs,
                  columns: [
                    NetColumn(s.networkA, flex: 2, mono: true),
                    NetColumn(s.networkB, flex: 2, mono: true),
                    NetColumn(s.overlapRange, flex: 3, mono: true),
                    NetColumn(s.overlapSize, width: 100, mono: true),
                  ],
                  rows: [
                    for (final p in r.pairs)
                      [
                        p.a,
                        p.b,
                        '${p.overlapStart} ~ ${p.overlapEnd}',
                        '${p.overlapSize}',
                      ],
                  ],
                ),
                const SizedBox(height: 12),
                OtherSectionTitle(s.groups),
                if (r.groups.isEmpty)
                  Text(s.noGroups, style: TextStyle(color: AppColors.textSecondary, fontSize: 12))
                else
                  for (final g in r.groups)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.link_rounded, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              s.groupText(g.members, g.cidrs.join(', '), g.rangeStart, g.rangeEnd),
                              style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
                            ),
                          ),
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
}
