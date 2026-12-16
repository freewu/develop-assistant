import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../other_common.dart';
import 'color_core.dart';
import 'color_data.dart';
import 'color_lang.dart';
import 'color_strings.dart';

class CssColorsPage extends StatefulWidget {
  const CssColorsPage({super.key});

  @override
  State<CssColorsPage> createState() => _CssColorsPageState();
}

class _CssColorsPageState extends State<CssColorsPage> {
  final _searchCtrl = TextEditingController();
  String _paletteKey = 'chinese-traditional';
  ColorType _type = ColorType.hex1;
  double _opacity = 9;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  ColorPalette get _palette =>
      kColorPalettes.firstWhere((p) => p.key == _paletteKey);

  List<ColorItem> _filtered(ColorPalette palette) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final items = palette.items.where((it) => it.code.isNotEmpty);
    if (q.isEmpty) return items.toList(growable: false);
    return items
        .where(
          (it) =>
              it.label.toLowerCase().contains(q) ||
              it.code.toLowerCase().contains(q) ||
              it.info.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  void _copyItem(ColorItem item) {
    final s = colorsS;
    final text = formatColorValue(
      item.code,
      item.label,
      _type,
      opacity: _opacity.round(),
    );
    copyOtherText(context, text, s.copied);
  }

  @override
  Widget build(BuildContext context) {
    final s = colorsS;
    final t = toolText(kCssColorsLang);
    final palette = _palette;
    final filtered = _filtered(palette);
    final total = palette.items.where((it) => it.code.isNotEmpty).length;
    final opacityEnabled = isOpacityType(_type);
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OtherBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    SizedBox(
                      width: 250,
                      child: LabeledField(
                        label: s.paletteLabel,
                        child: ToolDropdown<String>(
                          key: const Key('color-palette'),
                          value: _paletteKey,
                          width: 250,
                          options: [
                            for (final p in kColorPalettes)
                              (s.paletteName(p.key), p.key),
                          ],
                          onChanged: (v) => setState(() => _paletteKey = v),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 280,
                      child: LabeledField(
                        label: s.searchLabel,
                        child: ToolField(
                          fieldKey: const Key('color-search'),
                          controller: _searchCtrl,
                          hint: s.searchHint,
                          monospace: false,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  s.typeLabel,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final type in kColorTypes)
                      ChoiceChip(
                        key: Key('color-type-${type.name}'),
                        label: Text(
                          type == ColorType.text
                              ? s.textName
                              : colorTypeLabel(type),
                        ),
                        selected: _type == type,
                        onSelected: (_) => setState(() => _type = type),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      s.opacityLabel,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 220,
                      child: Slider(
                        key: const Key('color-opacity'),
                        value: _opacity,
                        min: 0,
                        max: 10,
                        divisions: 10,
                        activeColor: opacityEnabled
                            ? AppColors.primary
                            : AppColors.outline,
                        onChanged: opacityEnabled
                            ? (v) => setState(() => _opacity = v)
                            : null,
                      ),
                    ),
                    Text(
                      (_opacity / 10).toStringAsFixed(1),
                      key: const Key('color-opacity-value'),
                      style: TextStyle(
                        color: opacityEnabled
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  s.shownCount(filtered.length, total),
                  key: const Key('color-count'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: filtered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Text(
                      s.searchEmpty,
                      key: const Key('color-empty'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final cols = w >= 980
                          ? 6
                          : w >= 780
                          ? 5
                          : w >= 580
                          ? 4
                          : w >= 380
                          ? 3
                          : 2;
                      return SizedBox(
                        height: 560,
                        child: GridView.builder(
                          key: const Key('color-grid'),
                          padding: EdgeInsets.zero,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                childAspectRatio: 1.75,
                              ),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) => _swatch(filtered[i]),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _swatch(ColorItem item) {
    final bg = _fl(item.code);
    final fg = _fl(calcReadableTextColor(item.code));
    final showCode = _type != ColorType.text;
    final code = formatColorValue(
      item.code,
      item.label,
      _type,
      opacity: _opacity.round(),
    );
    return Tooltip(
      message: item.info.isEmpty ? item.label : '${item.label}\n${item.info}',
      waitDuration: const Duration(milliseconds: 400),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _copyItem(item),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.label.isEmpty ? code : item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: fg,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (showCode) ...[
                  const SizedBox(height: 2),
                  Text(
                    code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: fg.withValues(alpha: 0.86),
                      fontSize: 10.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _fl(String hex) {
    final h = normalizeHex(hex);
    return Color(0xFF000000 | int.parse(h, radix: 16));
  }
}
