import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../ops_widgets.dart';
import '../other_common.dart';
import 'k8s_resource_core.dart';
import 'k8s_resource_lang.dart';
import 'k8s_resource_strings.dart';

class K8sResourcePage extends StatefulWidget {
  const K8sResourcePage({super.key});

  @override
  State<K8sResourcePage> createState() => _K8sResourcePageState();
}

class _K8sResourcePageState extends State<K8sResourcePage> {
  final Map<String, TextEditingController> _ctrls = <String, TextEditingController>{
    for (final e in _defaults.entries)
      e.key: TextEditingController(text: opsFmtNum(e.value)),
  };

  static const Map<String, double> _defaults = <String, double>{
    'nodes': 3,
    'nodeCpu': 16,
    'nodeMem': 64,
    'maxPods': 110,
    'cpuReservePct': 10,
    'memReservePct': 20,
    'dsCpu': 0.5,
    'dsMem': 1,
    'reqCpu': 0.5,
    'reqMem': 1,
    'limCpu': 1,
    'limMem': 2,
    'targetPods': 30,
    'redundancy': 1,
  };

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(String key) =>
      double.tryParse(_ctrls[key]!.text.trim().replaceAll(',', '')) ?? 0;

  K8sInput get _input => K8sInput(
    nodes: _num('nodes'),
    nodeCpu: _num('nodeCpu'),
    nodeMem: _num('nodeMem'),
    maxPods: _num('maxPods'),
    cpuReservePct: _num('cpuReservePct'),
    memReservePct: _num('memReservePct'),
    dsCpu: _num('dsCpu'),
    dsMem: _num('dsMem'),
    reqCpu: _num('reqCpu'),
    reqMem: _num('reqMem'),
    limCpu: _num('limCpu'),
    limMem: _num('limMem'),
    targetPods: _num('targetPods'),
    redundancy: _num('redundancy'),
  );

  void _applyPreset(K8sPreset preset) {
    final inp = applyK8sPreset(preset);
    setState(() {
      _ctrls['nodes']!.text = opsFmtNum(inp.nodes);
      _ctrls['nodeCpu']!.text = opsFmtNum(inp.nodeCpu);
      _ctrls['nodeMem']!.text = opsFmtNum(inp.nodeMem);
      _ctrls['maxPods']!.text = opsFmtNum(inp.maxPods);
      _ctrls['cpuReservePct']!.text = opsFmtNum(inp.cpuReservePct);
      _ctrls['memReservePct']!.text = opsFmtNum(inp.memReservePct);
      _ctrls['dsCpu']!.text = opsFmtNum(inp.dsCpu);
      _ctrls['dsMem']!.text = opsFmtNum(inp.dsMem);
      _ctrls['reqCpu']!.text = opsFmtNum(inp.reqCpu);
      _ctrls['reqMem']!.text = opsFmtNum(inp.reqMem);
      _ctrls['limCpu']!.text = opsFmtNum(inp.limCpu);
      _ctrls['limMem']!.text = opsFmtNum(inp.limMem);
      _ctrls['targetPods']!.text = opsFmtNum(inp.targetPods);
      _ctrls['redundancy']!.text = opsFmtNum(inp.redundancy);
    });
  }

  String _trim(double n, [int digits = 2]) {
    if (!n.isFinite) return '—';
    final s = n.toStringAsFixed(digits);
    if (!s.contains('.')) return s;
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final s = k8sS;
    final t = toolText(kK8sResourceLang);
    final inp = _input;
    final errors = validateK8s(inp);
    final r = calcK8s(inp);
    final risks = checkK8sRisks(inp, r);
    final level = overallK8sRisk(risks);
    final yaml = buildDeploymentYaml(inp, r.qos);
    final bName = s.bottleneckName(r.bottleneck);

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
                OtherSectionTitle(s.presetsTitle),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (var i = 0; i < kK8sPresets.length; i++)
                      OpsSmallButton(
                        key: Key('k8s-preset-$i'),
                        label: switch (kK8sPresets[i].key) {
                          'general' => s.presetGeneral,
                          'prod' => s.presetProd,
                          'compute' => s.presetCompute,
                          _ => s.presetMicro,
                        },
                        onTap: () => _applyPreset(kK8sPresets[i]),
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
                OtherSectionTitle(s.nodeTitle),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _field('k8s-nodes', s.nodes, 'nodes'),
                    _field('k8s-node-cpu', s.nodeCpu, 'nodeCpu'),
                    _field('k8s-node-mem', s.nodeMem, 'nodeMem'),
                    _field('k8s-max-pods', s.maxPods, 'maxPods'),
                    _field('k8s-cpu-reserve', s.cpuReserve, 'cpuReservePct'),
                    _field('k8s-mem-reserve', s.memReserve, 'memReservePct'),
                    _field('k8s-ds-cpu', s.dsCpu, 'dsCpu'),
                    _field('k8s-ds-mem', s.dsMem, 'dsMem'),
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
                OtherSectionTitle(s.podTitle),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _field('k8s-req-cpu', s.reqCpu, 'reqCpu'),
                    _field('k8s-req-mem', s.reqMem, 'reqMem'),
                    _field('k8s-lim-cpu', s.limCpu, 'limCpu'),
                    _field('k8s-lim-mem', s.limMem, 'limMem'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  s.oversellHint(
                    r.cpuOversell > 0 ? _trim(r.cpuOversell) : '—',
                    r.memOversell > 0 ? _trim(r.memOversell) : '—',
                  ),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(s.workloadTitle),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _field('k8s-target-pods', s.targetPods, 'targetPods'),
                    _field('k8s-redundancy', s.redundancy, 'redundancy'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (errors.isNotEmpty)
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(s.errorsTitle),
                  for (final e in errors)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: OpsNotice(
                        message: s.errorText(e),
                        isError: true,
                        lineKey: Key('k8s-error-$e'),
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
                  OtherSectionTitle(s.podsTitle),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        '${r.podsPerNode}',
                        key: const Key('k8s-pods-per-node'),
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          s.podUnit,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            s.bottleneck(bName),
                            key: const Key('k8s-bottleneck'),
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.capacityHint(inp.nodes.round(), r.capacity, inp.targetPods.round()),
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(s.resultTitle),
                  OpsValueRow(
                    label: s.usableCpu,
                    value: s.cores(_trim(r.usableCpuPerNode, 1)),
                    valueKey: const Key('k8s-usable-cpu'),
                  ),
                  OpsValueRow(
                    label: s.usableMem,
                    value: s.gib(_trim(r.usableMemPerNode, 1)),
                    valueKey: const Key('k8s-usable-mem'),
                  ),
                  OpsValueRow(
                    label: s.minNodesLabel,
                    value: s.countUnit('${r.minNodes}'),
                    valueKey: const Key('k8s-min-nodes'),
                  ),
                  OpsValueRow(
                    label: s.recNodes(inp.redundancy.round()),
                    value: s.countUnit('${r.recommendedNodes}'),
                    valueKey: const Key('k8s-rec-nodes'),
                  ),
                  OpsValueRow(
                    label: s.totalReq,
                    value: s.coreMemPair(
                      _trim(r.totalReqCpu),
                      _trim(r.totalReqMem),
                    ),
                    valueKey: const Key('k8s-total-req'),
                  ),
                  OpsValueRow(
                    label: s.totalLim,
                    value: s.coreMemPair(
                      _trim(r.totalLimCpu),
                      _trim(r.totalLimMem),
                    ),
                    valueKey: const Key('k8s-total-lim'),
                  ),
                  OpsValueRow(
                    label: s.oversellRatio,
                    value:
                        '${r.cpuOversell > 0 ? _trim(r.cpuOversell) : '—'}× / ${r.memOversell > 0 ? _trim(r.memOversell) : '—'}×',
                    valueKey: const Key('k8s-oversell'),
                  ),
                  OpsValueRow(
                    label: s.qosClass,
                    value: k8sQosLabel(r.qos),
                    valueKey: const Key('k8s-qos'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(s.breakdownTitle),
                  Text(
                    s.breakdownText(
                      cpu: _trim(inp.nodeCpu),
                      cp: _trim(inp.cpuReservePct),
                      dsc: _trim(inp.dsCpu),
                      uc: _trim(r.usableCpuPerNode, 1),
                      pc: r.podsByCpu,
                      mem: _trim(inp.nodeMem),
                      mp: _trim(inp.memReservePct),
                      dsm: _trim(inp.dsMem),
                      um: _trim(r.usableMemPerNode, 1),
                      pm: r.podsByMem,
                      mx: _trim(inp.maxPods),
                      finalPods: r.podsPerNode,
                      bottleneck: bName,
                    ),
                    key: const Key('k8s-breakdown'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      height: 1.55,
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
                  OtherSectionTitle(s.clusterTitle),
                  Text(
                    s.clusterText(
                      n: inp.nodes.round(),
                      c: _trim(r.clusterCpu, 1),
                      m: _trim(r.clusterMem, 1),
                      target: '${inp.targetPods.round()}',
                      rc: _trim(r.totalReqCpu),
                      cp: _trim(k8sRound(r.cpuUtilPct, 1), 1),
                      rm: _trim(r.totalReqMem),
                      mp: _trim(k8sRound(r.memUtilPct, 1), 1),
                      sp: _trim(k8sRound(r.slotUtilPct, 1), 1),
                      min: r.minNodes,
                      red: inp.redundancy.round(),
                      rec: r.recommendedNodes,
                    ),
                    key: const Key('k8s-cluster'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _riskCard(s, level, risks),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(s.yamlTitle),
                  Text(
                    s.yamlHint,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  OpsCodeBlock(
                    text: yaml,
                    copyLabel: s.copyYaml,
                    copiedLabel: s.copied,
                    textKey: const Key('k8s-yaml'),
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
                OtherSectionTitle(s.referenceTitle),
                opsTableHeader(<(String, int)>[
                  (s.refItem, 3),
                  (s.refAdvice, 3),
                  (s.refNote, 5),
                ]),
                Divider(height: 12, color: AppColors.outline),
                for (final (item, advice, note) in s.referenceRows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 3,
                          child: Text(
                            item,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            advice,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 5,
                          child: Text(
                            note,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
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
                OtherSectionTitle(s.notesTitle),
                for (final line in s.calculationNotes)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '• ',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            line,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              height: 1.5,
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

  Widget _riskCard(
    K8sResourceStrings s,
    RiskLevel level,
    List<K8sRisk> risks,
  ) {
    final color = switch (level) {
      RiskLevel.high => AppColors.error,
      RiskLevel.medium => AppColors.warning,
      RiskLevel.low => AppColors.primary,
    };
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherSectionTitle(s.riskTitle),
          Row(
            children: <Widget>[
              Text(
                '${s.riskLevel}：',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  s.riskLabel(level),
                  key: const Key('k8s-risk-level'),
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (risks.isEmpty) ...<Widget>[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.noRisks,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
          for (final x in risks)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    margin: const EdgeInsets.only(top: 1),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _riskColor(x.level).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      s.riskLabel(x.level),
                      style: TextStyle(
                        color: _riskColor(x.level),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.riskText(x.text),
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
    );
  }

  Color _riskColor(RiskLevel l) => switch (l) {
    RiskLevel.high => AppColors.error,
    RiskLevel.medium => AppColors.warning,
    RiskLevel.low => AppColors.primary,
  };

  Widget _field(String key, String label, String field) => SizedBox(
    width: 168,
    child: LabeledField(
      label: label,
      child: opsNumberField(
        key: Key(key),
        controller: _ctrls[field]!,
        onChanged: (_) => setState(() {}),
      ),
    ),
  );
}
