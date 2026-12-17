import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import '../net_widgets.dart';
import 'ip_subnet_calc_core.dart';
import 'ip_subnet_calc_lang.dart';
import 'ip_subnet_calc_strings.dart';

class IpSubnetCalcPage extends StatefulWidget {
  const IpSubnetCalcPage({super.key});

  @override
  State<IpSubnetCalcPage> createState() => _IpSubnetCalcPageState();
}

class _IpSubnetCalcPageState extends State<IpSubnetCalcPage> {
  final _input = TextEditingController(text: kSubnetPresets.first.input);
  final _mask = TextEditingController(text: kSubnetPresets.first.mask);

  @override
  void dispose() {
    _input.dispose();
    _mask.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ipSubnetS;
    final t = toolText(kIpSubnetCalcLang);
    final r = calcSubnet(_input.text, _mask.text);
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
                    fieldKey: const Key('ip-subnet-input'),
                    controller: _input,
                    hint: s.inputHint,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.maskLabel,
                  child: ToolField(
                    fieldKey: const Key('ip-subnet-mask-input'),
                    controller: _mask,
                    hint: s.maskHint,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final p in kSubnetPresets)
                      ActionChip(
                        label: Text(p.input),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          _input.text = p.input;
                          _mask.text = p.mask;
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
                lineKey: const Key('ip-subnet-error'),
              ),
            )
          else
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(
                    netS.results,
                    trailing: NetButton(
                      label: s.copyResult,
                      icon: Icons.copy_rounded,
                      onPressed: () => copyOtherText(
                        context,
                        formatSubnetText(r),
                        netS.copiedResult,
                      ),
                    ),
                  ),
                  _row(s.ipAddress, r.ip, 'ip'),
                  _row(s.prefix, '/${r.prefix}', 'prefix'),
                  _row(s.network, r.network, 'network'),
                  _row(s.broadcast, r.broadcast, 'broadcast'),
                  _row(s.mask, r.mask, 'mask'),
                  _row(s.wildcard, r.wildcard, 'wildcard'),
                  _row(
                    s.usableRange,
                    r.first == r.last ? '${r.first}' : '${r.first} ~ ${r.last}',
                    'range',
                  ),
                  _row(s.total, '${r.total}', 'total'),
                  _row(s.usable, '${r.usable}', 'usable'),
                  _row(s.networkClass, r.networkClass, 'class'),
                  _row(s.maskBits, r.prefixBits, 'mask-bits'),
                  _row(s.networkBits, r.networkBits, 'network-bits'),
                  _row(s.broadcastBits, r.broadcastBits, 'broadcast-bits'),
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
    valueKey: Key('ip-subnet-$key'),
    labelWidth: 116,
  );
}
