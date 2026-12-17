import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'cidr_visualizer_core.dart';
import 'cidr_visualizer_lang.dart';
import 'cidr_visualizer_strings.dart';
import '../../../widgets/result_row.dart';

class CidrVisualizerPage extends StatefulWidget {
  const CidrVisualizerPage({super.key});

  @override
  State<CidrVisualizerPage> createState() => _CidrVisualizerPageState();
}

class _CidrVisualizerPageState extends State<CidrVisualizerPage> {
  final _ctrl = TextEditingController(text: kCidrVisSample);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color _barColor(int idx) {
    final colors = <Color>[
      AppColors.primary,
      AppColors.secondary,
      AppColors.tertiary,
      AppColors.violet,
      AppColors.orange,
      AppColors.warning,
      AppColors.keyOperator,
      AppColors.textSecondary,
    ];
    return colors[idx % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final s = cidrVisS;
    final t = toolText(kCidrVisualizerLang);
    final r = visualizeCidrs(_ctrl.text);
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
                    fieldKey: const Key('cidr-vis-input'),
                    controller: _ctrl,
                    maxLines: 7,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (r.invalid.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  NetNotice(
                    isError: true,
                    message: '${s.invalidLines}: ${r.invalid.join(', ')}',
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
                OtherSectionTitle(s.addressSpace),
                if (r.isEmpty)
                  Text(s.none, style: TextStyle(color: AppColors.textSecondary, fontSize: 12))
                else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        r.spanStart,
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'monospace',
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        r.spanEnd,
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'monospace',
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (final bar in r.bars)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: _barColor(bar.colorIndex),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${bar.cidr} · ${bar.size}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontFamily: 'monospace',
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (bar.overlapWith.isNotEmpty)
                                Text(
                                  '⚠ ${bar.overlapWith.length}',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.warning,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          SizedBox(
                            height: 14,
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final w = constraints.maxWidth;
                                final left = bar.leftPercent / 100 * w;
                                final width =
                                    (bar.widthPercent / 100 * w).clamp(2.0, w);
                                return Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceHigher,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    Positioned(
                                      left: left,
                                      width: width,
                                      top: 0,
                                      bottom: 0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: _barColor(bar.colorIndex),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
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
                OtherSectionTitle(s.stats),
                _stat(s.span, '${r.spanStart} ~ ${r.spanEnd} (${r.spanSize})'),
                _stat(s.totalAssigned, '${r.totalAssigned}'),
                _stat(s.unionSize, '${r.unionSize}'),
                _stat(s.overlapSize, '${r.overlapSize}'),
                _stat(s.utilization, '${r.utilizationPercent.toStringAsFixed(2)}%'),
                _stat(s.overlapPercent, '${r.overlapPercent.toStringAsFixed(2)}%'),
                const SizedBox(height: 8),
                OtherSectionTitle(s.overlaps),
                if (r.overlapPairs.isEmpty)
                  Text(s.noOverlaps, style: TextStyle(color: AppColors.textSecondary, fontSize: 12))
                else
                  for (final p in r.overlapPairs)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber_rounded, size: 14, color: AppColors.warning),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              s.overlapLabel(
                                p.a,
                                p.b,
                                p.overlapStart,
                                p.overlapEnd,
                                p.overlapSize,
                              ),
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

  Widget _stat(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        SizedBox(
          width: 150,
          child: Text(
            label,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ),
        Expanded(
          child: SelectableText(
            value,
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
