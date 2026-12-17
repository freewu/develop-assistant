import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import 'wildcard_mask_core.dart';
import 'wildcard_mask_lang.dart';
import 'wildcard_mask_strings.dart';

class WildcardMaskPage extends StatefulWidget {
  const WildcardMaskPage({super.key});

  @override
  State<WildcardMaskPage> createState() => _WildcardMaskPageState();
}

class _WildcardMaskPageState extends State<WildcardMaskPage> {
  final _ctrl = TextEditingController(text: '/24');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = wildcardS;
    final t = toolText(kWildcardMaskLang);
    final r = convertMaskInput(_ctrl.text);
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
                    fieldKey: const Key('wildcard-mask-input'),
                    controller: _ctrl,
                    hint: s.hint,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  netS.presets,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final p in kMaskPresets)
                      ActionChip(
                        label: Text(p),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          _ctrl.text = p;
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
                lineKey: const Key('wildcard-mask-error'),
              ),
            )
          else
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(netS.results),
                  _row(
                    s.kind,
                    switch (r.kind) {
                      MaskInputKind.prefix => s.kindPrefix,
                      MaskInputKind.mask => s.kindMask,
                      MaskInputKind.wildcard => s.kindWildcard,
                    },
                    'kind',
                  ),
                  _row(s.prefix, '/${r.prefix}', 'prefix'),
                  _row(s.mask, r.subnetMask, 'mask'),
                  _row(s.wildcard, r.wildcard, 'wildcard'),
                  _row(s.maskBinary, r.binary, 'mask-binary'),
                  _row(s.wildcardBinary, r.wildcardBinary, 'wildcard-binary'),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, String key) => ResultRow(
    label: label,
    value: value,
    copyTooltip: netS.copy,
    onCopy: () => copyOtherText(context, value, netS.copied),
    valueKey: Key('wildcard-mask-$key'),
    labelWidth: 116,
  );
}
