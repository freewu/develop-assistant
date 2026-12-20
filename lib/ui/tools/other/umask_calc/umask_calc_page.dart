import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../ops_widgets.dart';
import '../other_common.dart';
import 'umask_calc_lang.dart';
import 'umask_calc_strings.dart';
import 'umask_core.dart';

class UmaskCalcPage extends StatefulWidget {
  const UmaskCalcPage({super.key});

  @override
  State<UmaskCalcPage> createState() => _UmaskCalcPageState();
}

class _UmaskCalcPageState extends State<UmaskCalcPage> {
  final _umaskCtrl = TextEditingController(text: '022');
  int _mode = 0x1a4; // 644

  @override
  void dispose() {
    _umaskCtrl.dispose();
    super.dispose();
  }

  UmaskPerms? get _parsed {
    final u = parseUmask(_umaskCtrl.text);
    return u == null ? null : umaskPerms(u);
  }

  void _toggle(int bit) => setState(() => _mode ^= bit);

  void _setPreset(int mask) {
    _umaskCtrl.text = mask.toRadixString(8).padLeft(3, '0');
    final p = umaskPerms(mask);
    setState(() => _mode = p.fileMode);
  }

  String get _target => '<file>';

  @override
  Widget build(BuildContext context) {
    final s = umaskS;
    final t = toolText(kUmaskCalcLang);
    final p = _parsed;
    final cmds = chmodCommands(_mode, _target);
    final octal = octalOf(_mode);
    final symbolic = symbolicOf(_mode);
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                LabeledField(
                  label: s.umaskLabel,
                  child: ToolField(
                    fieldKey: const Key('umask-input'),
                    controller: _umaskCtrl,
                    hint: s.umaskHint,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (p == null) ...<Widget>[
                  const SizedBox(height: 8),
                  OpsNotice(
                    message: s.umaskInvalid,
                    isError: true,
                    lineKey: const Key('umask-error'),
                  ),
                ] else ...<Widget>[
                  const SizedBox(height: 10),
                  OpsNotice(
                    message: s.defaultDesc(
                      octalOf(p.fileMode),
                      symbolicOf(p.fileMode),
                      octalOf(p.dirMode),
                      symbolicOf(p.dirMode),
                    ),
                    lineKey: const Key('umask-default'),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final (mask, desc) in <(int, String)>[
                      (0x12, s.preset022Desc),
                      (0x17, s.preset027Desc),
                      (0x3f, s.preset077Desc),
                      (0x02, s.preset002Desc),
                    ])
                      OpsSmallButton(
                        key: Key('umask-preset-${mask.toRadixString(8).padLeft(3, '0')}'),
                        label: '${mask.toRadixString(8).padLeft(3, '0')} · $desc',
                        onTap: () => _setPreset(mask),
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
              children: <Widget>[
                OtherSectionTitle(s.bitsTitle),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _bitChip('umask-owner-r', '${s.owner} ${s.read}', 0x100),
                    _bitChip('umask-owner-w', '${s.owner} ${s.write}', 0x80),
                    _bitChip('umask-owner-x', '${s.owner} ${s.exec}', 0x40),
                    _bitChip('umask-group-r', '${s.group} ${s.read}', 0x20),
                    _bitChip('umask-group-w', '${s.group} ${s.write}', 0x10),
                    _bitChip('umask-group-x', '${s.group} ${s.exec}', 0x08),
                    _bitChip('umask-other-r', '${s.others} ${s.read}', 0x04),
                    _bitChip('umask-other-w', '${s.others} ${s.write}', 0x02),
                    _bitChip('umask-other-x', '${s.others} ${s.exec}', 0x01),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  s.special,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _bitChip('umask-setuid', 'setuid (u+s)', 0x800),
                    _bitChip('umask-setgid', 'setgid (g+s)', 0x400),
                    _bitChip('umask-sticky', 'sticky (+t)', 0x200),
                  ],
                ),
                const SizedBox(height: 10),
                ResultRow(
                  label: s.octalMode,
                  value: octal,
                  valueKey: const Key('umask-octal'),
                  copyTooltip: s.copied,
                  onCopy: () => copyOtherText(context, octal, s.copied),
                ),
                ResultRow(
                  label: s.symbolicMode,
                  value: symbolic,
                  valueKey: const Key('umask-symbolic'),
                  copyTooltip: s.copied,
                  onCopy: () => copyOtherText(context, symbolic, s.copied),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(s.commandTitle),
                ResultRow(
                  label: 'chmod',
                  value: cmds.symbolic,
                  valueKey: const Key('umask-chmod-symbolic'),
                  copyTooltip: s.copyCommand,
                  onCopy: () =>
                      copyOtherText(context, cmds.symbolic, s.copied),
                ),
                ResultRow(
                  label: 'chmod',
                  value: cmds.octal,
                  valueKey: const Key('umask-chmod-octal'),
                  copyTooltip: s.copyCommand,
                  onCopy: () => copyOtherText(context, cmds.octal, s.copied),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(s.tableTitle),
                opsTableHeader(<(String, int)>[
                  (s.mode, 2),
                  (s.symbolic, 3),
                  (s.usage, 4),
                  (s.note, 5),
                ]),
                Divider(height: 12, color: AppColors.outline),
                for (final row in kUmaskPermTable)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          flex: 2,
                          child: Text(
                            row.octal,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            row.symbolic,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text(
                            s.rowUsage(row),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 5,
                          child: Text(
                            s.rowNote(row),
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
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

  Widget _bitChip(String key, String label, int bit) {
    final on = _mode & bit != 0;
    return OpsCheckTile(
      key: Key(key),
      label: label,
      checked: on,
      onChanged: (_) => _toggle(bit),
    );
  }
}
