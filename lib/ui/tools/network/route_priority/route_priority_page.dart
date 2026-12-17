import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'route_priority_core.dart';
import 'route_priority_lang.dart';
import 'route_priority_strings.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../../l10n/app_language.dart';

class RoutePriorityPage extends StatefulWidget {
  const RoutePriorityPage({super.key});

  @override
  State<RoutePriorityPage> createState() => _RoutePriorityPageState();
}

class _RoutePriorityPageState extends State<RoutePriorityPage> {
  String _vendor = 'cisco';
  late List<RoutePriorityRow> _rows = [...kRoutePriorities];

  String _sourceLabel(String source) {
    final s = routePriorityS;
    switch (source) {
      case '直连路由':
        return s.language == AppLanguage.zhHans
            ? '直连路由'
            : s.language == AppLanguage.zhHant
            ? '直連路由'
            : s.language == AppLanguage.en
            ? 'Connected'
            : s.language == AppLanguage.ja
            ? '直結ルート'
            : 'Conectada';
      case '静态路由':
        return s.language == AppLanguage.en
            ? 'Static'
            : s.language == AppLanguage.ja
            ? 'スタティック'
            : s.language == AppLanguage.es
            ? 'Estática'
            : source;
      case 'OSPF 外部 (ASE)':
        return s.language == AppLanguage.en
            ? 'OSPF external (ASE)'
            : s.language == AppLanguage.ja
            ? 'OSPF 外部 (ASE)'
            : s.language == AppLanguage.es
            ? 'OSPF externa (ASE)'
            : source;
      case 'EIGRP 外部':
        return s.language == AppLanguage.en
            ? 'EIGRP external'
            : s.language == AppLanguage.ja
            ? 'EIGRP 外部'
            : s.language == AppLanguage.es
            ? 'EIGRP externa'
            : source;
      default:
        return source;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = routePriorityS;
    final t = toolText(kRoutePriorityLang);
    final conflicts = equalPriorityValues(_rows, _vendor);
    final conflictNames = findEqualPriorities(_rows, _vendor);
    final label = _vendor == 'cisco' ? s.ciscoAd : s.huaweiPref;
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
                  label: s.vendorLabel,
                  child: Wrap(
                    spacing: 6,
                    children: [
                      ChoiceChip(
                        label: Text(s.vendorCisco),
                        selected: _vendor == 'cisco',
                        onSelected: (_) => setState(() => _vendor = 'cisco'),
                      ),
                      ChoiceChip(
                        label: Text(s.vendorHuawei),
                        selected: _vendor == 'huawei',
                        onSelected: (_) => setState(() => _vendor = 'huawei'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                NetActions(
                  children: [
                    NetButton(
                      label: s.sortAsc,
                      icon: Icons.sort_rounded,
                      onPressed: () => setState(() {
                        _rows = sortRoutePriorities(_rows, _vendor);
                      }),
                    ),
                    NetButton(
                      label: s.reset,
                      icon: Icons.refresh_rounded,
                      onPressed: () => setState(() {
                        _rows = [...kRoutePriorities];
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  s.dragHint,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  itemCount: _rows.length,
                  onReorderItem: (oldIndex, newIndex) {
                    setState(() {
                      _rows = moveRouteRow(_rows, oldIndex, newIndex);
                    });
                  },
                  itemBuilder: (context, index) {
                    final row = _rows[index];
                    final value = _vendor == 'cisco' ? row.ciscoAd : row.huaweiPref;
                    final conflict = value != null && conflicts.contains(value);
                    return Container(
                      key: ValueKey(row.id),
                      padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.outline),
                          ),
                        ),
                        child: Row(
                          children: [
                            ReorderableDragStartListener(
                              index: index,
                              child: Icon(
                                Icons.drag_indicator_rounded,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            SizedBox(
                              width: 118,
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 64,
                              child: Text(
                                value == null ? s.none : '$value',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.w700,
                                  color: conflict
                                      ? AppColors.warning
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                _sourceLabel(row.source),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                row.note,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                OtherSectionTitle(s.equalTitle),
                if (conflicts.isEmpty)
                  Text(
                    s.noConflict,
                    key: const Key('route-priority-conflicts'),
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  )
                else
                  for (var i = 0; i < conflicts.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 14,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              s.equalValue(
                                conflicts[i],
                                conflictNames.where((n) {
                                  final row = _rows.firstWhere((r) => r.source == n);
                                  final v = _vendor == 'cisco'
                                      ? row.ciscoAd
                                      : row.huaweiPref;
                                  return v == conflicts[i];
                                }).map(_sourceLabel).join(' / '),
                              ),
                              key: Key('route-priority-conflict-$i'),
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                              ),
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
