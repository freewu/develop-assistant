import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../generator_common.dart';
import 'iptables_core.dart';
import 'iptables_lang.dart';
import 'iptables_simple.dart';
import 'iptables_strings.dart';

class IptablesPage extends StatefulWidget {
  const IptablesPage({super.key});

  @override
  State<IptablesPage> createState() => _IptablesPageState();
}

class _IptablesPageState extends State<IptablesPage> {
  int _tab = 0;
  final SimpleConfig _simple = SimpleConfig();
  RuleConfig _cfg = RuleConfig();
  final Map<String, TextEditingController> _simpleFields =
      <String, TextEditingController>{};
  final Map<String, TextEditingController> _genFields =
      <String, TextEditingController>{};
  final Map<String, TextEditingController> _argFields =
      <String, TextEditingController>{};
  final TextEditingController _parseCtrl = TextEditingController();
  ParseResult? _parsed;

  @override
  void dispose() {
    for (final c in <TextEditingController>[
      ..._simpleFields.values,
      ..._genFields.values,
      ..._argFields.values,
      _parseCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, String> _genValues() => <String, String>{
    'table': _cfg.table,
    'chain': _cfg.chain,
    'position': _cfg.position,
    'protocol': _cfg.protocol,
    'source': _cfg.source,
    'destination': _cfg.destination,
    'in-iface': _cfg.inIface,
    'out-iface': _cfg.outIface,
    'sport': _cfg.sport,
    'dport': _cfg.dport,
    'target': _cfg.target,
    'limit': _cfg.limit,
    'limit-burst': _cfg.limitBurst,
    'icmp-type': _cfg.icmpType,
    'comment': _cfg.comment,
    'extra': _cfg.extra,
  };

  void _syncGen() {
    for (final e in _genValues().entries) {
      final c = _genFields[e.key];
      if (c != null && c.text != e.value) c.text = e.value;
    }
    for (final key in targetArgOrder.values.expand((e) => e).toSet()) {
      final c = _argFields[key];
      final v = _cfg.args[key] ?? '';
      if (c != null && c.text != v) c.text = v;
    }
  }

  Widget _field(
    Map<String, TextEditingController> pool,
    String prefix,
    String key,
    String label,
    String Function() read,
    void Function(String) write, {
    String? hint,
    double width = 170,
  }) {
    final controller = pool.putIfAbsent(
      key,
      () => TextEditingController(text: read()),
    );
    return SizedBox(
      width: width,
      child: LabeledField(
        label: label,
        child: ToolField(
          fieldKey: Key('$prefix-$key'),
          controller: controller,
          hint: hint,
          onChanged: (v) => setState(() => write(v)),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      title,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _warningsCard(List<String> warnings) {
    final s = ips;
    if (warnings.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: ToolCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final code in warnings)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        s.warning(code),
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _errorsCard(List<String> errors) {
    final s = ips;
    if (errors.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: ToolCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final code in errors)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: ErrorLine(
                  key: Key('iptables-error-$code'),
                  message: s.error(code),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _codeBox(String title, List<String> lines, {String? copyKey}) {
    final text = lines.join('\n');
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  key: copyKey == null ? null : Key(copyKey),
                  onPressed: () =>
                      copyGeneratorText(context, text, copyKey ?? title),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(0, 24),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(ips.copy, style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
            SelectableText(
              text,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontFamily: 'monospace',
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabBar() {
    final s = ips;
    return ToolChoiceBar<int>(
      keyPrefix: 'iptables-tab',
      value: _tab,
      options: <(int, String)>[
        (0, s.tabSimple),
        (1, s.tabGenerate),
        (2, s.tabParse),
      ],
      onChanged: (v) => setState(() => _tab = v),
    );
  }

  Widget _simpleTab() {
    final s = ips;
    final c = _simple;
    final plan = buildSimplePlan(c);
    final sceneCode = switch (c.scene) {
      SimpleScene.open => 'open',
      SimpleScene.blockIp => 'blockIp',
      SimpleScene.blockNet => 'blockNet',
      SimpleScene.forward => 'forward',
    };
    final isOpen = c.scene == SimpleScene.open;
    final isForward = c.scene == SimpleScene.forward;
    final isBlockIp = c.scene == SimpleScene.blockIp;
    final isBlockNet = c.scene == SimpleScene.blockNet;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionTitle(s.scene),
              ToolChoiceBar<int>(
                keyPrefix: 'iptables-scene',
                value: c.scene.index,
                options: <(int, String)>[
                  (0, s.sceneOpen),
                  (1, s.sceneBlockIp),
                  (2, s.sceneBlockNet),
                  (3, s.sceneForward),
                ],
                onChanged: (v) =>
                    setState(() => c.scene = SimpleScene.values[v]),
              ),
              const SizedBox(height: 6),
              Text(
                s.sceneHint(sceneCode),
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  if (isOpen || isForward)
                    LabeledField(
                      label: s.protocol,
                      child: ToolChoiceBar<int>(
                        keyPrefix: 'iptables-simple-proto',
                        value: c.protocol == 'udp' ? 1 : 0,
                        options: const <(int, String)>[(0, 'tcp'), (1, 'udp')],
                        onChanged: (v) =>
                            setState(() => c.protocol = v == 1 ? 'udp' : 'tcp'),
                      ),
                    ),
                  if (isOpen || isForward)
                    _field(
                      _simpleFields,
                      'iptables',
                      'port',
                      isForward ? '${s.port} (${s.toPorts})' : s.port,
                      () => c.port,
                      (v) => c.port = v,
                      hint: '80',
                      width: 150,
                    ),
                  if (isForward)
                    _field(
                      _simpleFields,
                      'iptables',
                      'target-ip',
                      s.targetIp,
                      () => c.targetIp,
                      (v) => c.targetIp = v,
                      hint: '192.168.1.10',
                    ),
                  if (isForward)
                    _field(
                      _simpleFields,
                      'iptables',
                      'target-port',
                      s.targetPort,
                      () => c.targetPort,
                      (v) => c.targetPort = v,
                      hint: '8080',
                      width: 140,
                    ),
                  if (isForward)
                    _field(
                      _simpleFields,
                      'iptables',
                      'out-iface',
                      s.outIface,
                      () => c.outIface,
                      (v) => c.outIface = v,
                      hint: 'eth0',
                      width: 130,
                    ),
                  if (isBlockIp)
                    _field(
                      _simpleFields,
                      'iptables',
                      'source-ip',
                      s.sourceIp,
                      () => c.sourceIp,
                      (v) => c.sourceIp = v,
                      hint: '203.0.113.5',
                    ),
                  if (isBlockNet)
                    _field(
                      _simpleFields,
                      'iptables',
                      'source-net',
                      s.sourceNet,
                      () => c.sourceNet,
                      (v) => c.sourceNet = v,
                      hint: '203.0.113.0/24',
                      width: 210,
                    ),
                  _field(
                    _simpleFields,
                    'iptables',
                    'comment',
                    s.comment,
                    () => c.comment,
                    (v) => c.comment = v,
                    width: 200,
                  ),
                ],
              ),
            ],
          ),
        ),
        _errorsCard(plan.errors),
        if (plan.errors.isEmpty) ...[
          _warningsCard(plan.warnings),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: _sectionTitle(s.tabSimple)),
                    TextButton.icon(
                      key: const Key('iptables-simple-script-copy'),
                      onPressed: () => copyGeneratorText(
                        context,
                        buildSimpleScript(plan),
                        'iptables-simple-script',
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: Text(s.copyScript),
                    ),
                  ],
                ),
                _codeBox(
                  s.applyCommands,
                  plan.commands,
                  copyKey: 'iptables-simple-commands',
                ),
                _codeBox(s.extraCommands, plan.extra),
                _codeBox(s.restoreLines, plan.restore),
                _codeBox(s.viewCommands, plan.view),
                _codeBox(s.removeCommands, plan.remove),
                _codeBox(s.persistCommands, plan.persist),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _generateTab() {
    final s = ips;
    final c = _cfg;
    final plan = buildRulePlan(c);
    final argKeys = targetArgOrder[c.target.trim()] ?? const <String>[];
    final argLabels = <String, String>{
      'toDestination': s.toDestination,
      'toSource': s.toSource,
      'toPorts': s.toPorts,
      'logPrefix': s.logPrefix,
      'logLevel': s.logLevel,
      'rejectWith': s.rejectWith,
      'setMark': s.setMark,
    };
    const stateNames = <String>['NEW', 'ESTABLISHED', 'RELATED', 'INVALID'];

    Widget argField(String key) => _field(
      _argFields,
      'iptables-arg',
      key,
      argLabels[key] ?? key,
      () => c.args[key] ?? '',
      (v) => c.args[key] = v,
      width: 180,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionTitle(s.tabGenerate),
              LabeledField(
                label: s.operation,
                child: ToolChoiceBar<IpOp>(
                  keyPrefix: 'iptables-op',
                  value: c.op,
                  options: <(IpOp, String)>[
                    for (var i = 0; i < IpOp.values.length; i++)
                      (IpOp.values[i], s.opNames()[i]),
                  ],
                  onChanged: (v) => setState(() => c.op = v),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  _field(
                    _genFields,
                    'iptables',
                    'table',
                    s.table,
                    () => c.table,
                    (v) => c.table = v,
                    hint: 'filter',
                    width: 110,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'chain',
                    s.chain,
                    () => c.chain,
                    (v) => c.chain = v,
                    hint: 'INPUT',
                    width: 120,
                  ),
                  if (c.op == IpOp.insert || c.op == IpOp.delete)
                    _field(
                      _genFields,
                      'iptables',
                      'position',
                      s.position,
                      () => c.position,
                      (v) => c.position = v,
                      hint: '1',
                      width: 100,
                    ),
                  _field(
                    _genFields,
                    'iptables',
                    'protocol',
                    s.protocol,
                    () => c.protocol,
                    (v) => c.protocol = v,
                    hint: 'tcp',
                    width: 100,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'source',
                    s.sourceAddr,
                    () => c.source,
                    (v) => c.source = v,
                    hint: '0.0.0.0/0',
                    width: 160,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'destination',
                    s.destAddr,
                    () => c.destination,
                    (v) => c.destination = v,
                    hint: '0.0.0.0/0',
                    width: 160,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'in-iface',
                    s.inIface,
                    () => c.inIface,
                    (v) => c.inIface = v,
                    width: 110,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'out-iface',
                    s.outIface,
                    () => c.outIface,
                    (v) => c.outIface = v,
                    width: 110,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'sport',
                    s.sourcePort,
                    () => c.sport,
                    (v) => c.sport = v,
                    hint: '1024:65535',
                    width: 120,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'dport',
                    s.destPort,
                    () => c.dport,
                    (v) => c.dport = v,
                    hint: '80,443',
                    width: 120,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'target',
                    s.target,
                    () => c.target,
                    (v) => c.target = v,
                    hint: 'ACCEPT',
                    width: 130,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'limit',
                    s.limit,
                    () => c.limit,
                    (v) => c.limit = v,
                    hint: '10/min',
                    width: 110,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'limit-burst',
                    s.limitBurst,
                    () => c.limitBurst,
                    (v) => c.limitBurst = v,
                    width: 100,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'icmp-type',
                    s.icmpType,
                    () => c.icmpType,
                    (v) => c.icmpType = v,
                    hint: 'echo-request',
                    width: 130,
                  ),
                  _field(
                    _genFields,
                    'iptables',
                    'comment',
                    s.comment,
                    () => c.comment,
                    (v) => c.comment = v,
                    width: 190,
                  ),
                  for (final key in argKeys) argField(key),
                ],
              ),
              const SizedBox(height: 10),
              LabeledField(
                label: s.states,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final st in stateNames)
                      FilterChip(
                        key: Key('iptables-state-$st'),
                        label: Text(st),
                        selected: c.states.contains(st),
                        onSelected: (v) => setState(() {
                          if (v) {
                            if (!c.states.contains(st)) c.states.add(st);
                          } else {
                            c.states.remove(st);
                          }
                        }),
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        selectedColor: AppColors.primaryContainer,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color: c.states.contains(st)
                              ? AppColors.primary
                              : AppColors.outline,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              LabeledField(
                label: s.extraOptions,
                child: ToolField(
                  fieldKey: const Key('iptables-extra'),
                  controller: _genFields.putIfAbsent(
                    'extra',
                    () => TextEditingController(text: c.extra),
                  ),
                  hint: s.extraHint,
                  onChanged: (v) => setState(() => c.extra = v),
                ),
              ),
            ],
          ),
        ),
        _errorsCard(plan.errors),
        if (plan.errors.isEmpty) ...[
          _warningsCard(plan.warnings),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: _sectionTitle(s.generateCommand)),
                    TextButton.icon(
                      key: const Key('iptables-script-copy'),
                      onPressed: () => copyGeneratorText(
                        context,
                        buildIptablesScript(plan),
                        'iptables-script',
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: Text(s.copyScript),
                    ),
                  ],
                ),
                _codeBox(s.applyCommands, <String>[
                  plan.command,
                ], copyKey: 'iptables-command'),
                _codeBox(s.restoreLines, <String>[plan.restoreLine]),
                _codeBox(s.viewCommands, plan.view),
                _codeBox(s.removeCommands, plan.remove),
                _codeBox(s.persistCommands, plan.persist),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _runParse() {
    setState(() => _parsed = parseIptables(_parseCtrl.text));
  }

  String _tableText(List<IpRule> rules) {
    final s = ips;
    return <String>[
      <String>[
        '${s.index}\t${s.table}\t${s.chain}\t${s.operation}\t${s.matches}',
        s.target,
        s.rawRule,
      ].join('\t'),
      for (final r in rules)
        <String>[
          '${r.index}',
          r.table,
          r.chain.isEmpty ? '-' : r.chain,
          kIpOpCodes[r.op]!,
          _matchSummary(r),
          _targetSummary(r),
          r.raw,
        ].join('\t'),
    ].join('\n');
  }

  String _matchSummary(IpRule r) {
    final parts = <String>[];
    if (r.protocol.isNotEmpty) parts.add('-p ${r.protocol}');
    if (r.source.isNotEmpty) parts.add('-s ${r.source}');
    if (r.destination.isNotEmpty) parts.add('-d ${r.destination}');
    if (r.inIface.isNotEmpty) parts.add('-i ${r.inIface}');
    if (r.outIface.isNotEmpty) parts.add('-o ${r.outIface}');
    if (r.sport.isNotEmpty) parts.add('sport ${r.sport}');
    if (r.dport.isNotEmpty) parts.add('dport ${r.dport}');
    if (r.states.isNotEmpty) parts.add(r.states.join(','));
    return parts.join(' ');
  }

  String _targetSummary(IpRule r) {
    if (r.op == IpOp.policy) return r.policy;
    final parts = <String>[];
    if (r.target.isNotEmpty) parts.add(r.target);
    for (final e in r.args.entries) {
      parts.add('${targetArgFlags[e.key] ?? e.key} ${e.value}');
    }
    return parts.join(' ');
  }

  void _loadRule(IpRule r) {
    _cfg = ruleToConfig(r);
    if (_cfg.op == IpOp.flush ||
        _cfg.op == IpOp.newChain ||
        _cfg.op == IpOp.deleteChain ||
        _cfg.op == IpOp.zero) {
      _cfg.target = _cfg.op == IpOp.newChain ? '' : _cfg.target;
    }
    _syncGen();
    setState(() => _tab = 1);
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(ips.loaded)));
  }

  Widget _parseTab() {
    final s = ips;
    final parsed = _parsed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MonoField(
                fieldKey: const Key('iptables-parse-input'),
                label: s.ruleText,
                hint: s.ruleTextHint,
                controller: _parseCtrl,
                minLines: 5,
                maxLines: 10,
                onCopy: () => copyGeneratorText(
                  context,
                  _parseCtrl.text,
                  'iptables-parse-input',
                ),
                copyTooltip: s.copy,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    key: const Key('iptables-parse-run'),
                    onPressed: _runParse,
                    icon: const Icon(Icons.play_arrow_rounded, size: 16),
                    label: Text(s.parse),
                  ),
                  OutlinedButton(
                    key: const Key('iptables-parse-sample'),
                    onPressed: () {
                      _parseCtrl.text = 'iptables -t nat -A PREROUTING -p tcp --dport 8080 -j REDIRECT --to-ports 80\n:INPUT DROP [0:0]';
                      _runParse();
                    },
                    child: Text(s.sample),
                  ),
                  OutlinedButton(
                    key: const Key('iptables-parse-clear'),
                    onPressed: () {
                      _parseCtrl.clear();
                      setState(() => _parsed = null);
                    },
                    child: Text(s.clear),
                  ),
                  if (parsed != null && parsed.rules.isNotEmpty)
                    OutlinedButton.icon(
                      key: const Key('iptables-parse-copy'),
                      onPressed: () => copyGeneratorText(
                        context,
                        _tableText(parsed.rules),
                        'iptables-parse-table',
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: Text(s.copyTable),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (parsed != null) ...[
          if (parsed.rules.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ToolCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.ruleCount(parsed.rules.length),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final r in parsed.rules)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceHigh,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '#${r.index} ${r.table} / ${r.chain.isEmpty ? '-' : r.chain}',
                                  style: TextStyle(
                                    color: AppColors.secondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (r.unknown.isNotEmpty)
                                  Tooltip(
                                    message: s.unknownOptions(r.unknown.length),
                                    child: Text(
                                      '${r.unknown.length}!',
                                      style: TextStyle(
                                        color: AppColors.warning,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                TextButton(
                                  key: Key('iptables-load-${r.index}'),
                                  onPressed: () => _loadRule(r),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    minimumSize: const Size(0, 24),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    s.loadToGenerate,
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                ),
                              ],
                            ),
                            if (_matchSummary(r).isNotEmpty)
                              Text(
                                '${s.matches}: ${_matchSummary(r)}',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            if (_targetSummary(r).isNotEmpty)
                              Text(
                                '${s.target}: ${_targetSummary(r)}',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            if (r.comment.isNotEmpty)
                              Text(
                                '${s.comment}: ${r.comment}',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            const SizedBox(height: 3),
                            SelectableText(
                              r.raw,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 11.5,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (parsed.errors.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ToolCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.unrecognized(parsed.errors.length),
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      parsed.errors.join('\n'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (parsed.rules.isEmpty && parsed.errors.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ToolCard(
                child: Text(
                  s.parsedEmpty,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ips;
    final text = toolText(kIptablesLang);
    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GeneratorBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(child: _tabBar()),
          const SizedBox(height: 12),
          if (_tab == 0) _simpleTab(),
          if (_tab == 1) _generateTab(),
          if (_tab == 2) _parseTab(),
        ],
      ),
    );
  }
}
