import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import 'cidr_calc.dart';
import 'cidr_calc_lang.dart';
import 'cidr_calc_strings.dart';

class CidrCalcPage extends StatefulWidget {
  const CidrCalcPage({super.key});

  @override
  State<CidrCalcPage> createState() => _CidrCalcPageState();
}

class _CidrCalcPageState extends State<CidrCalcPage> {
  final _ctrl = TextEditingController(text: '192.168.1.0/24');
  CidrResult? _result;

  @override
  void initState() {
    super.initState();
    _result = calcCidr(_ctrl.text);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _update(String value) => setState(() => _result = calcCidr(value));

  @override
  Widget build(BuildContext context) {
    final s = cidrS;
    final t = toolText(kCidrCalcLang);
    final r = _result;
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
                    fieldKey: const Key('cidr-input'),
                    controller: _ctrl,
                    hint: s.hint,
                    onChanged: _update,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  s.presets,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < kCidrPresets.length; i++)
                      ActionChip(
                        key: Key('cidr-preset-$i'),
                        label: Text(s.presetName(kCidrPresets[i].label)),
                        onPressed: () {
                          _ctrl.text = kCidrPresets[i].cidr;
                          _update(kCidrPresets[i].cidr);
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
                lineKey: const Key('cidr-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(s.results),
                  _row(s.address, r.ip, 'ip'),
                  _row(s.prefix, '/${r.prefix}', 'prefix'),
                  _row(s.mask, r.mask, 'mask'),
                  _row(s.wildcard, r.wildcard, 'wildcard'),
                  _row(s.network, r.network, 'network'),
                  _row(s.broadcast, r.broadcast, 'broadcast'),
                  _row(s.totalHosts, '${r.totalHosts}', 'total'),
                  _row(s.usableHosts, '${r.usableHosts}', 'usable'),
                  _row(s.firstHost, r.firstHost ?? s.none, 'first'),
                  _row(s.lastHost, r.lastHost ?? s.none, 'last'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(s.nature),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final code in r.nature)
                        Chip(
                          label: Text(s.natureText(code)),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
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
    copyTooltip: cidrS.copied,
    onCopy: () => copyOtherText(context, value, cidrS.copied),
    valueKey: Key('cidr-$key'),
    labelWidth: 112,
  );
}
