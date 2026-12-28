import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../other/ops_widgets.dart';
import '../generator_common.dart';
import 'fail2ban_core.dart';
import 'fail2ban_lang.dart';
import 'fail2ban_strings.dart';

class Fail2banPage extends StatefulWidget {
  const Fail2banPage({super.key});

  @override
  State<Fail2banPage> createState() => _Fail2banPageState();
}

class _Fail2banPageState extends State<Fail2banPage> {
  Fail2banConfig _cfg = kDefaultF2bConfig;
  late final TextEditingController _ignoreip;
  late final TextEditingController _bantime;
  late final TextEditingController _findtime;
  late final TextEditingController _maxretry;
  late final TextEditingController _sshPort;
  late final TextEditingController _webPort;
  late final TextEditingController _customJails;

  @override
  void initState() {
    super.initState();
    _ignoreip = TextEditingController(text: _cfg.ignoreip);
    _bantime = TextEditingController(text: opsFmtNum(_cfg.bantimeValue));
    _findtime = TextEditingController(text: opsFmtNum(_cfg.findtimeValue));
    _maxretry = TextEditingController(text: opsFmtNum(_cfg.maxretry));
    _sshPort = TextEditingController(text: _cfg.sshPort);
    _webPort = TextEditingController(text: _cfg.webPort);
    _customJails = TextEditingController(text: _cfg.customJails);
  }

  @override
  void dispose() {
    for (final c in <TextEditingController>[
      _ignoreip,
      _bantime,
      _findtime,
      _maxretry,
      _sshPort,
      _webPort,
      _customJails,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _patch(Fail2banConfig next) => setState(() => _cfg = next);

  void _applyPreset(Fail2banPreset p) {
    final next = applyF2bPreset(p);
    setState(() {
      _cfg = next;
      _bantime.text = opsFmtNum(next.bantimeValue);
      _findtime.text = opsFmtNum(next.findtimeValue);
      _maxretry.text = opsFmtNum(next.maxretry);
      _sshPort.text = next.sshPort;
      _webPort.text = next.webPort;
    });
  }

  bool _jailOn(String key) => switch (key) {
    'sshd' => _cfg.jails.sshd,
    'nginxHttpAuth' => _cfg.jails.nginxHttpAuth,
    'nginxLimitReq' => _cfg.jails.nginxLimitReq,
    _ => _cfg.jails.nginxBotsearch,
  };

  F2bJails _withJail(String key, bool v) => switch (key) {
    'sshd' => _cfg.jails.copyWith(sshd: v),
    'nginxHttpAuth' => _cfg.jails.copyWith(nginxHttpAuth: v),
    'nginxLimitReq' => _cfg.jails.copyWith(nginxLimitReq: v),
    _ => _cfg.jails.copyWith(nginxBotsearch: v),
  };

  Widget _riskTag(String label, F2bRiskLevel level, {Key? textKey}) {
    final color = switch (level) {
      F2bRiskLevel.high => AppColors.error,
      F2bRiskLevel.medium => AppColors.warning,
      F2bRiskLevel.low => AppColors.primary,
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

  Widget _numAndUnit({
    required String label,
    required Key fieldKey,
    required TextEditingController controller,
    required ValueChanged<String> onValue,
    required BreakTimeUnit unit,
    required Key Function(int) unitKey,
    required ValueChanged<BreakTimeUnit> onUnit,
  }) {
    final s = fail2banS;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
        ),
        const SizedBox(height: 5),
        Row(
          children: <Widget>[
            SizedBox(
              width: 84,
              child: ToolField(
                fieldKey: fieldKey,
                controller: controller,
                onChanged: onValue,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<BreakTimeUnit>(
                  key: unitKey(0),
                  value: unit,
                  isDense: true,
                  dropdownColor: AppColors.surface,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textPrimary,
                  ),
                  items: <DropdownMenuItem<BreakTimeUnit>>[
                    for (final u in BreakTimeUnit.values)
                      DropdownMenuItem<BreakTimeUnit>(
                        value: u,
                        child: Text(s.unitLabel(u)),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) onUnit(v);
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = fail2banS;
    final info = toolText(kFail2banLang);
    final cfg = _cfg;
    final configText = buildJailLocal(cfg);
    final commandText = buildF2bCommands(cfg);
    final errors = validateF2b(cfg);
    final risks = checkF2bRisks(cfg);
    final jailNames = enabledJailNames(cfg);
    final level = overallRisk(risks);
    final banDur = formatDuration(toSeconds(cfg.bantimeValue, cfg.bantimeUnit));
    final findDur = formatDuration(
      toSeconds(cfg.findtimeValue, cfg.findtimeUnit),
    );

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
                    for (final p in kF2bPresets)
                      Tooltip(
                        message: s.presetDesc(p),
                        child: OpsSmallButton(
                          key: Key('f2b-preset-${p.key}'),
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
                GeneratorSectionTitle(s.globalTitle),
                LabeledField(
                  label: s.ignoreipLabel,
                  child: ToolField(
                    fieldKey: const Key('f2b-ignoreip'),
                    controller: _ignoreip,
                    onChanged: (v) => _patch(cfg.copyWith(ignoreip: v)),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    SizedBox(
                      width: 180,
                      child: _numAndUnit(
                        label: s.bantimeLabel,
                        fieldKey: const Key('f2b-bantime'),
                        controller: _bantime,
                        onValue: (v) => _patch(
                          cfg.copyWith(
                            bantimeValue: double.tryParse(v.trim()) ?? 0,
                          ),
                        ),
                        unit: cfg.bantimeUnit,
                        unitKey: (i) => const Key('f2b-bantime-unit'),
                        onUnit: (u) => _patch(cfg.copyWith(bantimeUnit: u)),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: _numAndUnit(
                        label: s.findtimeLabel,
                        fieldKey: const Key('f2b-findtime'),
                        controller: _findtime,
                        onValue: (v) => _patch(
                          cfg.copyWith(
                            findtimeValue: double.tryParse(v.trim()) ?? 0,
                          ),
                        ),
                        unit: cfg.findtimeUnit,
                        unitKey: (i) => const Key('f2b-findtime-unit'),
                        onUnit: (u) => _patch(cfg.copyWith(findtimeUnit: u)),
                      ),
                    ),
                    SizedBox(
                      width: 110,
                      child: LabeledField(
                        label: s.maxretryLabel,
                        child: ToolField(
                          fieldKey: const Key('f2b-maxretry'),
                          controller: _maxretry,
                          onChanged: (v) => _patch(
                            cfg.copyWith(
                              maxretry: double.tryParse(v.trim()) ?? 0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: s.banactionLabel,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: opsChoiceBar<BanAction>(
                      value: cfg.banaction,
                      keyPrefix: 'f2b-banaction',
                      options: <(BanAction, String)>[
                        for (final a in kBanActions)
                          (a.value, s.banActionOptionLabel(a.value)),
                      ],
                      onChanged: (v) => _patch(cfg.copyWith(banaction: v)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                KeyedSubtree(
                  key: const Key('f2b-increment'),
                  child: OpsCheckTile(
                    label: s.incrementLabel,
                    subtitle: s.incrementDesc,
                    checked: cfg.increment,
                    onChanged: (v) => _patch(cfg.copyWith(increment: v)),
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
                GeneratorSectionTitle(s.systemTitle),
                LabeledField(
                  label: s.sshLogLabel,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: opsChoiceBar<SshLogPreset>(
                      value: cfg.sshLogPreset,
                      keyPrefix: 'f2b-ssh-log',
                      options: <(SshLogPreset, String)>[
                        for (final x in kSshLogPresets)
                          (x.value, s.sshLogPresetLabel(x.value)),
                      ],
                      onChanged: (v) => _patch(cfg.copyWith(sshLogPreset: v)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    SizedBox(
                      width: 220,
                      child: LabeledField(
                        label: s.sshPortLabel,
                        child: ToolField(
                          fieldKey: const Key('f2b-ssh-port'),
                          controller: _sshPort,
                          onChanged: (v) => _patch(cfg.copyWith(sshPort: v)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: LabeledField(
                        label: s.webPortLabel,
                        child: ToolField(
                          fieldKey: const Key('f2b-web-port'),
                          controller: _webPort,
                          onChanged: (v) => _patch(cfg.copyWith(webPort: v)),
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
                GeneratorSectionTitle(s.jailsTitle),
                for (final j in kJails)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: KeyedSubtree(
                      key: Key('f2b-jail-${j.key}'),
                      child: OpsCheckTile(
                        label: '${s.jailLabel(j)} [${j.configSection}]',
                        subtitle: s.jailDesc(j),
                        checked: _jailOn(j.key),
                        onChanged: (v) =>
                            _patch(cfg.copyWith(jails: _withJail(j.key, v))),
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                LabeledField(
                  label: s.customJailsTitle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        s.customJailsDesc,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      OpsTextArea(
                        fieldKey: const Key('f2b-custom-jails'),
                        controller: _customJails,
                        hint: s.customJailsHint,
                        maxLines: 2,
                        onChanged: (v) => _patch(cfg.copyWith(customJails: v)),
                      ),
                    ],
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
                        lineKey: Key('f2b-error-$i'),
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
                  textKey: const Key('f2b-config'),
                ),
                const SizedBox(height: 8),
                OpsValueRow(
                  label: s.targetFile,
                  value: '/etc/fail2ban/jail.local',
                  valueKey: const Key('f2b-target'),
                ),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: <Widget>[
                    Text(
                      s.jailCount(jailNames.length),
                      key: const Key('f2b-summary-jails'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      s.banTime(banDur),
                      key: const Key('f2b-summary-bantime'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      s.findRetry(findDur, opsFmtNum(cfg.maxretry)),
                      key: const Key('f2b-summary-findtime'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      s.banAction(cfg.banaction.value),
                      key: const Key('f2b-summary-banaction'),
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
                      textKey: const Key('f2b-risk-level'),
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
                        key: Key('f2b-risk-$i'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _riskTag(s.riskLabel(risks[i].level), risks[i].level),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.errorText(risks[i].text),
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
                  text: commandText,
                  copyLabel: s.copyCommands,
                  copiedLabel: s.copied,
                  textKey: const Key('f2b-commands'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                GeneratorSectionTitle(s.jailRefTitle),
                opsTableHeader(<(String, int)>[
                  (s.colJail, 22),
                  (s.colLogFile, 30),
                  (s.colBehavior, 20),
                  (s.colNote, 28),
                ]),
                const SizedBox(height: 6),
                for (final j in kJails)
                  Padding(
                    key: Key('f2b-jail-ref-${j.key}'),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 22,
                          child: SelectableText(
                            j.configSection,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 30,
                          child: SelectableText(
                            j.logPath,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 20,
                          child: Text(
                            s.jailBehavior(j),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 28,
                          child: Text(
                            s.jailNote(j),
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
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                GeneratorSectionTitle(s.tipsTitle),
                for (final tip in s.tips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '· ',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            tip,
                            style: TextStyle(
                              color: AppColors.textSecondary,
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
        ],
      ),
    );
  }
}
