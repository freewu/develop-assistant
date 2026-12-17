import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import 'mask_binary_core.dart';
import 'mask_binary_lang.dart';
import 'mask_binary_strings.dart';

class MaskBinaryPage extends StatefulWidget {
  const MaskBinaryPage({super.key});

  @override
  State<MaskBinaryPage> createState() => _MaskBinaryPageState();
}

class _MaskBinaryPageState extends State<MaskBinaryPage> {
  final _ctrl = TextEditingController(text: '192.168.1.0/24');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _setPrefix(MaskBinaryResult r, int prefix) {
    _ctrl.text = '${r.ip}/$prefix';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = maskBinaryS;
    final t = toolText(kMaskBinaryLang);
    final r = buildMaskBinary(_ctrl.text);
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
                  label: s.inputLabel,
                  child: ToolField(
                    fieldKey: const Key('mask-binary-input'),
                    controller: _ctrl,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.clickHint,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (r == null)
            ToolCard(
              child: ErrorLine(
                message: s.invalid,
                lineKey: const Key('mask-binary-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.grid_view_rounded, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(s.networkBits, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                      const SizedBox(width: 12),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: AppColors.surfaceHigher, borderRadius: BorderRadius.circular(2), border: Border.all(color: AppColors.outline)),
                      ),
                      const SizedBox(width: 4),
                      Text(s.hostBits, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 3,
                    runSpacing: 4,
                    children: [
                      for (final bit in r.bits)
                        Tooltip(
                          message: s.bitTip(bit.position, prefixForBit(bit.index)),
                          child: InkWell(
                            key: Key('mask-binary-bit-${bit.index}'),
                            borderRadius: BorderRadius.circular(4),
                            onTap: () => _setPrefix(r, prefixForBit(bit.index)),
                            child: Container(
                              width: 20,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: bit.isNetwork ? AppColors.primary : AppColors.surfaceHigher,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.outline, width: 0.5),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    bit.maskBit,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.w700,
                                      color: bit.isNetwork ? AppColors.onPrimary : AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    bit.ipBit,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontFamily: 'monospace',
                                      color: bit.isNetwork ? AppColors.onPrimary : AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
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
                  OtherSectionTitle(netS.results),
                  _row(s.prefix, '/${r.prefix}', 'prefix'),
                  _row(s.network, r.network, 'network'),
                  _row(s.broadcast, r.broadcast, 'broadcast'),
                  _row(s.mask, r.mask, 'mask'),
                  _row(s.wildcard, r.wildcard, 'wildcard'),
                  _row(s.ipBinary, r.ipBinary, 'ip-binary'),
                  _row(s.maskBinary, r.maskBinary, 'mask-binary'),
                  _row(s.networkBinary, r.networkBinary, 'network-binary'),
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
    valueKey: Key('mask-binary-$key'),
    labelWidth: 112,
  );
}
