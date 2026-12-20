import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../ops_widgets.dart';
import '../other_common.dart';
import 'lvm_calc_lang.dart';
import 'lvm_calc_strings.dart';
import 'lvm_core.dart';

class _LvRow {
  _LvRow(LvSpec spec)
    : nameCtrl = TextEditingController(text: spec.name),
      sizeCtrl = TextEditingController(text: opsFmt(spec.sizeGb)),
      fs = spec.fs;

  final TextEditingController nameCtrl;
  final TextEditingController sizeCtrl;
  LvFs fs;

  LvSpec toSpec() => LvSpec(
    name: nameCtrl.text.trim(),
    sizeGb: double.tryParse(sizeCtrl.text.trim()) ?? 0,
    fs: fs,
  );

  void dispose() {
    nameCtrl.dispose();
    sizeCtrl.dispose();
  }
}

class LvmCalcPage extends StatefulWidget {
  const LvmCalcPage({super.key});

  @override
  State<LvmCalcPage> createState() => _LvmCalcPageState();
}

class _LvmCalcPageState extends State<LvmCalcPage> {
  final _countCtrl = TextEditingController(text: '4');
  final _sizeCtrl = TextEditingController(text: '2');
  final _peCtrl = TextEditingController(text: '4');
  final _reserveCtrl = TextEditingController(text: '10');
  final _vgCtrl = TextEditingController(text: 'vg_data');
  final _overheadCtrl = TextEditingController(text: '2');
  LvmDiskUnit _unit = LvmDiskUnit.tb;
  late List<_LvRow> _rows;

  @override
  void initState() {
    super.initState();
    _rows = [for (final lv in kDefaultLvmInput.lvs) _LvRow(lv)];
  }

  @override
  void dispose() {
    _countCtrl.dispose();
    _sizeCtrl.dispose();
    _peCtrl.dispose();
    _reserveCtrl.dispose();
    _vgCtrl.dispose();
    _overheadCtrl.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '')) ?? 0;

  LvmInput get _input => LvmInput(
    diskCount: _num(_countCtrl),
    diskSize: _num(_sizeCtrl),
    diskUnit: _unit,
    peSizeMb: _num(_peCtrl),
    vgReservePercent: _num(_reserveCtrl),
    vgName: _vgCtrl.text.trim(),
    fsOverheadPercent: _num(_overheadCtrl),
    lvs: [for (final r in _rows) r.toSpec()],
  );

  void _applyPreset(LvmPreset preset) {
    if (preset.patch.vgReservePercent != null) {
      _reserveCtrl.text = opsFmt(preset.patch.vgReservePercent!);
    }
    final lvs = preset.patch.lvs;
    if (lvs != null) {
      for (final r in _rows) {
        r.dispose();
      }
      _rows = [for (final lv in lvs) _LvRow(lv)];
    }
    setState(() {});
  }

  void _addRow() {
    setState(() {
      _rows.add(_LvRow(const LvSpec(name: 'lv_data', sizeGb: 100, fs: LvFs.xfs)));
    });
  }

  void _removeRow(int index) {
    setState(() {
      _rows.removeAt(index).dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = lvmS;
    final t = toolText(kLvmCalcLang);
    final input = _input;
    final r = computeLvm(input);
    final cmds = buildLvmCommands(input, r, s.commandLabels);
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
                OtherSectionTitle(s.presets),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (var i = 0; i < kLvmPresets.length; i++)
                      OpsSmallButton(
                        key: Key('lvm-preset-$i'),
                        label: s.presetLabel(kLvmPresets[i].key),
                        onTap: () => _applyPreset(kLvmPresets[i]),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _field('lvm-count', s.diskCount, _countCtrl, 140),
                    _field('lvm-size', s.diskSize, _sizeCtrl, 140),
                    SizedBox(
                      width: 140,
                      child: LabeledField(
                        label: s.diskSize,
                        child: ToolChoiceBar<LvmDiskUnit>(
                          value: _unit,
                          options: const <(LvmDiskUnit, String)>[
                            (LvmDiskUnit.gb, 'GB'),
                            (LvmDiskUnit.tb, 'TB'),
                          ],
                          onChanged: (v) => setState(() => _unit = v),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 140,
                      child: LabeledField(
                        label: s.peSize,
                        child: ToolDropdown<double>(
                          value: kPeOptions.contains(_num(_peCtrl))
                              ? _num(_peCtrl)
                              : 4,
                          width: 140,
                          options: <(String, double)>[
                            for (final p in kPeOptions) ('${p.round()} MB', p),
                          ],
                          onChanged: (v) => setState(
                            () => _peCtrl.text = opsFmt(v),
                          ),
                        ),
                      ),
                    ),
                    _field('lvm-reserve', s.reserve, _reserveCtrl, 140),
                    _field('lvm-vg', s.vgName, _vgCtrl, 160),
                    _field('lvm-overhead', s.fsOverhead, _overheadCtrl, 140),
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
                OtherSectionTitle(s.lvTitle),
                Text(
                  s.lvHint,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < _rows.length; i++) _lvEditor(i, s),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OpsSmallButton(
                    key: const Key('lvm-add-lv'),
                    label: s.addLv,
                    icon: Icons.add_rounded,
                    onTap: _addRow,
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
                OtherSectionTitle(s.resultTitle),
                if (r.error != null) ...<Widget>[
                  OpsNotice(
                    message: s.errorText(r.error!),
                    isError: true,
                    lineKey: const Key('lvm-error'),
                  ),
                  const SizedBox(height: 8),
                ],
                OpsValueRow(label: s.rawGb, value: formatGb(r.rawGb), valueKey: const Key('lvm-raw')),
                OpsValueRow(label: s.reserveGb, value: formatGb(r.vgReserveGb), valueKey: const Key('lvm-reserve-gb')),
                OpsValueRow(
                  label: s.resultTitle,
                  value: formatGb(r.peAlignedGb),
                  valueKey: const Key('lvm-usable'),
                ),
                Text(
                  s.peInfo(r.peCount, _num(_peCtrl), r.metadataGb * 1024),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                ),
                const SizedBox(height: 8),
                OpsValueRow(
                  label: s.allocLabel,
                  value:
                      '${formatGb(r.allocatedGb)} / ${formatGb(r.peAlignedGb)}',
                  valueKey: const Key('lvm-allocated'),
                ),
                OpsValueRow(label: s.remaining, value: formatGb(r.remainingGb), valueKey: const Key('lvm-remaining')),
                OpsValueRow(label: s.overhead, value: formatGb(r.fsOverheadGb), valueKey: const Key('lvm-overhead-gb')),
                OpsValueRow(label: s.writable, value: formatGb(r.writableGb), valueKey: const Key('lvm-writable')),
                OpsValueRow(
                  label: s.usage,
                  value: '${r.usagePercent.toStringAsFixed(1)}%',
                  valueKey: const Key('lvm-usage'),
                ),
              ],
            ),
          ),
          if (r.error == null) ...<Widget>[
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(s.commandTitle),
                  Text(
                    s.note,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OpsCodeBlock(
                    text: cmds,
                    copyLabel: s.copy,
                    copiedLabel: s.copied,
                    textKey: const Key('lvm-commands'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _field(
    String key,
    String label,
    TextEditingController ctrl,
    double width,
  ) {
    return SizedBox(
      width: width,
      child: LabeledField(
        label: label,
        child: ToolField(
          fieldKey: Key(key),
          controller: ctrl,
          onChanged: (_) => setState(() {}),
        ),
      ),
    );
  }

  Widget _lvEditor(int i, LvmCalcStrings s) {
    final row = _rows[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 3,
            child: ToolField(
              fieldKey: Key('lvm-lv-name-$i'),
              controller: row.nameCtrl,
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: ToolField(
              fieldKey: Key('lvm-lv-size-$i'),
              controller: row.sizeCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 8),
          ToolDropdown<LvFs>(
            value: row.fs,
            width: 96,
            options: const <(String, LvFs)>[
              ('xfs', LvFs.xfs),
              ('ext4', LvFs.ext4),
              ('swap', LvFs.swap),
            ],
            onChanged: (v) => setState(() => row.fs = v),
          ),
          IconButton(
            key: Key('lvm-lv-remove-$i'),
            tooltip: s.remove,
            onPressed: () => _removeRow(i),
            icon: Icon(Icons.delete_outline_rounded, size: 17, color: AppColors.error),
          ),
        ],
      ),
    );
  }
}
