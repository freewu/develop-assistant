import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'route_draw_core.dart';
import 'route_draw_lang.dart';
import 'route_draw_strings.dart';
import '../../../widgets/result_row.dart';
import '../net_strings.dart';

class RouteDrawPage extends StatefulWidget {
  const RouteDrawPage({super.key});

  @override
  State<RouteDrawPage> createState() => _RouteDrawPageState();
}

class _RouteDrawPageState extends State<RouteDrawPage> {
  final _table = TextEditingController(text: kRouteDrawSample);
  final _dest = TextEditingController(text: kRouteDrawDest);

  @override
  void dispose() {
    _table.dispose();
    _dest.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = routeDrawS;
    final t = toolText(kRouteDrawLang);
    final parsed = parseRouteLines(_table.text);
    final lookup = lookupRoute(_dest.text, parsed.routes);
    final steps = lookup.destinationInt == null
        ? const <String>[]
        : routePathSteps(lookup.destination, lookup.matched);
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
                  label: s.tableLabel,
                  child: ToolField(
                    fieldKey: const Key('route-draw-table'),
                    controller: _table,
                    maxLines: 8,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.destLabel,
                  child: ToolField(
                    fieldKey: const Key('route-draw-dest'),
                    controller: _dest,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (parsed.invalid.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  NetNotice(
                    isError: true,
                    message: '${s.invalidLines}: ${parsed.invalid.join(' | ')}',
                  ),
                ],
                if (parsed.duplicateCidrs.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  NetNotice(
                    isError: false,
                    message: '${s.duplicates}: ${parsed.duplicateCidrs.join(', ')}',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (lookup.error != null)
            ToolCard(
              child: ErrorLine(
                message: s.invalidDest,
                lineKey: const Key('route-draw-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(s.path),
                  if (lookup.matched == null)
                    Text(
                      s.noRoute,
                      key: const Key('route-draw-path'),
                      style: TextStyle(color: AppColors.error, fontSize: 12.5),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    steps[i],
                                    key: i == steps.length - 1
                                        ? const Key('route-draw-path')
                                        : null,
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 12.5,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  NetActions(
                    children: [
                      NetButton(
                        label: netS.copy,
                        icon: Icons.copy_rounded,
                        onPressed: () => copyOtherText(
                          context,
                          steps.join('\n'),
                          netS.copied,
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
                  OtherSectionTitle(s.candidates),
                  NetTable(
                    minWidth: 680,
                    columns: [
                      NetColumn(s.status, width: 80),
                      NetColumn(s.cidr, flex: 2, mono: true),
                      NetColumn(s.nextHop, flex: 2, mono: true),
                      NetColumn(s.metric, width: 64, mono: true),
                      NetColumn(s.iface, width: 84, mono: true),
                    ],
                    rows: [
                      for (final c in lookup.candidates)
                        [
                          c.longest
                              ? s.best
                              : c.matched
                              ? s.matchText
                              : s.miss,
                          c.route.cidr,
                          c.route.nextHop,
                          '${c.route.metric}',
                          c.route.iface.isEmpty ? '-' : c.route.iface,
                        ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
