import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'ip_check_core.dart';
import 'ip_check_lang.dart';
import 'ip_check_strings.dart';
import '../../../widgets/result_row.dart';
import '../net_strings.dart';

class IpCheckPage extends StatefulWidget {
  const IpCheckPage({super.key});

  @override
  State<IpCheckPage> createState() => _IpCheckPageState();
}

class _IpCheckPageState extends State<IpCheckPage> {
  final _ctrl = TextEditingController(text: kIpCheckSample);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ipCheckS;
    final t = toolText(kIpCheckLang);
    final r = classifyIpv4Batch(_ctrl.text);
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
                    fieldKey: const Key('ip-check-input'),
                    controller: _ctrl,
                    maxLines: 8,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.total(r.rows.length),
                  key: const Key('ip-check-total'),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                if (r.summary.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final code in kIpCategories)
                        if (r.summary[code] != null)
                          Chip(
                            label: Text('${s.categoryLabel(code)}: ${r.summary[code]}'),
                            visualDensity: VisualDensity.compact,
                          ),
                    ],
                  ),
                ],
                if (r.invalid.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  NetNotice(
                    isError: true,
                    message: '${s.invalidInput}: ${r.invalid.join(', ')}',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: NetTable(
              minWidth: 640,
              emptyText: s.empty,
              columns: [
                NetColumn(s.ip, flex: 3, mono: true),
                NetColumn(s.category, flex: 3),
                NetColumn(s.range, flex: 2, mono: true),
                NetColumn(s.rfc, width: 90, mono: true),
              ],
              rows: [
                for (final row in r.rows)
                  [
                    row.ip,
                    s.categoryLabel(row.category),
                    row.category == 'invalid'
                        ? netS.none
                        : row.range == 'rest'
                        ? s.publicRest
                        : row.range,
                    row.rfc.isEmpty ? netS.none : row.rfc,
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
