import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'port_duplex_core.dart';
import 'port_duplex_lang.dart';
import 'port_duplex_strings.dart';
import '../../../widgets/result_row.dart';

class PortDuplexPage extends StatefulWidget {
  const PortDuplexPage({super.key});

  @override
  State<PortDuplexPage> createState() => _PortDuplexPageState();
}

class _PortDuplexPageState extends State<PortDuplexPage> {
  final _ctrl = TextEditingController(text: kPortSample);
  int _expected = 1000;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = portDuplexS;
    final t = toolText(kPortDuplexLang);
    final r = parsePortLines(_ctrl.text, _expected);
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
                    fieldKey: const Key('port-duplex-input'),
                    controller: _ctrl,
                    maxLines: 7,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.expectedLabel,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final preset in kSpeedPresets)
                        ChoiceChip(
                          label: Text('${formatSpeed(preset)} (${preset}M)'),
                          visualDensity: VisualDensity.compact,
                          selected: _expected == preset,
                          onSelected: (_) => setState(() => _expected = preset),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.summary(
                    r.summary.total,
                    r.summary.ok,
                    r.summary.halfDuplex,
                    r.summary.speedMismatch,
                  ),
                  key: const Key('port-duplex-summary'),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                if (r.invalid.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  NetNotice(
                    isError: true,
                    message: '${s.invalid}: ${r.invalid.join(', ')}',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: NetTable(
              minWidth: 560,
              emptyText: s.empty,
              columns: [
                NetColumn(s.port, flex: 2, mono: true),
                NetColumn(s.speed, width: 110, mono: true),
                NetColumn(s.duplex, width: 90),
                NetColumn(s.status, flex: 2),
              ],
              rows: [
                for (final row in r.rows)
                  [
                    row.port,
                    '${formatSpeed(row.speed)} (${row.speed}M)',
                    row.duplex == DuplexMode.full ? s.full : s.half,
                    row.status == 'ok'
                        ? s.ok
                        : row.status == 'warning'
                        ? s.warning
                        : s.error,
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
