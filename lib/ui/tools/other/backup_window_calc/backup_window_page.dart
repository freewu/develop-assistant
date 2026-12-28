import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../ops_widgets.dart';
import '../other_common.dart';
import 'backup_window_core.dart';
import 'backup_window_lang.dart';
import 'backup_window_strings.dart';

class BackupWindowPage extends StatefulWidget {
  const BackupWindowPage({super.key});

  @override
  State<BackupWindowPage> createState() => _BackupWindowPageState();
}

class _BackupWindowPageState extends State<BackupWindowPage> {
  static const Map<String, double> _defaults = <String, double>{
    'dataTb': 1,
    'compressRatio': 2,
    'dedupPct': 20,
    'freqPerDay': 1,
    'fullCycleDays': 7,
    'dailyChangePct': 5,
    'retentionDays': 30,
    'windowHours': 8,
    'backupBandwidthMbps': 200,
    'fixedOverheadMin': 15,
    'restoreSpeedMbps': 300,
    'restoreOverheadMin': 30,
    'targetRpoHours': 24,
    'targetRtoHours': 4,
  };

  final Map<String, TextEditingController> _ctrls =
      <String, TextEditingController>{
        for (final e in _defaults.entries)
          e.key: TextEditingController(text: opsFmtNum(e.value)),
      };

  BackupMode _mode = kDefaultBackupInput.mode;
  bool _copies3 = true;
  bool _media2 = true;
  bool _offsite1 = false;

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(String key) =>
      double.tryParse(_ctrls[key]!.text.trim().replaceAll(',', '')) ?? 0;

  BackupInput get _input => BackupInput(
    dataTb: _num('dataTb'),
    compressRatio: _num('compressRatio'),
    dedupPct: _num('dedupPct'),
    mode: _mode,
    freqPerDay: _num('freqPerDay'),
    fullCycleDays: _num('fullCycleDays'),
    dailyChangePct: _num('dailyChangePct'),
    retentionDays: _num('retentionDays'),
    windowHours: _num('windowHours'),
    backupBandwidthMbps: _num('backupBandwidthMbps'),
    fixedOverheadMin: _num('fixedOverheadMin'),
    restoreSpeedMbps: _num('restoreSpeedMbps'),
    restoreOverheadMin: _num('restoreOverheadMin'),
    targetRpoHours: _num('targetRpoHours'),
    targetRtoHours: _num('targetRtoHours'),
  );

  void _applyPreset(BackupPreset p) {
    final inp = applyBackupPreset(p);
    setState(() {
      _mode = inp.mode;
      _ctrls['dataTb']!.text = opsFmtNum(inp.dataTb);
      _ctrls['compressRatio']!.text = opsFmtNum(inp.compressRatio);
      _ctrls['dedupPct']!.text = opsFmtNum(inp.dedupPct);
      _ctrls['freqPerDay']!.text = opsFmtNum(inp.freqPerDay);
      _ctrls['fullCycleDays']!.text = opsFmtNum(inp.fullCycleDays);
      _ctrls['dailyChangePct']!.text = opsFmtNum(inp.dailyChangePct);
      _ctrls['retentionDays']!.text = opsFmtNum(inp.retentionDays);
      _ctrls['windowHours']!.text = opsFmtNum(inp.windowHours);
      _ctrls['backupBandwidthMbps']!.text = opsFmtNum(inp.backupBandwidthMbps);
      _ctrls['fixedOverheadMin']!.text = opsFmtNum(inp.fixedOverheadMin);
      _ctrls['restoreSpeedMbps']!.text = opsFmtNum(inp.restoreSpeedMbps);
      _ctrls['restoreOverheadMin']!.text = opsFmtNum(inp.restoreOverheadMin);
      _ctrls['targetRpoHours']!.text = opsFmtNum(inp.targetRpoHours);
      _ctrls['targetRtoHours']!.text = opsFmtNum(inp.targetRtoHours);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = backupS;
    final t = toolText(kBackupWindowLang);
    final inp = _input;
    final errors = validateBackup(inp);
    final r = calcBackup(inp);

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
                    for (var i = 0; i < kBackupPresets.length; i++)
                      OpsSmallButton(
                        key: Key('backup-preset-$i'),
                        label: s.presetLabel(kBackupPresets[i].key),
                        onTap: () => _applyPreset(kBackupPresets[i]),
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
                OtherSectionTitle(s.dataTitle),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _field('backup-data', s.dataTb, 'dataTb'),
                    _field('backup-compress', s.compressRatio, 'compressRatio'),
                    _field('backup-dedup', s.dedupPct, 'dedupPct'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  s.effectiveText(r.effectiveRatioPct.toStringAsFixed(0)),
                  key: const Key('backup-effective'),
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
                OtherSectionTitle(s.policyTitle),
                Text(
                  s.modeLabel,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 6),
                opsChoiceBar<BackupMode>(
                  value: _mode,
                  keyPrefix: 'backup-mode',
                  options: <(BackupMode, String)>[
                    for (final m in BackupMode.values) (m, s.modeLabelOf(m)),
                  ],
                  onChanged: (v) => setState(() => _mode = v),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _field('backup-freq', s.freqPerDay, 'freqPerDay'),
                    _field('backup-full-cycle', s.fullCycleDays, 'fullCycleDays'),
                    _field('backup-daily-change', s.dailyChangePct, 'dailyChangePct'),
                    _field('backup-retention', s.retentionDays, 'retentionDays'),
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
                OtherSectionTitle(s.windowTitle),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _field('backup-window', s.windowHours, 'windowHours'),
                    _field('backup-bw', s.backupBandwidthMbps, 'backupBandwidthMbps'),
                    _field('backup-fixed', s.fixedOverheadMin, 'fixedOverheadMin'),
                    _field('backup-restore-speed', s.restoreSpeedMbps, 'restoreSpeedMbps'),
                    _field('backup-restore-overhead', s.restoreOverheadMin, 'restoreOverheadMin'),
                    _field('backup-target-rpo', s.targetRpoHours, 'targetRpoHours'),
                    _field('backup-target-rto', s.targetRtoHours, 'targetRtoHours'),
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
                OtherSectionTitle(s.checklistTitle),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    OpsCheckTile(
                      key: const Key('backup-check-copies'),
                      label: s.checkCopies,
                      subtitle: s.checkCopiesTip,
                      checked: _copies3,
                      onChanged: (v) => setState(() => _copies3 = v),
                    ),
                    OpsCheckTile(
                      key: const Key('backup-check-media'),
                      label: s.checkMedia,
                      subtitle: s.checkMediaTip,
                      checked: _media2,
                      onChanged: (v) => setState(() => _media2 = v),
                    ),
                    OpsCheckTile(
                      key: const Key('backup-check-offsite'),
                      label: s.checkOffsite,
                      subtitle: s.checkOffsiteTip,
                      checked: _offsite1,
                      onChanged: (v) => setState(() => _offsite1 = v),
                    ),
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
                        lineKey: Key('backup-error-$e'),
                      ),
                    ),
                ],
              ),
            ),
          if (errors.isEmpty) ...<Widget>[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(s.resultTitle),
                  Wrap(
                    spacing: 24,
                    runSpacing: 14,
                    children: <Widget>[
                      _metric(
                        s.actualRpo,
                        s.formatHours(r.actualRpoHours),
                        r.rpoOk,
                        s,
                        valueKey: const Key('backup-rpo'),
                        statusKey: const Key('backup-rpo-status'),
                        hint: s.rpoTarget(
                          _trim(inp.targetRpoHours),
                          formatBackupGb(r.maxDataLossGb),
                        ),
                      ),
                      _metric(
                        s.estimatedRto,
                        s.formatMinutes(r.estimatedRtoMin),
                        r.rtoOk,
                        s,
                        valueKey: const Key('backup-rto'),
                        statusKey: const Key('backup-rto-status'),
                        hint: s.rtoTarget(
                          _trim(inp.targetRtoHours),
                          formatBackupGb(r.restoreChainGb),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            s.backupWindow,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: (r.windowOk
                                      ? AppColors.primary
                                      : AppColors.error)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              r.windowOk
                                  ? s.windowOk(
                                      r.windowUsagePct.toStringAsFixed(0),
                                    )
                                  : s.windowBad(
                                      r.windowUsagePct.toStringAsFixed(0),
                                    ),
                              key: const Key('backup-window-result'),
                              style: TextStyle(
                                color: r.windowOk
                                    ? AppColors.primary
                                    : AppColors.error,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.minBwHint('${r.minBandwidthMbps.ceil()}'),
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
                  OpsValueRow(
                    label: s.fullDataLabel,
                    value: formatBackupGb(r.fullDataGb),
                    valueKey: const Key('backup-full-size'),
                  ),
                  OpsValueRow(
                    label: s.fullDurationLabel,
                    value: s.formatMinutes(r.fullDurationMin),
                    valueKey: const Key('backup-full-time'),
                  ),
                  OpsValueRow(
                    label: s.incDataLabel,
                    value: formatBackupGb(r.incDataGb),
                    valueKey: const Key('backup-inc-size'),
                  ),
                  OpsValueRow(
                    label: s.incDurationLabel,
                    value: s.formatMinutes(r.incDurationMin),
                    valueKey: const Key('backup-inc-time'),
                  ),
                  OpsValueRow(
                    label: s.restoreChainLabel,
                    value: formatBackupGb(r.restoreChainGb),
                    valueKey: const Key('backup-chain-size'),
                  ),
                  OpsValueRow(
                    label: s.retentionEstLabel,
                    value:
                        '${formatBackupGb(r.retentionTotalGb)}（${s.retentionBreak('${r.retentionFullCount}', '${r.retentionIncCount}')}）',
                    valueKey: const Key('backup-retention-total'),
                  ),
                  OpsValueRow(
                    label: s.withBufferLabel,
                    value: formatBackupGb(r.retentionWithBufferGb),
                    valueKey: const Key('backup-retention-buf'),
                  ),
                  OpsValueRow(
                    label: s.minBwLabel,
                    value: '${r.minBandwidthMbps.toStringAsFixed(1)} MB/s',
                    valueKey: const Key('backup-min-bw-value'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(s.windowEvalTitle),
                  Text(
                    s.windowEvalText(
                      gb: formatBackupGb(r.fullDataGb),
                      bw: _trim(inp.backupBandwidthMbps),
                      dur: s.formatMinutes(r.fullDurationMin),
                      win: _trim(inp.windowHours),
                      left: (inp.windowHours - r.fullDurationMin / 60)
                          .clamp(0, double.infinity)
                          .toStringAsFixed(2),
                      inc: formatBackupGb(r.incDataGb),
                      incDur: s.formatMinutes(r.incDurationMin),
                    ),
                    key: const Key('backup-window-eval'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${s.chainText(inp, r)} ${s.restoreEvalText(
                      sp: _trim(inp.restoreSpeedMbps),
                      dur: s.formatMinutes(r.estimatedRtoMin),
                      ov: _trim(inp.restoreOverheadMin),
                    )}',
                    key: const Key('backup-restore-eval'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.retentionEvalText(
                      d: _trim(inp.retentionDays),
                      f: '${r.retentionFullCount}',
                      i: '${r.retentionIncCount}',
                      total: formatBackupGb(r.retentionTotalGb),
                      buf: formatBackupGb(r.retentionWithBufferGb),
                    ),
                    key: const Key('backup-retention-eval'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      height: 1.5,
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
                  OtherSectionTitle(s.checklistResultTitle),
                  _checkRow(s, s.checkCopies, s.checkCopiesTip, _copies3, 'copies'),
                  _checkRow(s, s.checkMedia, s.checkMediaTip, _media2, 'media'),
                  _checkRow(s, s.checkOffsite, s.checkOffsiteTip, _offsite1, 'offsite'),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(s.modeCompareTitle),
                opsTableHeader(<(String, int)>[
                  (s.modeCol, 3),
                  (s.dataPerRun, 4),
                  (s.chainCol, 3),
                  (s.traitsCol, 3),
                  (s.sceneCol, 4),
                ]),
                Divider(height: 12, color: AppColors.outline),
                for (final m in BackupMode.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 3,
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text(
                                s.modeLabelOf(m),
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (_mode == m)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryContainer,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    s.current,
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text(
                            s.modeDataDesc(m),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            s.modeChainOf(m),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            s.modeFeatureOf(m),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text(
                            s.modeSceneOf(m),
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
                for (final line in s.notes)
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

  Widget _metric(
    String label,
    String value,
    bool ok,
    BackupStrings s, {
    required Key valueKey,
    required Key statusKey,
    required String hint,
  }) {
    final color = ok ? AppColors.primary : AppColors.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              value,
              key: valueKey,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                ok ? s.ok : s.missed,
                key: statusKey,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          hint,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  Widget _checkRow(
    BackupStrings s,
    String label,
    String tip,
    bool checked,
    String keyName,
  ) {
    final color = checked ? AppColors.primary : AppColors.error;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            margin: const EdgeInsets.only(top: 1),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              checked ? s.met : s.missing,
              key: Key('backup-result-$keyName'),
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: '$label  ',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                    ),
                  ),
                  TextSpan(
                    text: checked ? tip : s.recheckTip,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _trim(double n, [int digits = 2]) {
    if (!n.isFinite) return '—';
    final s = n.toStringAsFixed(digits);
    if (!s.contains('.')) return s;
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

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
