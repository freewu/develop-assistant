import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../ppi_core.dart';
import '../value_strings.dart';
import 'ppi_calc_lang.dart';

/// PPI 计算：分辨率宽高 + 对角线英寸，实时给出 PPI、Pentile 等效值等。
class PpiCalcPage extends StatelessWidget {
  const PpiCalcPage({super.key});

  @override
  Widget build(BuildContext context) {
    final info = toolText(kValuePpiCalcLang);
    return ToolScaffold(
      title: info.name,
      subtitle: info.tagline,
      child: const _PpiBody(),
    );
  }
}

class _PpiBody extends StatefulWidget {
  const _PpiBody();

  @override
  State<_PpiBody> createState() => _PpiBodyState();
}

class _PpiBodyState extends State<_PpiBody> {
  final TextEditingController _width = TextEditingController(text: '1080');
  final TextEditingController _height = TextEditingController(text: '1920');
  final TextEditingController _diag = TextEditingController(text: '5.5');

  @override
  void initState() {
    super.initState();
    _width.addListener(_refresh);
    _height.addListener(_refresh);
    _diag.addListener(_refresh);
  }

  @override
  void dispose() {
    _width.removeListener(_refresh);
    _height.removeListener(_refresh);
    _diag.removeListener(_refresh);
    _width.dispose();
    _height.dispose();
    _diag.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  ScreenPreset? get _matchedPreset {
    final w = double.tryParse(_width.text.trim());
    final h = double.tryParse(_height.text.trim());
    final d = double.tryParse(_diag.text.trim());
    if (w == null || h == null || d == null) return null;
    for (final p in kScreenPresets) {
      if (p.widthPx == w && p.heightPx == h && (p.diagInch - d).abs() < 0.01) {
        return p;
      }
    }
    return null;
  }

  void _applyPreset(String key) {
    for (final p in kScreenPresets) {
      if (p.key == key) {
        _width.text = '${p.widthPx}';
        _height.text = '${p.heightPx}';
        _diag.text = '${p.diagInch}';
        return;
      }
    }
  }

  String _fmtNum(double v) {
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toString();
  }

  String _fmtInt(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final v = valueT;
    final wt = _width.text.trim();
    final ht = _height.text.trim();
    final dt = _diag.text.trim();

    PpiResult? res;
    String? error;
    if (wt.isNotEmpty && ht.isNotEmpty && dt.isNotEmpty) {
      final w = double.tryParse(wt);
      final h = double.tryParse(ht);
      final d = double.tryParse(dt);
      if (w == null ||
          h == null ||
          d == null ||
          !w.isFinite ||
          !h.isFinite ||
          !d.isFinite) {
        error = v.ppiNumbersError;
      } else if (w <= 0 || h <= 0) {
        error = v.ppiSizeError;
      } else if (d <= 0) {
        error = v.ppiDiagError;
      } else {
        res = calcPpi(PpiParams(widthPx: w, heightPx: h, diagInch: d));
      }
    }

    final matched = _matchedPreset;
    // 自定义项用空字符串表示，下拉里显示为 '—'。
    final presetValue = matched?.key ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LabeledField(
          label: v.ppiPresets,
          child: Row(
            children: <Widget>[
              ToolDropdown<String>(
                key: const Key('ppi-preset'),
                value: presetValue,
                width: 320,
                options: <(String, String)>[
                  ('—', ''),
                  for (final p in kScreenPresets) (ppiPresetLabel(p), p.key),
                ],
                onChanged: _applyPreset,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  v.ppiHint,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FieldRow(
          children: <Widget>[
            SizedBox(
              width: 170,
              child: LabeledField(
                label: v.ppiWidth,
                child: ToolField(
                  key: const Key('ppi-width'),
                  controller: _width,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 170,
              child: LabeledField(
                label: v.ppiHeight,
                child: ToolField(
                  key: const Key('ppi-height'),
                  controller: _height,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 170,
              child: LabeledField(
                label: v.ppiDiag,
                child: ToolField(
                  key: const Key('ppi-diag'),
                  controller: _diag,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              error,
              key: const Key('ppi-error'),
              style: TextStyle(
                color: AppColors.error,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (error == null && res == null)
          Text(
            v.emptyResult,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
          ),
        if (res != null) ...<Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _StatBlock(
                  label: v.ppiStdLabel,
                  value: _fmtNum(res.ppi),
                  note: 'PPI',
                  color: AppColors.primary,
                  valueKey: const Key('ppi-result-std'),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _StatBlock(
                  label: v.ppiPentileLabel,
                  value: _fmtNum(res.pentilePpi),
                  note: 'PPI × 0.8165',
                  color: AppColors.violet,
                  valueKey: const Key('ppi-result-pentile'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              children: <Widget>[
                _MetaRow(
                  label: v.ppiWidthInchLabel,
                  value: '${_fmtNum(res.widthInch)}″',
                ),
                _MetaRow(
                  label: v.ppiHeightInchLabel,
                  value: '${_fmtNum(res.heightInch)}″',
                ),
                _MetaRow(
                  label: v.ppiRgbSubLabel,
                  value: _fmtNum(res.rgbSubpixelPpi),
                ),
                _MetaRow(
                  label: v.ppiPentileSubLabel,
                  value: _fmtNum(res.pentileSubpixelPpi),
                ),
                _MetaRow(
                  label: v.ppiTotalPxLabel,
                  value:
                      '${_fmtInt(res.totalPx.round())} (${_fmtNum(res.megapixel)} MP)',
                ),
                _MetaRow(
                  label: v.ppiRatioLabel,
                  value: res.ratio,
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.label,
    required this.value,
    required this.note,
    required this.color,
    this.valueKey,
  });

  final String label;
  final String value;
  final String note;
  final Color color;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          key: valueKey,
          style: TextStyle(
            color: color,
            fontSize: 30,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        Text(
          note,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.outline.withValues(alpha: 0.5),
                  width: 0.7,
                ),
              ),
            ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
