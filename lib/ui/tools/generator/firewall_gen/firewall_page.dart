import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../other/ops_widgets.dart';
import '../generator_common.dart';
import 'firewall_core.dart';
import 'firewall_lang.dart';
import 'firewall_strings.dart';

class FirewallPage extends StatefulWidget {
  const FirewallPage({super.key});

  @override
  State<FirewallPage> createState() => _FirewallPageState();
}

class _FirewallPageState extends State<FirewallPage> {
  FirewallConfig _cfg = kDefaultFwConfig;
  late final TextEditingController _sshPort;
  late final TextEditingController _sshRate;
  final Map<String, TextEditingController> _ports = <String, TextEditingController>{};
  final Map<String, TextEditingController> _sources = <String, TextEditingController>{};
  final Map<String, TextEditingController> _notes = <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    _sshPort = TextEditingController(text: _cfg.sshPort);
    _sshRate = TextEditingController(text: opsFmtNum(_cfg.sshRatePerMinute));
    _syncRuleControllers();
  }

  @override
  void dispose() {
    _sshPort.dispose();
    _sshRate.dispose();
    _disposeRuleControllers();
    super.dispose();
  }

  void _disposeRuleControllers() {
    for (final c in <TextEditingController>[
      ..._ports.values,
      ..._sources.values,
      ..._notes.values,
    ]) {
      c.dispose();
    }
    _ports.clear();
    _sources.clear();
    _notes.clear();
  }

  void _syncRuleControllers() {
    _disposeRuleControllers();
    for (final r in _cfg.rules) {
      _ports[r.id] = TextEditingController(text: r.port);
      _sources[r.id] = TextEditingController(text: r.source);
      _notes[r.id] = TextEditingController(text: r.note);
    }
  }

  void _patch(FirewallConfig next) {
    setState(() {
      _cfg = next;
    });
  }

  void _updateRule(String id, AllowRule Function(AllowRule) fn) {
    setState(() {
      _cfg = _cfg.copyWith(
        rules: <AllowRule>[
          for (final r in _cfg.rules) r.id == id ? fn(r) : r,
        ],
      );
    });
  }

  void _applyPreset(FirewallPreset p) {
    final next = applyFirewallPreset(p, _cfg.backend);
    setState(() {
      _cfg = next;
      _sshPort.text = next.sshPort;
      _sshRate.text = opsFmtNum(next.sshRatePerMinute);
      _syncRuleControllers();
    });
  }

  void _addRule() {
    final rule = AllowRule(
      id: nextRuleId(),
      port: '',
      protocol: RuleProtocol.tcp,
      source: '',
      note: '',
    );
    setState(() {
      _cfg = _cfg.copyWith(rules: <AllowRule>[..._cfg.rules, rule]);
      _ports[rule.id] = TextEditingController(text: rule.port);
      _sources[rule.id] = TextEditingController(text: rule.source);
      _notes[rule.id] = TextEditingController(text: rule.note);
    });
  }

  void _removeRule(String id) {
    setState(() {
      _cfg = _cfg.copyWith(
        rules: _cfg.rules.where((r) => r.id != id).toList(),
      );
      _ports.remove(id)?.dispose();
      _sources.remove(id)?.dispose();
      _notes.remove(id)?.dispose();
    });
  }

  Widget _riskTag(String label, FirewallRiskLevel level, {Key? textKey}) {
    final color = switch (level) {
      FirewallRiskLevel.high => AppColors.error,
      FirewallRiskLevel.medium => AppColors.warning,
      FirewallRiskLevel.low => AppColors.primary,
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
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = firewallS;
    final info = toolText(kFirewallLang);
    final errors = validateFirewall(_cfg);
    final script = buildFirewallScript(_cfg);
    final persist = buildPersistenceCommands(_cfg.backend);
    final risks = checkFirewallRisks(_cfg);
    final level = overallFirewallRisk(risks);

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
                    for (final p in kFirewallPresets)
                      Tooltip(
                        message: s.presetDesc(p),
                        child: OpsSmallButton(
                          key: Key('firewall-preset-${p.key}'),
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
                GeneratorSectionTitle(s.backendTitle),
                LabeledField(
                  label: s.backendLabel,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: opsChoiceBar<FirewallBackend>(
                      value: _cfg.backend,
                      keyPrefix: 'firewall-backend',
                      options: <(FirewallBackend, String)>[
                        (FirewallBackend.iptables, 'iptables'),
                        (FirewallBackend.nftables, 'nftables'),
                      ],
                      onChanged: (v) => _patch(_cfg.copyWith(backend: v)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: s.defaultPolicy,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: opsChoiceBar<DefaultPolicy>(
                      value: _cfg.defaultPolicy,
                      keyPrefix: 'firewall-policy',
                      options: <(DefaultPolicy, String)>[
                        (DefaultPolicy.drop, s.policyLabel(DefaultPolicy.drop)),
                        (DefaultPolicy.accept, s.policyLabel(DefaultPolicy.accept)),
                      ],
                      onChanged: (v) => _patch(_cfg.copyWith(defaultPolicy: v)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: <Widget>[
                    SizedBox(
                      width: 140,
                      child: LabeledField(
                        label: s.sshPort,
                        child: ToolField(
                          fieldKey: const Key('firewall-ssh-port'),
                          controller: _sshPort,
                          onChanged: (v) => _patch(_cfg.copyWith(sshPort: v)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: LabeledField(
                        label: s.sshRate,
                        child: ToolField(
                          fieldKey: const Key('firewall-rate'),
                          controller: _sshRate,
                          onChanged: (v) => _patch(
                            _cfg.copyWith(
                              sshRatePerMinute: double.tryParse(v.trim()) ?? 0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    KeyedSubtree(
                      key: const Key('firewall-ratelimit'),
                      child: OpsCheckTile(
                        label: s.sshRate,
                        checked: _cfg.sshRateLimit,
                        onChanged: (v) => _patch(_cfg.copyWith(sshRateLimit: v)),
                      ),
                    ),
                    KeyedSubtree(
                      key: const Key('firewall-icmp'),
                      child: OpsCheckTile(
                        label: s.allowIcmp,
                        checked: _cfg.allowIcmp,
                        onChanged: (v) => _patch(_cfg.copyWith(allowIcmp: v)),
                      ),
                    ),
                    KeyedSubtree(
                      key: const Key('firewall-log'),
                      child: OpsCheckTile(
                        label: s.logDropped,
                        checked: _cfg.logDropped,
                        onChanged: (v) => _patch(_cfg.copyWith(logDropped: v)),
                      ),
                    ),
                    KeyedSubtree(
                      key: const Key('firewall-loopback'),
                      child: OpsCheckTile(
                        label: s.loopback,
                        checked: _cfg.loopback,
                        onChanged: (v) => _patch(_cfg.copyWith(loopback: v)),
                      ),
                    ),
                    KeyedSubtree(
                      key: const Key('firewall-established'),
                      child: OpsCheckTile(
                        label: s.established,
                        checked: _cfg.established,
                        onChanged: (v) => _patch(_cfg.copyWith(established: v)),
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
                GeneratorSectionTitle(
                  s.rulesTitle,
                  trailing: OpsSmallButton(
                    key: const Key('firewall-add-rule'),
                    label: s.addRule,
                    icon: Icons.add_rounded,
                    onTap: _addRule,
                  ),
                ),
                if (_cfg.rules.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      s.noRules,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  )
                else ...<Widget>[
                  opsTableHeader(<(String, int)>[
                    (s.colPort, 23),
                    (s.colProtocol, 20),
                    (s.colSource, 24),
                    (s.colNote, 25),
                    (s.colAction, 8),
                  ]),
                  const SizedBox(height: 6),
                  for (final r in _cfg.rules) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            flex: 23,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ToolField(
                                fieldKey: Key('firewall-rule-${r.id}-port'),
                                controller: _ports[r.id]!,
                                hint: s.portHint,
                                onChanged: (v) => _updateRule(
                                  r.id,
                                  (x) => x.copyWith(port: v),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 20,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ToolDropdown<RuleProtocol>(
                                value: r.protocol,
                                width: double.infinity,
                                options: <(String, RuleProtocol)>[
                                  for (final p in RuleProtocol.values)
                                    (s.protocolLabel(p), p),
                                ],
                                onChanged: (v) => _updateRule(
                                  r.id,
                                  (x) => x.copyWith(protocol: v),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 24,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ToolField(
                                fieldKey: Key('firewall-rule-${r.id}-source'),
                                controller: _sources[r.id]!,
                                hint: s.colSource,
                                onChanged: (v) => _updateRule(
                                  r.id,
                                  (x) => x.copyWith(source: v),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 25,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ToolField(
                                fieldKey: Key('firewall-rule-${r.id}-note'),
                                controller: _notes[r.id]!,
                                hint: s.noteHint,
                                onChanged: (v) => _updateRule(
                                  r.id,
                                  (x) => x.copyWith(note: v),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 32,
                            child: IconButton(
                              key: Key('firewall-rule-${r.id}-delete'),
                              tooltip: s.delete,
                              onPressed: () => _removeRule(r.id),
                              icon: const Icon(Icons.delete_outline_rounded, size: 18),
                              color: AppColors.textSecondary,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (errors.isNotEmpty)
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
                        lineKey: Key('firewall-error-$i'),
                      ),
                    ),
                ],
              ),
            )
          else ...<Widget>[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  GeneratorSectionTitle(s.resultTitle(_cfg.backend.label)),
                  OpsCodeBlock(
                    text: script,
                    copyLabel: s.copyScript,
                    copiedLabel: s.copied,
                    textKey: const Key('firewall-script'),
                  ),
                  const SizedBox(height: 8),
                  OpsValueRow(
                    label: s.summaryDefaultPolicy,
                    value: _cfg.defaultPolicy.value,
                    valueKey: const Key('firewall-summary-policy'),
                  ),
                  OpsValueRow(
                    label: s.rulesTitle,
                    value: s.summaryRules(
                      _cfg.rules.length,
                      _cfg.sshPort.trim().isEmpty ? '22' : _cfg.sshPort.trim(),
                    ),
                    valueKey: const Key('firewall-summary-rules'),
                  ),
                  OpsValueRow(
                    label: s.sshRate,
                    value: _cfg.sshRateLimit
                        ? s.summaryRate(_cfg.sshRatePerMinute)
                        : s.summaryNoRate,
                    valueKey: const Key('firewall-summary-rate'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  GeneratorSectionTitle(s.persistTitle),
                  OpsCodeBlock(
                    text: persist,
                    copyLabel: s.copyCommands,
                    copiedLabel: s.copied,
                    textKey: const Key('firewall-persist'),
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
                        '${s.riskLevel}: ',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      _riskTag(
                        s.riskLabel(level),
                        level,
                        textKey: const Key('firewall-risk-level'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (risks.isEmpty)
                    Text(
                      s.noRisk,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    )
                  else
                    for (var i = 0; i < risks.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          key: Key('firewall-risk-$i'),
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
        ],
      ),
    );
  }
}
