import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../ops_widgets.dart';
import '../other_common.dart';
import 'disk_iops_core.dart';
import 'disk_iops_lang.dart';
import 'disk_iops_strings.dart';

class DiskIopsPage extends StatefulWidget {
  const DiskIopsPage({super.key});

  @override
  State<DiskIopsPage> createState() => _DiskIopsPageState();
}

class _DiskIopsPageState extends State<DiskIopsPage> {
  RaidLevel _level = kDefaultIopsInput.level;
  final TextEditingController _disks =
      TextEditingController(text: '${kDefaultIopsInput.disks.round()}');
  final TextEditingController _group =
      TextEditingController(text: '${kDefaultIopsInput.groupSize.round()}');
  final TextEditingController _cap = TextEditingController(text: '4');
  bool _capTb = true;
  final TextEditingController _diskIops = TextEditingController(text: '90');
  final TextEditingController _seq = TextEditingController(text: '180');
  final TextEditingController _latency = TextEditingController(text: '8.3');
  final TextEditingController _rebuild = TextEditingController(text: '80');
  final TextEditingController _readPct = TextEditingController(text: '70');

  @override
  void dispose() {
    for (final c in <TextEditingController>[
      _disks,
      _group,
      _cap,
      _diskIops,
      _seq,
      _latency,
      _rebuild,
      _readPct,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double _parse(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '')) ?? 0;

  double get _capGb => _capTb ? _parse(_cap) * 1000 : _parse(_cap);

  IopsInput get _input => IopsInput(
    level: _level,
    disks: _parse(_disks),
    capGb: _capGb,
    diskIops: _parse(_diskIops),
    diskSeqMbps: _parse(_seq),
    diskLatencyMs: _parse(_latency),
    rebuildMbps: _parse(_rebuild),
    readPct: _parse(_readPct),
    groupSize: _parse(_group),
  );

  void _applyPreset(IopsPreset p) {
    final next = applyIopsPreset(p);
    setState(() {
      _level = next.level;
      _disks.text = '${next.disks.round()}';
      _group.text = '${next.groupSize.round()}';
      if (next.capGb >= 1000 && next.capGb % 1000 == 0) {
        _capTb = true;
        _cap.text = _trim(next.capGb / 1000);
      } else {
        _capTb = false;
        _cap.text = _trim(next.capGb);
      }
      _diskIops.text = _trim(next.diskIops);
      _seq.text = _trim(next.diskSeqMbps);
      _latency.text = _trim(next.diskLatencyMs);
      _rebuild.text = _trim(next.rebuildMbps);
      _readPct.text = _trim(next.readPct);
    });
  }

  void _applyDisk(DiskType d) {
    setState(() {
      _diskIops.text = _trim(d.randomIops);
      _seq.text = _trim(d.seqMbps);
      _latency.text = _trim(d.latencyMs);
    });
  }

  String _trim(double v) {
    if (v == v.roundToDouble()) return '${v.round()}';
    return v
        .toStringAsFixed(3)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final s = diskIopsS;
    final t = toolText(kDiskIopsLang);
    final inp = _input;
    final errors = validateIops(inp);
    final r = calcIops(inp);
    final meta = kRaidMeta[_level]!;
    final readPct = inp.readPct.clamp(0.0, 100.0).toDouble();
    final capText = _capTb
        ? '${_trim(_parse(_cap))} TB'
        : '${_trim(_parse(_cap))} GB';
    final speed = math.min(inp.rebuildMbps, inp.diskSeqMbps);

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
                OtherSectionTitle(s.diskTypeTitle),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final d in kDiskTypes)
                      OpsSmallButton(
                        key: Key('iops-disk-${d.key}'),
                        label: s.diskLabel(d.key),
                        filled:
                            inp.diskIops == d.randomIops &&
                            inp.diskSeqMbps == d.seqMbps &&
                            inp.diskLatencyMs == d.latencyMs,
                        onTap: () => _applyDisk(d),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  s.baselineText(
                    formatNumber(inp.diskIops),
                    formatNumber(inp.diskSeqMbps),
                    formatLatency(inp.diskLatencyMs),
                  ),
                  key: const Key('iops-baseline'),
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
                OtherSectionTitle(s.presetsTitle),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (var i = 0; i < kIopsPresets.length; i++)
                      OpsSmallButton(
                        key: Key('iops-preset-$i'),
                        label: s.presetLabel(kIopsPresets[i].key),
                        onTap: () => _applyPreset(kIopsPresets[i]),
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
                OtherSectionTitle(s.paramsTitle),
                Text(
                  s.raidLevel,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 6),
                opsChoiceBar<RaidLevel>(
                  value: _level,
                  keyPrefix: 'iops-level',
                  options: <(RaidLevel, String)>[
                    for (final lv in kRaidLevels) (lv, lv.label),
                  ],
                  onChanged: (v) => setState(() => _level = v),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _field('iops-disks', s.disks, _disks),
                    if (meta.groupMin != null)
                      _field('iops-group', s.groupSize, _group),
                    SizedBox(
                      width: 200,
                      child: LabeledField(
                        label: s.capGb,
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: opsNumberField(
                                key: const Key('iops-cap'),
                                controller: _cap,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 6),
                            opsChoiceBar<bool>(
                              value: _capTb,
                              keyPrefix: 'iops-cap-unit',
                              options: const <(bool, String)>[
                                (true, 'TB'),
                                (false, 'GB'),
                              ],
                              onChanged: (v) => setState(() => _capTb = v),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _field('iops-disk-iops', s.diskIops, _diskIops),
                    _field('iops-seq', s.diskSeq, _seq),
                    _field('iops-latency', s.diskLatency, _latency),
                    _field('iops-rebuild', s.rebuildMbps, _rebuild),
                    _field('iops-read', s.readPct, _readPct),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (final pct in const <int>[100, 70, 50, 30, 0])
                      OpsSmallButton(
                        key: Key('iops-read-$pct'),
                        label: s.readPresetLabel(pct),
                        filled: inp.readPct == pct,
                        onTap: () => setState(() => _readPct.text = '$pct'),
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
                        message: s.translateError(e),
                        isError: true,
                        lineKey: Key('iops-error-$e'),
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
                  Text(
                    s.mixedHeadline(
                      _level.label,
                      _trim(readPct),
                      _trim(100 - readPct),
                    ),
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  SelectableText.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        TextSpan(
                          text: formatNumber(r.mixedIops, 1),
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: ' IOPS',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    key: const Key('iops-mixed'),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.mixedSub(
                      r.random4kMbps.toStringAsFixed(2),
                      formatNumber(r.mixedSeqMbps),
                    ),
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  OpsValueRow(
                    label: s.maxReadIops,
                    value: formatNumber(r.maxReadIops),
                    valueKey: const Key('iops-max-read'),
                  ),
                  OpsValueRow(
                    label: s.maxWriteIops,
                    value: formatNumber(r.maxWriteIops, 1),
                    valueKey: const Key('iops-max-write'),
                  ),
                  OpsValueRow(
                    label: s.seqRead,
                    value: '${formatNumber(r.seqReadMbps)} MB/s',
                    valueKey: const Key('iops-seq-read'),
                  ),
                  OpsValueRow(
                    label: s.seqWrite,
                    value: '${formatNumber(r.seqWriteMbps)} MB/s',
                    valueKey: const Key('iops-seq-write'),
                  ),
                  OpsValueRow(
                    label: s.writePenalty,
                    value: '${_trim(r.layout.writePenalty)}×',
                    valueKey: const Key('iops-write-penalty'),
                  ),
                  OpsValueRow(
                    label: s.readParallel,
                    value: '×${r.layout.readParallel}',
                    valueKey: const Key('iops-read-parallel'),
                  ),
                  OpsValueRow(
                    label: s.random4kLabel,
                    value: '${r.random4kMbps.toStringAsFixed(2)} MB/s',
                    valueKey: const Key('iops-random4k'),
                  ),
                  OpsValueRow(
                    label: s.rebuildTime,
                    value: s.formatHoursLocalized(r.rebuildHours),
                    valueKey: const Key('iops-rebuild-time'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(s.latencyTitle),
                  Text(
                    s.latencyText(
                      formatLatency(r.readLatencyMs),
                      formatLatency(r.writeLatencyMs),
                      s.formatHoursLocalized(r.rebuildHours),
                      capText,
                      _trim(speed),
                    ),
                    key: const Key('iops-latency-text'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.layoutText(
                      '${r.layout.dataDisks}',
                      '${r.layout.parityDisks}',
                      '${r.layout.spareDisks}',
                      formatCapGb(r.layout.usableGb),
                      s.diskScene(meta.scene),
                    ),
                    key: const Key('iops-layout-text'),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5,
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
                OtherSectionTitle(s.baselineTitle),
                opsTableHeader(<(String, int)>[
                  (s.colType, 4),
                  (s.colIops, 2),
                  (s.colSeq, 2),
                  (s.colLatency, 2),
                  (s.colScene, 5),
                ]),
                Divider(height: 12, color: AppColors.outline),
                for (final d in kDiskTypes)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 4,
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text(
                                s.diskLabel(d.key),
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (inp.diskIops == d.randomIops &&
                                  inp.diskSeqMbps == d.seqMbps &&
                                  inp.diskLatencyMs == d.latencyMs)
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
                          flex: 2,
                          child: Text(
                            formatNumber(d.randomIops),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${formatNumber(d.seqMbps)} MB/s',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            formatLatency(d.latencyMs),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 5,
                          child: Text(
                            s.diskScene(d.scene),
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
                const SizedBox(height: 6),
                Text(
                  s.tableNote,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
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

  Widget _field(String key, String label, TextEditingController c) => SizedBox(
    width: 168,
    child: LabeledField(
      label: label,
      child: opsNumberField(
        key: Key(key),
        controller: c,
        onChanged: (_) => setState(() {}),
      ),
    ),
  );
}
