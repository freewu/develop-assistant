import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import '../net_widgets.dart';
import 'ip_sort_core.dart';
import 'ip_sort_lang.dart';
import 'ip_sort_strings.dart';
import '../../../widgets/result_row.dart';

class IpSortPage extends StatefulWidget {
  const IpSortPage({super.key});

  @override
  State<IpSortPage> createState() => _IpSortPageState();
}

class _IpSortPageState extends State<IpSortPage> {
  final _ctrl = TextEditingController(text: kIpSortSample);
  bool _dedupe = true;
  bool _descending = false;
  bool _keepPrefix = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  IpSortResult get _result => sortIpList(
    _ctrl.text,
    dedupe: _dedupe,
    descending: _descending,
    keepPrefix: _keepPrefix,
  );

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
    final s = ipSortS;
    final t = toolText(kIpSortLang);
    final r = _result;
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
                    fieldKey: const Key('ip-sort-input'),
                    controller: _ctrl,
                    maxLines: 8,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    FilterChip(
                      key: const Key('ip-sort-dedupe'),
                      label: Text(s.dedupe),
                      selected: _dedupe,
                      onSelected: (v) => setState(() => _dedupe = v),
                    ),
                    FilterChip(
                      key: const Key('ip-sort-descending'),
                      label: Text(s.descending),
                      selected: _descending,
                      onSelected: (v) => setState(() => _descending = v),
                    ),
                    FilterChip(
                      key: const Key('ip-sort-keep-prefix'),
                      label: Text(s.keepPrefix),
                      selected: _keepPrefix,
                      onSelected: (v) => setState(() => _keepPrefix = v),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  s.summary(r.total, r.rows.length, r.invalid.length, r.duplicateCount),
                  key: const Key('ip-sort-summary'),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                if (r.invalid.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  NetNotice(
                    isError: true,
                    message: '${s.invalidInput}: ${r.invalid.join(', ')}',
                  ),
                ],
                const SizedBox(height: 8),
                NetActions(
                  children: [
                    NetButton(
                      label: s.copyResult,
                      icon: Icons.copy_rounded,
                      onPressed: () => copyOtherText(
                        context,
                        sortedToText(r.rows),
                        netS.copiedResult,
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
                OtherSectionTitle(s.sortedResult),
                NetTable(
                  minWidth: 560,
                  emptyText: s.noRows,
                  columns: [
                    NetColumn(s.rank, width: 48),
                    NetColumn(s.ip, flex: 3, mono: true),
                    NetColumn(s.integer, flex: 3, mono: true),
                    NetColumn(s.binary, flex: 4, mono: true),
                  ],
                  rows: [
                    for (final row in r.rows)
                      [
                        '${row.rank}',
                        row.ip,
                        '${row.value}',
                        _bits(row.binary),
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
