import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../ops_widgets.dart';
import '../other_common.dart';
import 'log_capacity_core.dart';
import 'log_capacity_lang.dart';
import 'log_capacity_strings.dart';

class LogCapacityPage extends StatefulWidget {
  const LogCapacityPage({super.key});

  @override
  State<LogCapacityPage> createState() => _LogCapacityPageState();
}

class _LogCapacityPageState extends State<LogCapacityPage> {
  static const Map<String, double> _defaults = <String, double>{
    'singleHostDailyGb': 5,
    'hosts': 10,
    'compressionRatio': 4,
    'replicas': 2,
    'overheadPct': 10,
    'retentionDays': 30,
    'nodeDiskTb': 4,
    'nodeDiskCount': 1,
    'watermarkPct': 85,
    'shardTargetGb': 30,
    'localRetentionDays': 7,
    'rotateSizeMb': 1000,
  };

  final Map<String, TextEditingController> _ctrls =
      <String, TextEditingController>{
        for (final e in _defaults.entries)
          e.key: TextEditingController(text: opsFmtNum(e.value)),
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

  LogCapacityInput get _input => LogCapacityInput(
    singleHostDailyGb: _num('singleHostDailyGb'),
    hosts: _num('hosts'),
    compressionRatio: _num('compressionRatio'),
    replicas: _num('replicas'),
    overheadPct: _num('overheadPct'),
    retentionDays: _num('retentionDays'),
    nodeDiskTb: _num('nodeDiskTb'),
    nodeDiskCount: _num('nodeDiskCount'),
    watermarkPct: _num('watermarkPct'),
    shardTargetGb: _num('shardTargetGb'),
    localRetentionDays: _num('localRetentionDays'),
    rotateSizeMb: _num('rotateSizeMb'),
  );

  void _applyPreset(LogCapacityPreset preset) {
    final inp = applyLogCapacityPreset(preset);
    setState(() {
      _ctrls['hosts']!.text = opsFmtNum(inp.hosts);
      _ctrls['singleHostDailyGb']!.text = opsFmtNum(inp.singleHostDailyGb);
      _ctrls['retentionDays']!.text = opsFmtNum(inp.retentionDays);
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
    final s = logS;
    final t = toolText(kLogCapacityLang);
    final inp = _input;
    final errors = validateLogCapacity(inp);
    final r = calcLogCapacity(inp);
    final risks = checkLogRisks(inp, r);
    final level = overallLogRisk(risks);
    final ilm = buildEsIlm(inp);
    final logrotate = buildLogrotate(inp, r.rotateFiles);
    final loki = buildLokiConfig(inp, inp.replicas);
    final allConfigs = '$ilm\n\n# /etc/logrotate.d/app\n$logrotate\n\n# loki.yaml\n$loki';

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
                    for (var i = 0; i < kLogCapacityPresets.length; i++)
                      OpsSmallButton(
                        key: Key('logcap-preset-$i'),
                        label: s.presetLabel(kLogCapacityPresets[i].key),
                        onTap: () => _applyPreset(kLogCapacityPresets[i]),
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
                OtherSectionTitle(s.logTitle),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _field('logcap-single', s.singleHostDailyGb, 'singleHostDailyGb'),
                    _field('logcap-hosts', s.hosts, 'hosts'),
                    _field('logcap-compression', s.compressionRatio, 'compressionRatio'),
                    _field('logcap-replicas', s.replicas, 'replicas'),
                    _field('logcap-overhead', s.overheadPct, 'overheadPct'),
                    _field('logcap-retention', s.retentionDays, 'retentionDays'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  s.formulaHint,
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
                OtherSectionTitle(s.capacityTitle),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _field('logcap-node-disk', s.nodeDiskTb, 'nodeDiskTb'),
                    _field('logcap-node-disks', s.nodeDiskCount, 'nodeDiskCount'),
                    _field('logcap-watermark', s.watermarkPct, 'watermarkPct'),
                    _field('logcap-shard', s.shardTargetGb, 'shardTargetGb'),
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
                OtherSectionTitle(s.localTitle),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _field('logcap-local-retention', s.localRetentionDays, 'localRetentionDays'),
                    _field('logcap-rotate-size', s.rotateSizeMb, 'rotateSizeMb'),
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
                        lineKey: Key('logcap-error-$e'),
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
                  OtherSectionTitle(s.resultTitle),
                  Text(
                    s.retentionNeed(inp.retentionDays.round()),
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatGb(r.storageGb),
                    key: const Key('logcap-storage'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.rawSummary(
                      formatGb(r.totalRawGb),
                      _trim(r.effectiveRatio, 1),
                      inp.replicas.round(),
                      _trim(inp.overheadPct, 1),
                    ),
                    key: const Key('logcap-raw-summary'),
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
                  OtherSectionTitle(s.detailsTitle),
                  OpsValueRow(
                    label: s.dailyRaw,
                    value: '${formatGb(r.dailyRawGb)} ${s.perDay}',
                    valueKey: const Key('logcap-daily-raw'),
                  ),
                  OpsValueRow(
                    label: s.dailyStored,
                    value: '${formatGb(r.dailyTotalGb)} ${s.perDay}',
                    valueKey: const Key('logcap-daily-stored'),
                  ),
                  OpsValueRow(
                    label: s.avgWrite,
                    value: formatRate(r.avgWriteMbps),
                    valueKey: const Key('logcap-avg-write'),
                  ),
                  OpsValueRow(
                    label: s.monthly,
                    value: formatGb(r.monthlyGb),
                    valueKey: const Key('logcap-monthly'),
                  ),
                  OpsValueRow(
                    label: s.minNodes,
                    value: s.countUnit('${r.minNodes}'),
                    valueKey: const Key('logcap-min-nodes'),
                  ),
                  OpsValueRow(
                    label: s.esShardsDay,
                    value: s.countUnit('${r.shardsPerDay}'),
                    valueKey: const Key('logcap-shards-day'),
                  ),
                  OpsValueRow(
                    label: s.esShardsTotal,
                    value: s.countUnit('${r.primaryShardsTotal}'),
                    valueKey: const Key('logcap-shards-total'),
                  ),
                  OpsValueRow(
                    label: s.shardsWithReplicas,
                    value: s.countUnit('${r.totalShardsWithReplicas}'),
                    valueKey: const Key('logcap-shards-rep'),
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
                      bare: _trim(r.nodeBareTb, 2),
                      w: _trim(inp.watermarkPct, 1),
                      eff: _trim(r.nodeEffectiveTb, 2),
                      min: r.minNodes,
                      cb: _trim(r.clusterBareTb, 2),
                      ce: _trim(r.clusterEffectiveTb, 2),
                      u: _trim(r.clusterUsagePct, 1),
                    ),
                    key: const Key('logcap-cluster'),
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
                  OtherSectionTitle(s.esTitle),
                  Text(
                    s.esText(
                      sd: r.shardsPerDay,
                      avg: _trim(r.avgShardGb, 2),
                      target: _trim(inp.shardTargetGb, 1),
                      rep: inp.replicas.round(),
                      total: r.totalShardsWithReplicas,
                      hours: (inp.retentionDays * 24).round(),
                    ),
                    key: const Key('logcap-es'),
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
                  OtherSectionTitle(s.logrotateTitle),
                  Text(
                    s.logrotateText(
                      per: _trim(inp.singleHostDailyGb, 2),
                      size: _trim(inp.rotateSizeMb, 0),
                      times: r.rotatePerDay,
                      days: inp.localRetentionDays.round(),
                      files: r.rotateFiles,
                      disk: formatGb(r.localDiskGb),
                    ),
                    key: const Key('logcap-logrotate'),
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
                  OtherSectionTitle(s.retentionTitle),
                  Text(
                    s.retentionText(
                      inp.retentionDays.round(),
                      formatGb(r.storageGb),
                    ),
                    key: const Key('logcap-retention-tip'),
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
                  Row(
                    children: <Widget>[
                      Expanded(child: OtherSectionTitle(s.configTitle)),
                      OpsSmallButton(
                        key: const Key('logcap-copy-all'),
                        label: s.copyConfig,
                        filled: true,
                        onTap: () =>
                            copyOtherText(context, allConfigs, s.copied),
                      ),
                    ],
                  ),
                  Text(
                    s.configHint,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.ilmTitle,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  OpsCodeBlock(
                    text: ilm,
                    copyLabel: s.copy,
                    copiedLabel: s.copied,
                    textKey: const Key('logcap-ilm'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.logrotateConfigTitle,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  OpsCodeBlock(
                    text: logrotate,
                    copyLabel: s.copy,
                    copiedLabel: s.copied,
                    textKey: const Key('logcap-logrotate-config'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.lokiTitle,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  OpsCodeBlock(
                    text: loki,
                    copyLabel: s.copy,
                    copiedLabel: s.copied,
                    textKey: const Key('logcap-loki'),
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
        ],
      ),
    );
  }

  Widget _riskCard(
    LogCapacityStrings s,
    RiskLevel level,
    List<LogRisk> risks,
  ) {
    final color = _riskColor(level);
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
                  key: const Key('logcap-risk-level'),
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
