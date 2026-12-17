import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'ip_protocol_core.dart';
import 'ip_protocol_lang.dart';
import 'ip_protocol_strings.dart';
import '../../../widgets/result_row.dart';

class IpProtocolPage extends StatefulWidget {
  const IpProtocolPage({super.key});

  @override
  State<IpProtocolPage> createState() => _IpProtocolPageState();
}

class _IpProtocolPageState extends State<IpProtocolPage> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ipProtocolS;
    final t = toolText(kIpProtocolLang);
    final result = lookupProtocol(_ctrl.text);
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
                  label: s.searchLabel,
                  child: ToolField(
                    fieldKey: const Key('ip-protocol-input'),
                    controller: _ctrl,
                    hint: s.searchHint,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      s.quick,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    for (final q in kProtocolQuick)
                      ActionChip(
                        label: Text(q),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          _ctrl.text = q;
                          setState(() {});
                        },
                      ),
                    Chip(
                      label: Text(s.matches(result.matches.length)),
                      key: const Key('ip-protocol-count'),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: NetTable(
              minWidth: 620,
              emptyText: s.empty,
              columns: [
                NetColumn(s.number, width: 70, mono: true),
                NetColumn(s.keyword, width: 120, mono: true),
                NetColumn(s.name, flex: 3),
                NetColumn('RFC', width: 100, mono: true),
              ],
              rows: [
                for (final p in result.matches)
                  [
                    '${p.number}',
                    p.keyword,
                    p.name,
                    p.rfc,
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
