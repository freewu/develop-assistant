import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'acl_tool_core.dart';
import 'acl_tool_lang.dart';
import 'acl_tool_strings.dart';
import '../../../widgets/result_row.dart';
import '../net_strings.dart';

class AclToolPage extends StatefulWidget {
  const AclToolPage({super.key});

  @override
  State<AclToolPage> createState() => _AclToolPageState();
}

class _AclToolPageState extends State<AclToolPage> {
  final _ctrl = TextEditingController(text: kAclSample);
  String _vendor = 'cisco';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = aclS;
    final t = toolText(kAclToolLang);
    final r = parseAcl(_ctrl.text);
    final config = buildAclConfig(r.rules, _vendor);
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
                    fieldKey: const Key('acl-input'),
                    controller: _ctrl,
                    maxLines: 8,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${r.rules.length} ${s.rules} / ${r.errors.length} ${s.errors} / ${r.conflicts.length} ${s.conflicts}',
                  key: const Key('acl-summary'),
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
                OtherSectionTitle(s.rules),
                NetTable(
                  minWidth: 680,
                  emptyText: s.noRules,
                  columns: [
                    NetColumn(s.line, width: 44, mono: true),
                    NetColumn(s.action, width: 64),
                    NetColumn(s.protocol, width: 70, mono: true),
                    NetColumn(s.src, flex: 2, mono: true),
                    NetColumn(s.dst, flex: 2, mono: true),
                    NetColumn(s.port, flex: 1, mono: true),
                  ],
                  rows: [
                    for (final rule in r.rules)
                      [
                        '${rule.line}',
                        rule.action,
                        rule.protocol,
                        rule.src.text,
                        rule.dst.text,
                        rule.portOp == null ? '-' : '${rule.portOp} ${rule.port}',
                      ],
                  ],
                ),
                const SizedBox(height: 12),
                OtherSectionTitle(s.conflicts),
                if (r.conflicts.isEmpty)
                  Text(s.noConflicts, style: TextStyle(color: AppColors.textSecondary, fontSize: 12))
                else
                  for (final c in r.conflicts)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber_rounded, size: 14, color: AppColors.warning),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              s.conflictText(c.a, c.b),
                              style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                const SizedBox(height: 12),
                OtherSectionTitle(s.errors),
                if (r.errors.isEmpty)
                  Text(s.noErrors, style: TextStyle(color: AppColors.textSecondary, fontSize: 12))
                else
                  for (final e in r.errors)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.error_outline_rounded, size: 14, color: AppColors.error),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${s.line} ${e.line}: ${s.errorText(e.code)}${e.detail == null ? '' : ' (${e.detail})'} — ${e.raw}',
                              style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(
                  s.config,
                  trailing: Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        label: Text(s.vendorCisco),
                        visualDensity: VisualDensity.compact,
                        selected: _vendor == 'cisco',
                        onSelected: (_) => setState(() => _vendor = 'cisco'),
                      ),
                      ChoiceChip(
                        label: Text(s.vendorHuawei),
                        visualDensity: VisualDensity.compact,
                        selected: _vendor == 'huawei',
                        onSelected: (_) => setState(() => _vendor = 'huawei'),
                      ),
                      NetButton(
                        label: s.copyConfig,
                        icon: Icons.copy_rounded,
                        onPressed: config.isEmpty
                            ? null
                            : () => copyOtherText(context, config, netS.copiedConfig),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigher,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: SelectableText(
                    config.isEmpty ? s.noRules : config,
                    key: const Key('acl-config-output'),
                    style: TextStyle(fontSize: 12, fontFamily: 'monospace', height: 1.5),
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
