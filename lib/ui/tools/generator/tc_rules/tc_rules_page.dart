import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../generator_common.dart';
import 'tc_rules.dart';
import 'tc_rules_lang.dart';
import 'tc_rules_strings.dart';

class TcRulesPage extends StatefulWidget {
  const TcRulesPage({super.key});

  @override
  State<TcRulesPage> createState() => _TcRulesPageState();
}

class _TcRulesPageState extends State<TcRulesPage> {
  final TcConfig _config = TcConfig();
  final Map<String, TextEditingController> _fields =
      <String, TextEditingController>{};
  final TextEditingController _addCtrl = TextEditingController();
  final TextEditingController _viewCtrl = TextEditingController();
  final TextEditingController _clearCtrl = TextEditingController();
  final TextEditingController _scriptCtrl = TextEditingController();

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    _addCtrl.dispose();
    _viewCtrl.dispose();
    _clearCtrl.dispose();
    _scriptCtrl.dispose();
    super.dispose();
  }

  Map<String, String> _allValues() => <String, String>{
    'dev': _config.dev,
    'ifb': _config.ifbDev,
    'total': _config.total,
    'rate': _config.rate,
    'ceil': _config.ceil,
    'burst': _config.burstKb,
    'latency': _config.latencyMs,
    'classId': _config.classId,
    'defaultClass': _config.defaultClass,
    'prio': _config.prio,
    'handle': _config.handle,
    'filterPort': _config.filterPort,
    'filterIp': _config.filterIp,
    'delay': _config.delayMs,
    'jitter': _config.jitterMs,
    'loss': _config.lossPct,
    'duplicate': _config.duplicate,
    'corrupt': _config.corrupt,
    'reorder': _config.reorder,
    'gap': _config.gap,
    'netemLimit': _config.netemLimit,
  };

  void _syncControllers() {
    final values = _allValues();
    for (final entry in values.entries) {
      final c = _fields[entry.key];
      if (c != null && c.text != entry.value) {
        c.text = entry.value;
      }
    }
  }

  void _applyPreset(TcPresetId id) {
    applyTcPreset(_config, id);
    _syncControllers();
    setState(() {});
  }

  Widget _field(
    String key,
    String label,
    String Function() read,
    void Function(String) write, {
    String? hint,
    double width = 200,
  }) {
    final controller = _fields.putIfAbsent(
      key,
      () => TextEditingController(text: read()),
    );
    return SizedBox(
      width: width,
      child: LabeledField(
        label: label,
        child: ToolField(
          fieldKey: Key('tc-$key'),
          controller: controller,
          hint: hint,
          onChanged: (value) => setState(() => write(value)),
        ),
      ),
    );
  }

  Widget _rateControl(
    String key,
    String label,
    String Function() read,
    void Function(String) write,
    TcRateUnit unit,
    void Function(TcRateUnit) writeUnit,
  ) {
    final controller = _fields.putIfAbsent(
      key,
      () => TextEditingController(text: read()),
    );
    return SizedBox(
      width: 220,
      child: LabeledField(
        label: label,
        child: Row(
          children: [
            Expanded(
              child: ToolField(
                fieldKey: Key('tc-$key'),
                controller: controller,
                onChanged: (value) => setState(() => write(value)),
              ),
            ),
            const SizedBox(width: 6),
            ToolDropdown<TcRateUnit>(
              key: Key('tc-$key-unit'),
              value: unit,
              width: 82,
              options: [for (final u in TcRateUnit.values) (u.name, u)],
              onChanged: (value) => setState(() => writeUnit(value)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copy(String text) async {
    if (text.isEmpty) return;
    await copyGeneratorText(context, text, 'tc-script');
  }

  void _setOutput(TextEditingController ctrl, String text) {
    if (ctrl.text != text) ctrl.value = TextEditingValue(text: text);
  }

  Widget _outputCard(String title, TextEditingController ctrl, Key key) {
    final s = tcs;
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: ctrl.text.isEmpty ? null : () => _copy(ctrl.text),
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: Text(s.copy),
              ),
            ],
          ),
          const SizedBox(height: 4),
          MonoField(
            fieldKey: key,
            label: title,
            hint: s.optional,
            controller: ctrl,
            onCopy: () => _copy(ctrl.text),
            copyTooltip: s.copy,
            minLines: 3,
            maxLines: 8,
            readOnly: true,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = tcs;
    final text = toolText(kTcRulesLang);
    final c = _config;
    final plan = buildTcPlan(c);
    _setOutput(_addCtrl, plan.add.join('\n'));
    _setOutput(_viewCtrl, plan.view.join('\n'));
    _setOutput(_clearCtrl, plan.clear.join('\n'));
    _setOutput(_scriptCtrl, plan.script);

    final ingress = c.direction == TcDirection.ingress;
    final htb = c.mode == TcMode.htb;
    final netem = c.mode == TcMode.netem;

    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GeneratorBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    _field(
                      'dev',
                      s.dev,
                      () => c.dev,
                      (v) => c.dev = v,
                      hint: s.devHint,
                      width: 180,
                    ),
                    LabeledField(
                      label: s.mode,
                      child: ToolChoiceBar<TcMode>(
                        keyPrefix: 'tc-mode',
                        value: c.mode,
                        options: [
                          for (final m in TcMode.values) (m, s.modeName(m)),
                        ],
                        onChanged: (value) => setState(() => c.mode = value),
                      ),
                    ),
                    LabeledField(
                      label: s.direction,
                      child: ToolChoiceBar<TcDirection>(
                        keyPrefix: 'tc-direction',
                        value: c.direction,
                        options: [
                          for (final d in TcDirection.values)
                            (d, s.directionName(d)),
                        ],
                        onChanged: (value) =>
                            setState(() => c.direction = value),
                      ),
                    ),
                    if (ingress)
                      _field(
                        'ifb',
                        s.ifbDev,
                        () => c.ifbDev,
                        (v) => c.ifbDev = v,
                        width: 140,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  s.presets,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < kTcPresetIds.length; i++)
                      OutlinedButton(
                        key: Key('tc-preset-$i'),
                        onPressed: () => _applyPreset(kTcPresetIds[i]),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: BorderSide(color: AppColors.outline),
                          textStyle: TextStyle(fontSize: 12, fontFamily: appTextFontFamily(context)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        child: Text(s.presetName(kTcPresetIds[i])),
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
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    if (netem) ...[
                      _field(
                        'delay',
                        s.delay,
                        () => c.delayMs,
                        (v) => c.delayMs = v,
                      ),
                      _field(
                        'jitter',
                        s.jitter,
                        () => c.jitterMs,
                        (v) => c.jitterMs = v,
                      ),
                      _field(
                        'loss',
                        s.loss,
                        () => c.lossPct,
                        (v) => c.lossPct = v,
                      ),
                      _field(
                        'duplicate',
                        s.duplicate,
                        () => c.duplicate,
                        (v) => c.duplicate = v,
                      ),
                      _field(
                        'corrupt',
                        s.corrupt,
                        () => c.corrupt,
                        (v) => c.corrupt = v,
                      ),
                      _field(
                        'reorder',
                        s.reorder,
                        () => c.reorder,
                        (v) => c.reorder = v,
                      ),
                      _field(
                        'gap',
                        s.gap,
                        () => c.gap,
                        (v) => c.gap = v,
                        hint: s.optional,
                      ),
                      _field(
                        'netemLimit',
                        s.netemLimit,
                        () => c.netemLimit,
                        (v) => c.netemLimit = v,
                        hint: s.optional,
                      ),
                    ] else ...[
                      _rateControl(
                        'rate',
                        s.rate,
                        () => c.rate,
                        (v) => c.rate = v,
                        c.rateUnit,
                        (u) => c.rateUnit = u,
                      ),
                      if (htb) ...[
                        _rateControl(
                          'total',
                          s.total,
                          () => c.total,
                          (v) => c.total = v,
                          c.totalUnit,
                          (u) => c.totalUnit = u,
                        ),
                        _rateControl(
                          'ceil',
                          s.ceil,
                          () => c.ceil,
                          (v) => c.ceil = v,
                          c.ceilUnit,
                          (u) => c.ceilUnit = u,
                        ),
                      ] else ...[
                        _field(
                          'burst',
                          s.burst,
                          () => c.burstKb,
                          (v) => c.burstKb = v,
                          hint: s.optional,
                        ),
                        _field(
                          'latency',
                          s.latency,
                          () => c.latencyMs,
                          (v) => c.latencyMs = v,
                          hint: s.optional,
                        ),
                      ],
                    ],
                  ],
                ),
                if (htb) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      _field(
                        'classId',
                        s.classId,
                        () => c.classId,
                        (v) => c.classId = v,
                        width: 150,
                      ),
                      _field(
                        'defaultClass',
                        s.defaultClass,
                        () => c.defaultClass,
                        (v) => c.defaultClass = v,
                        width: 150,
                      ),
                      _field(
                        'prio',
                        s.prio,
                        () => c.prio,
                        (v) => c.prio = v,
                        width: 130,
                      ),
                      _field(
                        'handle',
                        s.handle,
                        () => c.handle,
                        (v) => c.handle = v,
                        width: 130,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            key: const Key('tc-sfq'),
                            value: c.sfq,
                            onChanged: (value) =>
                                setState(() => c.sfq = value ?? false),
                          ),
                          Text(
                            s.sfq,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LabeledField(
                    label: s.filterKind,
                    child: ToolChoiceBar<TcFilterKind>(
                      keyPrefix: 'tc-filter-kind',
                      value: c.filterKind,
                      options: [
                        for (final k in TcFilterKind.values)
                          (k, s.filterName(k)),
                      ],
                      onChanged: (value) =>
                          setState(() => c.filterKind = value),
                    ),
                  ),
                  if (c.filterKind != TcFilterKind.none) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      children: [
                        if (c.filterKind == TcFilterKind.port)
                          _field(
                            'filterPort',
                            s.filterPort,
                            () => c.filterPort,
                            (v) => c.filterPort = v,
                            width: 130,
                          ),
                        if (c.filterKind == TcFilterKind.ip)
                          _field(
                            'filterIp',
                            s.filterIp,
                            () => c.filterIp,
                            (v) => c.filterIp = v,
                            hint: '192.168.1.10',
                            width: 240,
                          ),
                        LabeledField(
                          label: s.filterProto,
                          child: ToolChoiceBar<String>(
                            keyPrefix: 'tc-filter-proto',
                            value: c.filterProto,
                            options: [
                              for (final p
                                  in c.filterKind == TcFilterKind.port
                                      ? const ['tcp', 'udp', 'ip']
                                      : const ['tcp', 'udp', 'icmp'])
                                (p, p),
                            ],
                            onChanged: (value) =>
                                setState(() => c.filterProto = value),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
                if (plan.errors.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final code in plan.errors)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: ErrorLine(
                        key: Key('tc-error-$code'),
                        message: s.error(code),
                      ),
                    ),
                ],
                if (plan.warnings.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final code in plan.warnings)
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
              ],
            ),
          ),
          if (plan.errors.isEmpty) ...[
            const SizedBox(height: 12),
            _outputCard(s.sectionAdd, _addCtrl, const Key('tc-add-output')),
            const SizedBox(height: 12),
            _outputCard(s.sectionView, _viewCtrl, const Key('tc-view-output')),
            const SizedBox(height: 12),
            _outputCard(
              s.sectionClear,
              _clearCtrl,
              const Key('tc-clear-output'),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.sectionScript,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        key: const Key('tc-copy-script'),
                        onPressed: () => _copy(plan.script),
                        icon: const Icon(Icons.copy_rounded, size: 15),
                        label: Text(s.copy),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  MonoField(
                    fieldKey: const Key('tc-script'),
                    label: 'tc.sh',
                    hint: s.sectionScript,
                    controller: _scriptCtrl,
                    onCopy: () => _copy(_scriptCtrl.text),
                    copyTooltip: s.copy,
                    minLines: 8,
                    maxLines: 16,
                    readOnly: true,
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
