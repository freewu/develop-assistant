import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'vlan_visualizer_core.dart';
import 'vlan_visualizer_lang.dart';
import 'vlan_visualizer_strings.dart';
import '../../../widgets/result_row.dart';

class VlanVisualizerPage extends StatefulWidget {
  const VlanVisualizerPage({super.key});

  @override
  State<VlanVisualizerPage> createState() => _VlanVisualizerPageState();
}

class _VlanVisualizerPageState extends State<VlanVisualizerPage> {
  final _ctrl = TextEditingController(text: kVlanVisSample);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color _domainColor(int index) {
    const palette = [
      Color(0xFF1677FF),
      Color(0xFF13C2C2),
      Color(0xFF52C41A),
      Color(0xFFFAAD14),
      Color(0xFFEB2F96),
      Color(0xFF722ED1),
      Color(0xFFFA541C),
      Color(0xFF2F54EB),
    ];
    return palette[index % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final s = vlanVisS;
    final t = toolText(kVlanVisualizerLang);
    final r = visualizeVlans(_ctrl.text);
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
                    fieldKey: const Key('vlan-vis-input'),
                    controller: _ctrl,
                    maxLines: 8,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.summaryText(
                    r.broadcastDomainCount,
                    r.trunkPorts.length,
                    r.trunkVlans.length,
                  ),
                  key: const Key('vlan-vis-summary'),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                if (r.invalid.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  NetNotice(
                    isError: true,
                    message: '${s.invalidLines}: ${r.invalid.join(' | ')}',
                  ),
                ],
                if (r.errors.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  NetNotice(
                    isError: true,
                    message: '${s.duplicateErrors}: ${r.errors.join(', ')}',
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
                OtherSectionTitle(s.summary),
                if (r.domains.isEmpty)
                  Text(
                    s.empty,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  )
                else
                  for (var i = 0; i < r.domains.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              color: _domainColor(i),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 70,
                            child: Text(
                              'VLAN ${r.domains[i].vlan}',
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${s.accessPorts}: ${r.domains[i].accessPorts.isEmpty ? s.none : r.domains[i].accessPorts.join(', ')}    ${s.trunkPorts}: ${r.domains[i].trunkPorts.isEmpty ? s.none : r.domains[i].trunkPorts.join(', ')}',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                const SizedBox(height: 12),
                OtherSectionTitle(s.ports),
                NetTable(
                  minWidth: 560,
                  emptyText: s.empty,
                  columns: [
                    NetColumn(s.port, flex: 2, mono: true),
                    NetColumn(s.mode, width: 80),
                    NetColumn(s.vlans, flex: 3, mono: true),
                  ],
                  rows: [
                    for (final p in r.ports)
                      [
                        p.port,
                        p.mode == 'access' ? s.access : s.trunk,
                        p.mode == 'access'
                            ? '${p.vlan}'
                            : p.allowed.join(', '),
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
