import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'dns_record_check_core.dart';
import 'dns_record_check_lang.dart';
import 'dns_record_check_strings.dart';
import '../../../widgets/result_row.dart';

class DnsRecordCheckPage extends StatefulWidget {
  const DnsRecordCheckPage({super.key});

  @override
  State<DnsRecordCheckPage> createState() => _DnsRecordCheckPageState();
}

class _DnsRecordCheckPageState extends State<DnsRecordCheckPage> {
  final _ctrl = TextEditingController(text: kDnsSample);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = dnsCheckS;
    final t = toolText(kDnsRecordCheckLang);
    final r = checkDnsRecords(_ctrl.text);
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
                    fieldKey: const Key('dns-record-input'),
                    controller: _ctrl,
                    maxLines: 10,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.summaryText(r.summary.total, r.summary.ok, r.summary.warning, r.summary.error),
                  key: const Key('dns-record-summary'),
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
                OtherSectionTitle(s.records),
                NetTable(
                  minWidth: 700,
                  emptyText: s.empty,
                  columns: [
                    NetColumn(s.line, width: 44, mono: true),
                    NetColumn(s.name, flex: 2, mono: true),
                    NetColumn(s.ttl, width: 64, mono: true),
                    NetColumn(s.type, width: 70, mono: true),
                    NetColumn(s.value, flex: 3, mono: true),
                    NetColumn(s.status, width: 80),
                  ],
                  rows: [
                    for (final row in r.rows)
                      [
                        '${row.line}',
                        row.name,
                        row.ttl?.toString() ?? '-',
                        row.type ?? '?',
                        row.value,
                        row.status == 'ok'
                            ? s.ok
                            : row.status == 'warning'
                            ? s.warning
                            : s.error,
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
                OtherSectionTitle(s.issues),
                if (r.issues.isEmpty)
                  Text(
                    s.noIssues,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  )
                else
                  for (final issue in r.issues)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: (issue.level == 'error' ? AppColors.error : AppColors.warning)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${s.line} ${issue.line}',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontFamily: 'monospace',
                                color: issue.level == 'error' ? AppColors.error : AppColors.warning,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${s.issueText(issue.code)}${issue.detail == null ? '' : ' (${issue.detail})'}',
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
