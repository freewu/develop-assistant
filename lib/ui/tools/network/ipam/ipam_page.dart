import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'ipam_core.dart';
import 'ipam_lang.dart';
import 'ipam_strings.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/mono_field.dart';

class IpamPage extends StatefulWidget {
  const IpamPage({super.key});

  @override
  State<IpamPage> createState() => _IpamPageState();
}

class _IpamPageState extends State<IpamPage> {
  final _base = TextEditingController(text: kIpamSampleBase);
  final _alloc = TextEditingController(text: kIpamSampleAlloc);
  final _nextPrefix = TextEditingController(text: '24');

  @override
  void dispose() {
    _base.dispose();
    _alloc.dispose();
    _nextPrefix.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ipamS;
    final t = toolText(kIpamLang);
    final np = int.tryParse(_nextPrefix.text.trim());
    final r = planIpam(_base.text, _alloc.text, np);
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
                    fieldKey: const Key('ipam-base'),
                    controller: _base,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.allocLabel,
                  child: ToolField(
                    fieldKey: const Key('ipam-allocations'),
                    controller: _alloc,
                    maxLines: 7,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.nextPrefixLabel,
                  child: ToolField(
                    fieldKey: const Key('ipam-next-prefix'),
                    controller: _nextPrefix,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final p in kIpamPrefixes)
                      ActionChip(
                        label: Text('/$p'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          _nextPrefix.text = '$p';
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
                message: s.invalidBase,
                lineKey: const Key('ipam-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(s.summary),
                  _stat(s.base, '${r.base!.cidr} (${r.base!.size})'),
                  _stat(s.allocated, '${r.allocatedSize}'),
                  _stat(s.free, '${r.freeSize}'),
                  _stat(s.utilization, '${r.utilizationPercent.toStringAsFixed(2)}%'),
                  _stat(s.nextFree, r.nextFree ?? s.none, key: const Key('ipam-next-free')),
                  if (r.invalidLines.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    NetNotice(
                      isError: true,
                      message: '${s.invalidLines}: ${r.invalidLines.join(', ')}',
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
                  OtherSectionTitle(s.allocations),
                  NetTable(
                    minWidth: 680,
                    emptyText: s.noAllocations,
                    columns: [
                      NetColumn(s.name, flex: 2, mono: true),
                      NetColumn(s.cidr, flex: 2, mono: true),
                      NetColumn(s.size, width: 84, mono: true),
                      NetColumn(s.status, width: 120),
                    ],
                    rows: [
                      for (final row in r.allocations)
                        [
                          row.name,
                          row.cidr.isEmpty ? row.input : row.cidr,
                          row.valid ? '${row.size}' : '-',
                          !row.valid
                              ? s.invalid
                              : row.overlap
                              ? s.overlap
                              : row.insideBase
                              ? s.ok
                              : s.outside,
                        ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  OtherSectionTitle(s.freeRanges),
                  NetTable(
                    minWidth: 520,
                    emptyText: s.noFree,
                    columns: [
                      NetColumn(s.freeRanges, flex: 3, mono: true),
                      NetColumn(s.size, width: 90, mono: true),
                    ],
                    rows: [
                      for (final f in r.freeRanges) ['${f.start} ~ ${f.end}', '${f.size}'],
                    ],
                  ),
                  const SizedBox(height: 12),
                  OtherSectionTitle(s.overlaps),
                  if (r.overlaps.isEmpty)
                    Text(s.noOverlaps, style: TextStyle(color: AppColors.textSecondary, fontSize: 12))
                  else
                    for (final o in r.overlaps)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, size: 14, color: AppColors.warning),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                s.overlapText(o.key, o.value),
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
        ],
      ),
    );
  }

  Widget _stat(String label, String value, {Key? key}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        SizedBox(
          width: 150,
          child: Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ),
        Expanded(
          child: SelectableText(
            value,
            key: key,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ],
    ),
  );
}
