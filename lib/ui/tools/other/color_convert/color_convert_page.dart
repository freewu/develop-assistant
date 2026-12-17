import 'package:flutter/material.dart' hide ColorScheme;

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../other_common.dart';
import 'color_convert_core.dart';
import 'color_convert_lang.dart';
import 'color_convert_strings.dart';

Color _parseHexColor(String hex) {
  final rgb = colorHexToRgb(hex);
  return Color.fromARGB(255, rgb[0], rgb[1], rgb[2]);
}

bool _isBrightHex(String hex) {
  final rgb = colorHexToRgb(hex);
  return 0.299 * rgb[0] + 0.587 * rgb[1] + 0.114 * rgb[2] > 150;
}

String _colorToHex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// 颜色格式转换页。
class ColorConvertPage extends StatefulWidget {
  const ColorConvertPage({super.key});

  @override
  State<ColorConvertPage> createState() => _ColorConvertPageState();
}

class _ColorConvertPageState extends State<ColorConvertPage> {
  final TextEditingController _input = TextEditingController();

  String _type = kColorAuto;
  int _tab = 0;
  bool _upper = false;
  String _hexInput = '';
  String _autoDetected = '';

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  String get _effectiveType => _type == kColorAuto
      ? (_autoDetected.isEmpty ? kColorHex : _autoDetected)
      : _type;

  String _cased(String value) =>
      _upper ? value.toUpperCase() : value.toLowerCase();

  String _fmtText(String hex, String effectiveType) =>
      _cased(formatColorString(hex, effectiveType));

  void _onChanged(String value) {
    final trimmed = value.trim();
    setState(() {
      if (trimmed.length < 4) {
        _hexInput = '';
        if (trimmed.isEmpty) _autoDetected = '';
        return;
      }
      if (_type == kColorAuto) {
        final detected = detectColorType(trimmed);
        _autoDetected = detected;
        _hexInput = detected.isEmpty ? '' : translateToHex(trimmed, detected);
      } else {
        _hexInput = translateToHex(trimmed, _type);
      }
    });
  }

  void _selectType(String type) {
    if (type == _type) return;
    setState(() {
      _type = type;
      _input.clear();
      _hexInput = '';
      _autoDetected = '';
    });
  }

  void _clear() {
    setState(() {
      _input.clear();
      _hexInput = '';
      _autoDetected = '';
    });
  }

  Future<void> _openPicker() async {
    final s = colorS;
    final initial = _hexInput.isEmpty
        ? _colorToHex(AppColors.primary)
        : _hexInput;
    final picked = await showDialog<String>(
      context: context,
      builder: (_) => _ColorPickerDialog(initialHex: initial, strings: s),
    );
    if (picked == null || !mounted) return;
    final fillType = _type == kColorAuto ? kColorHex : _effectiveType;
    final fillText = _cased(formatColorString(picked, fillType));
    _input.value = TextEditingValue(
      text: fillText,
      selection: TextSelection.collapsed(offset: fillText.length),
    );
    setState(() {
      if (_type == kColorAuto) _autoDetected = kColorHex;
      _hexInput = picked;
    });
  }

  Widget _resultRow(
    BuildContext context,
    ColorConvertStrings s,
    String label,
    String value,
    Key key,
  ) {
    return ResultRow(
      label: label,
      value: value,
      copyTooltip: s.copyOk,
      onCopy: () => copyOtherText(context, value, s.copyOk),
      valueKey: key,
      labelWidth: 96,
    );
  }

  Widget _previewRow(
    BuildContext context,
    ColorConvertStrings s, {
    required String label,
    required String value,
    required Color background,
    required Color foreground,
    required Key valueKey,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => copyOtherText(context, value, s.copyOk),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: foreground.withValues(alpha: 0.8),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: SelectableText(
                    value,
                    key: valueKey,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 12.5,
                      height: 1.45,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                IconButton(
                  tooltip: s.copyOk,
                  onPressed: () => copyOtherText(context, value, s.copyOk),
                  visualDensity: VisualDensity.compact,
                  iconSize: 15,
                  color: foreground,
                  icon: const Icon(Icons.copy_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _formatPane(
    BuildContext context,
    ColorConvertStrings s,
    ColorResult result,
  ) {
    if (result.isEmpty) {
      return ToolCard(
        child: Text(
          s.emptyHint,
          key: const Key('color-empty'),
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
        ),
      );
    }
    final mainColor = _parseHexColor(result.hex);
    final compColor = _parseHexColor(result.complementaryColor);
    final effective = _effectiveType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _previewRow(
          context,
          s,
          label: s.lblColor,
          value: _fmtText(result.hex, effective),
          background: mainColor,
          foreground: _isBrightHex(result.hex)
              ? AppColors.onSwatchDark
              : AppColors.onSwatchLight,
          valueKey: const Key('color-main-value'),
        ),
        _previewRow(
          context,
          s,
          label: s.lblComp,
          value: _fmtText(result.complementaryColor, effective),
          background: compColor,
          foreground: _isBrightHex(result.complementaryColor)
              ? AppColors.onSwatchDark
              : AppColors.onSwatchLight,
          valueKey: const Key('color-comp-value'),
        ),
        const SizedBox(height: 2),
        _resultRow(
          context,
          s,
          'HEX',
          result.hex,
          const Key('color-result-HEX'),
        ),
        _resultRow(
          context,
          s,
          'RGB',
          result.rgb,
          const Key('color-result-RGB'),
        ),
        _resultRow(
          context,
          s,
          'HSL',
          result.hsl,
          const Key('color-result-HSL'),
        ),
        _resultRow(
          context,
          s,
          'CMYK',
          result.cmyk,
          const Key('color-result-CMYK'),
        ),
        _resultRow(
          context,
          s,
          'Keyword',
          result.keyword,
          const Key('color-result-KEYWORD'),
        ),
        _resultRow(
          context,
          s,
          'HSV',
          result.hsv,
          const Key('color-result-HSV'),
        ),
        _resultRow(
          context,
          s,
          'LAB',
          result.lab,
          const Key('color-result-LAB'),
        ),
        _resultRow(
          context,
          s,
          'LCH',
          result.lch,
          const Key('color-result-LCH'),
        ),
        _resultRow(
          context,
          s,
          'XYZ',
          result.xyz,
          const Key('color-result-XYZ'),
        ),
      ],
    );
  }

  Widget _schemePane(
    BuildContext context,
    ColorConvertStrings s,
    ColorResult result,
  ) {
    final schemes = result.isEmpty
        ? <ColorScheme>[]
        : calcColorSchemes(result.hex);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
              children: [
                TextSpan(text: s.siA),
                TextSpan(
                  text: result.isEmpty ? '…' : _cased(result.hex),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'monospace',
                  ),
                ),
                TextSpan(text: '${s.siB}${s.siGray}'),
              ],
            ),
            key: const Key('color-scheme-summary'),
          ),
        ),
        if (schemes.isEmpty)
          ToolCard(
            child: Text(
              s.schemeHint,
              key: const Key('color-scheme-empty'),
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
            ),
          )
        else
          for (final scheme in schemes)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.schemeLabel(scheme.key),
                    key: Key('color-scheme-title-${scheme.key}'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.schemeDesc(scheme.key),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < scheme.colors.length; i++)
                        _SchemeSwatch(
                          scheme: scheme,
                          color: scheme.colors[i],
                          index: i,
                          upper: _upper,
                          strings: s,
                          onTap: () {
                            final text = _cased(scheme.colors[i].hex);
                            copyOtherText(context, text, '$text ${s.copied}');
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = colorS;
    final t = toolText(kColorConvertLang);
    final result = _hexInput.isEmpty
        ? ColorResult.empty
        : buildColorResult(_hexInput, upper: _upper);

    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OtherBanner(message: s.banner),
          const SizedBox(height: 12),
          OtherSectionTitle(s.inputTitle),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final type in kColorInputTypes)
                      ChoiceChip(
                        key: Key('color-type-$type'),
                        label: Text(s.typeLabel(type)),
                        selected: _type == type,
                        onSelected: (_) => _selectType(type),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: _type == type
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        selectedColor: AppColors.primaryContainer,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color: _type == type
                              ? AppColors.primary
                              : AppColors.outline,
                        ),
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                MonoField(
                  label: s.inputLabel,
                  hint: s.placeholder(_type),
                  controller: _input,
                  onCopy: () => copyOtherText(context, _input.text, s.copyOk),
                  copyTooltip: s.copyOk,
                  minLines: 2,
                  maxLines: 4,
                  fieldKey: const Key('color-input'),
                  onChanged: _onChanged,
                ),
                if (_type == kColorAuto) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${s.autoTag}: ${_autoDetected.isEmpty ? '—' : _autoDetected}',
                    key: const Key('color-auto-detected'),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilterChip(
                      key: const Key('color-upper'),
                      label: Text(s.upperLabel),
                      selected: _upper,
                      onSelected: (value) => setState(() => _upper = value),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: _upper
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      selectedColor: AppColors.primaryContainer,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: _upper ? AppColors.primary : AppColors.outline,
                      ),
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                    ),
                    OutlinedButton.icon(
                      key: const Key('color-picker'),
                      onPressed: _openPicker,
                      icon: const Icon(Icons.colorize_rounded, size: 16),
                      label: Text(s.pickColor),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(
                          color: AppColors.primary.withValues(alpha: 0.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const Key('color-clear'),
                      onPressed: _clear,
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: Text(s.clear),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: BorderSide(
                          color: AppColors.error.withValues(alpha: 0.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OtherSectionTitle(s.resultsTitle),
          ToolChoiceBar<int>(
            value: _tab,
            options: <(int, String)>[(0, s.tabFormat), (1, s.tabScheme)],
            onChanged: (value) => setState(() => _tab = value),
            keyPrefix: 'color-tab',
          ),
          const SizedBox(height: 10),
          if (_tab == 0)
            _formatPane(context, s, result)
          else
            _schemePane(context, s, result),
        ],
      ),
    );
  }
}

class _SchemeSwatch extends StatelessWidget {
  const _SchemeSwatch({
    required this.scheme,
    required this.color,
    required this.index,
    required this.upper,
    required this.strings,
    required this.onTap,
  });

  final ColorScheme scheme;
  final SchemeColor color;
  final int index;
  final bool upper;
  final ColorConvertStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = upper ? color.hex.toUpperCase() : color.hex.toLowerCase();
    final foreground = _isBrightHex(color.hex)
        ? AppColors.onSwatchDark
        : AppColors.onSwatchLight;
    final mark = color.isMain
        ? strings.mkMain
        : (color.isComplement ? strings.mkComp : '');
    final offset = color.offset == 0
        ? strings.schemeMain
        : '${color.offset > 0 ? '+' : ''}${color.offset}°';
    return SizedBox(
      width: 110,
      height: 64,
      child: Material(
        color: _parseHexColor(color.hex),
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          key: Key('color-swatch-${scheme.key}-$index'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$text$mark',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 12,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  offset,
                  style: TextStyle(
                    color: foreground.withValues(alpha: 0.85),
                    fontSize: 11,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorPickerDialog extends StatefulWidget {
  const _ColorPickerDialog({required this.initialHex, required this.strings});

  final String initialHex;
  final ColorConvertStrings strings;

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late HSVColor _hsv;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(_parseHexColor(widget.initialHex));
  }

  String get _hex =>
      hsvToHex(_hsv.hue, _hsv.saturation * 100, _hsv.value * 100);

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return AlertDialog(
      title: Text(s.pickerTitle),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: _parseHexColor(_hex),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outline),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _hex,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontFamily: 'monospace',
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              s.pickerHue,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            Slider(
              key: const Key('color-picker-h'),
              value: _hsv.hue,
              min: 0,
              max: 360,
              onChanged: (value) => setState(() => _hsv = _hsv.withHue(value)),
            ),
            Text(
              s.pickerSaturation,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            Slider(
              key: const Key('color-picker-s'),
              value: _hsv.saturation,
              min: 0,
              max: 1,
              onChanged: (value) =>
                  setState(() => _hsv = _hsv.withSaturation(value)),
            ),
            Text(
              s.pickerValue,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            Slider(
              key: const Key('color-picker-v'),
              value: _hsv.value,
              min: 0,
              max: 1,
              onChanged: (value) =>
                  setState(() => _hsv = _hsv.withValue(value)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('color-picker-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.pickerCancel),
        ),
        FilledButton(
          key: const Key('color-picker-ok'),
          onPressed: () => Navigator.of(context).pop(_hex),
          child: Text(s.pickerOk),
        ),
      ],
    );
  }
}
