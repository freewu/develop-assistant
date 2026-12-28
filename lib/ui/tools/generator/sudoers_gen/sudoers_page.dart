import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../other/ops_widgets.dart';
import '../generator_common.dart';
import 'sudoers_core.dart';
import 'sudoers_lang.dart';
import 'sudoers_strings.dart';

class SudoersPage extends StatefulWidget {
  const SudoersPage({super.key});

  @override
  State<SudoersPage> createState() => _SudoersPageState();
}

class _SudoersPageState extends State<SudoersPage> {
  SudoersInput _inp = kDefaultSudoersInput;
  late final TextEditingController _target;
  late final TextEditingController _runas;
  late final TextEditingController _hosts;
  late final TextEditingController _policy;
  late final TextEditingController _comment;
  late final TextEditingController _commands;

  @override
  void initState() {
    super.initState();
    _target = TextEditingController(text: _inp.target);
    _runas = TextEditingController(text: _inp.runas);
    _hosts = TextEditingController(text: _inp.hosts);
    _policy = TextEditingController(text: _inp.policyName);
    _comment = TextEditingController(text: _inp.comment);
    _commands = TextEditingController(text: _inp.commands);
  }

  @override
  void dispose() {
    for (final c in <TextEditingController>[
      _target,
      _runas,
      _hosts,
      _policy,
      _comment,
      _commands,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _patch(SudoersInput next) => setState(() => _inp = next);

  void _applyPreset(SudoersPreset p) {
    final next = p.input;
    setState(() {
      _inp = next;
      _target.text = next.target;
      _runas.text = next.runas;
      _hosts.text = next.hosts;
      _policy.text = next.policyName;
      _comment.text = next.comment;
      _commands.text = next.commands;
    });
  }

  Widget _riskTag(String label, SudoRiskLevel level, {Key? textKey}) {
    final color = switch (level) {
      SudoRiskLevel.high => AppColors.error,
      SudoRiskLevel.medium => AppColors.warning,
      SudoRiskLevel.low => AppColors.primary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        key: textKey,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = sudoersS;
    final info = toolText(kSudoersLang);
    final inp = _inp;
    final configText = buildSudoers(inp);
    final commandsText = buildSudoersCommands(inp);
    final errors = validateSudoers(inp);
    final risks = checkSudoRisks(inp);
    final level = overallSudoRisk(risks);
    final parsed = parseCommands(inp.commands);
    final cmdCount = inp.mode == SudoCommandMode.all
        ? 0
        : parsed.commands.length;
    final targetName = inp.targetType == SudoTargetType.group
        ? '%${inp.target.trim()}'
        : inp.target.trim();
    final targetFile =
        '/etc/sudoers.d/${inp.policyName.trim().isEmpty ? 'policy' : inp.policyName.trim()}';

    return GeneratorToolPage(
      title: info.name,
      subtitle: info.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GeneratorBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                GeneratorSectionTitle(s.presetsTitle),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final p in kSudoersPresets)
                      Tooltip(
                        message: s.presetDesc(p),
                        child: OpsSmallButton(
                          key: Key('sudo-preset-${p.key}'),
                          label: s.presetLabel(p),
                          onTap: () => _applyPreset(p),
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
              children: <Widget>[
                GeneratorSectionTitle(s.targetTitle),
                LabeledField(
                  label: s.targetTypeLabel,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: opsChoiceBar<SudoTargetType>(
                      value: inp.targetType,
                      keyPrefix: 'sudo-target-type',
                      options: <(SudoTargetType, String)>[
                        (
                          SudoTargetType.user,
                          s.targetTypeOption(SudoTargetType.user),
                        ),
                        (
                          SudoTargetType.group,
                          s.targetTypeOption(SudoTargetType.group),
                        ),
                      ],
                      onChanged: (v) => _patch(inp.copyWith(targetType: v)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    SizedBox(
                      width: 170,
                      child: LabeledField(
                        label: s.targetLabel,
                        child: ToolField(
                          fieldKey: const Key('sudo-target'),
                          controller: _target,
                          onChanged: (v) => _patch(inp.copyWith(target: v)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      child: LabeledField(
                        label: s.runasLabel,
                        child: ToolField(
                          fieldKey: const Key('sudo-runas'),
                          controller: _runas,
                          onChanged: (v) => _patch(inp.copyWith(runas: v)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      child: LabeledField(
                        label: s.hostsLabel,
                        child: ToolField(
                          fieldKey: const Key('sudo-hosts'),
                          controller: _hosts,
                          onChanged: (v) => _patch(inp.copyWith(hosts: v)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: LabeledField(
                        label: s.policyLabel,
                        child: ToolField(
                          fieldKey: const Key('sudo-policy'),
                          controller: _policy,
                          onChanged: (v) => _patch(inp.copyWith(policyName: v)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 260,
                      child: LabeledField(
                        label: s.commentLabel,
                        child: ToolField(
                          fieldKey: const Key('sudo-comment'),
                          controller: _comment,
                          onChanged: (v) => _patch(inp.copyWith(comment: v)),
                        ),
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
              children: <Widget>[
                GeneratorSectionTitle(s.scopeTitle),
                Align(
                  alignment: Alignment.centerLeft,
                  child: opsChoiceBar<SudoCommandMode>(
                    value: inp.mode,
                    keyPrefix: 'sudo-mode',
                    options: <(SudoCommandMode, String)>[
                      (SudoCommandMode.whitelist, s.modeWhitelist),
                      (SudoCommandMode.all, s.modeAll),
                    ],
                    onChanged: (v) => _patch(inp.copyWith(mode: v)),
                  ),
                ),
                if (inp.mode == SudoCommandMode.whitelist) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    s.commandsDesc,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  LabeledField(
                    label: s.commandsLabel,
                    child: OpsTextArea(
                      fieldKey: const Key('sudo-commands'),
                      controller: _commands,
                      hint: '/bin/systemctl restart nginx',
                      maxLines: 6,
                      onChanged: (v) => _patch(inp.copyWith(commands: v)),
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
              children: <Widget>[
                GeneratorSectionTitle(s.optionsTitle),
                KeyedSubtree(
                  key: const Key('sudo-nopasswd'),
                  child: OpsCheckTile(
                    label: s.nopasswdLabel,
                    checked: inp.nopasswd,
                    onChanged: (v) => _patch(inp.copyWith(nopasswd: v)),
                  ),
                ),
                KeyedSubtree(
                  key: const Key('sudo-noexec'),
                  child: OpsCheckTile(
                    label: s.noexecLabel,
                    checked: inp.noexec,
                    onChanged: (v) => _patch(inp.copyWith(noexec: v)),
                  ),
                ),
                KeyedSubtree(
                  key: const Key('sudo-setenv'),
                  child: OpsCheckTile(
                    label: s.setenvLabel,
                    checked: inp.setenv,
                    onChanged: (v) => _patch(inp.copyWith(setenv: v)),
                  ),
                ),
                KeyedSubtree(
                  key: const Key('sudo-logio'),
                  child: OpsCheckTile(
                    label: s.logIoLabel,
                    checked: inp.logIo,
                    onChanged: (v) => _patch(inp.copyWith(logIo: v)),
                  ),
                ),
              ],
            ),
          ),
          if (errors.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  GeneratorSectionTitle(s.errorsTitle),
                  for (var i = 0; i < errors.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: OpsNotice(
                        message: s.errorText(errors[i]),
                        isError: true,
                        lineKey: Key('sudo-error-$i'),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                GeneratorSectionTitle(s.resultTitle),
                OpsCodeBlock(
                  text: configText,
                  copyLabel: s.copyConfig,
                  copiedLabel: s.copied,
                  textKey: const Key('sudo-config'),
                ),
                const SizedBox(height: 8),
                OpsValueRow(
                  label: s.targetFile,
                  value: targetFile,
                  valueKey: const Key('sudo-target-file'),
                ),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: <Widget>[
                    Text(
                      s.targetSummary(targetName),
                      key: const Key('sudo-summary-target'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      s.commandCount(cmdCount),
                      key: const Key('sudo-summary-commands'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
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
              children: <Widget>[
                GeneratorSectionTitle(s.riskTitle),
                Row(
                  children: <Widget>[
                    Text(
                      '${s.riskLevelLabel}: ',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    _riskTag(
                      s.riskLabel(level),
                      level,
                      textKey: const Key('sudo-risk-level'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (risks.isEmpty)
                  Text(
                    s.noRisk,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  )
                else
                  for (var i = 0; i < risks.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        key: Key('sudo-risk-$i'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _riskTag(s.riskLabel(risks[i].level), risks[i].level),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.riskText(risks[i]),
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                                height: 1.45,
                              ),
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
              children: <Widget>[
                GeneratorSectionTitle(s.commandsTitle),
                OpsCodeBlock(
                  text: commandsText,
                  copyLabel: s.copyCommands,
                  copiedLabel: s.copied,
                  textKey: const Key('sudo-commands-block'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                GeneratorSectionTitle(s.tipsTitle),
                for (final t in s.tips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          t.$1,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            height: 1.45,
                          ),
                        ),
                        if (t.$2.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              t.$2,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11.5,
                                fontFamily: 'monospace',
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
