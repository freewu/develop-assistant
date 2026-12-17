import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import 'mask_numberline_core.dart';
import 'mask_numberline_lang.dart';
import 'mask_numberline_strings.dart';

class MaskNumberlinePage extends StatefulWidget {
  const MaskNumberlinePage({super.key});

  @override
  State<MaskNumberlinePage> createState() => _MaskNumberlinePageState();
}

class _MaskNumberlinePageState extends State<MaskNumberlinePage> {
  final _ip = TextEditingController(text: '192.168.1.10');
  final _prefix = TextEditingController(text: '24');

  @override
  void dispose() {
    _ip.dispose();
    _prefix.dispose();
    super.dispose();
  }

  int? get _parsedPrefix {
    final p = int.tryParse(_prefix.text.trim());
    return p != null && p >= 0 && p <= 32 ? p : null;
  }

  @override
  Widget build(BuildContext context) {
    final s = maskNumberlineS;
    final t = toolText(kMaskNumberlineLang);
    final prefix = _parsedPrefix;
    final r = prefix == null ? null : calcNumberline(_ip.text, prefix);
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
                LabeledField(
                  label: s.ipLabel,
                  child: ToolField(
                    fieldKey: const Key('mask-numberline-ip'),
                    controller: _ip,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.prefixLabel,
                  child: ToolField(
                    fieldKey: const Key('mask-numberline-prefix'),
                    controller: _prefix,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final p in kNumberlinePrefixes)
                      ActionChip(
                        label: Text('/$p'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          _prefix.text = '$p';
                          setState(() {});
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (r == null)
            ToolCard(
              child: ErrorLine(
                message: s.invalid,
                lineKey: const Key('mask-numberline-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(s.numberline),
                  SizedBox(
                    height: 48,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: Row(
                                children: [
                                  for (final seg in r.segments)
                                    Expanded(
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 1),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: seg.isCurrent ? AppColors.primary : AppColors.surfaceHigher,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: AppColors.outline),
                                        ),
                                        child: Text(
                                          '${seg.start} ~ ${seg.end}',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontFamily: 'monospace',
                                            color: seg.isCurrent ? AppColors.onPrimary : AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Positioned(
                              left: (r.ipPositionPercent / 100 * w - 1).clamp(0, w - 2),
                              top: -2,
                              bottom: -2,
                              child: Container(
                                width: 2,
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${r.parentStart} ~ ${r.parentEnd}',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontFamily: 'monospace'),
                        ),
                      ),
                      Text(
                        '${s.ipPosition}: ${r.ip} (${r.ipPositionPercent.toStringAsFixed(1)}%)',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.tip,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(netS.results),
                  _row(s.currentSubnet, '${r.network}/${r.prefix}', 'current'),
                  _row(s.subnetRange, '${r.network} ~ ${r.broadcast}', 'range'),
                  _row(s.mask, '${r.mask} / ${maskBitStrip(r.prefix)}', 'mask'),
                  _row(s.parent, '${r.parentStart} ~ ${r.parentEnd} (/${r.parentPrefix})', 'parent'),
                  _row(s.blockSize, '${r.blockSize}', 'block-size'),
                  _row(s.ones, '${r.prefix}', 'ones'),
                  _row(s.cutBit, r.cutBitPosition == null ? netS.none : '${r.cutBitPosition}', 'cut-bit'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value, String key) => ResultRow(
    label: label,
    value: value,
    copyTooltip: netS.copy,
    onCopy: () => copyOtherText(context, value, netS.copied),
    valueKey: Key('mask-numberline-$key'),
    labelWidth: 112,
  );
}
