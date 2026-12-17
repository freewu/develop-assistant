import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import '../net_widgets.dart';
import 'ipv6_subnet_core.dart';
import 'ipv6_subnet_lang.dart';
import 'ipv6_subnet_strings.dart';

class Ipv6SubnetPage extends StatefulWidget {
  const Ipv6SubnetPage({super.key});

  @override
  State<Ipv6SubnetPage> createState() => _Ipv6SubnetPageState();
}

class _Ipv6SubnetPageState extends State<Ipv6SubnetPage> {
  final _input = TextEditingController(text: kIpv6Samples.first);
  final _target = TextEditingController(text: '48');

  @override
  void dispose() {
    _input.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ipv6S;
    final t = toolText(kIpv6SubnetLang);
    final target = _target.text.trim().isEmpty
        ? null
        : int.tryParse(_target.text.trim());
    final invalidTarget = _target.text.trim().isNotEmpty && target == null;
    final r = calcIpv6Subnet(_input.text, invalidTarget ? 0 : target);
    final errorCode = invalidTarget ? 'invalidTarget' : r.error;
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
                    fieldKey: const Key('ipv6-subnet-input'),
                    controller: _input,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.targetLabel,
                  child: ToolField(
                    fieldKey: const Key('ipv6-subnet-target'),
                    controller: _target,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final sample in kIpv6Samples)
                      ActionChip(
                        label: Text(sample),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          _input.text = sample;
                          setState(() {});
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (errorCode != null)
            ToolCard(
              child: ErrorLine(
                message: switch (errorCode) {
                  'invalidTarget' => s.invalidTarget,
                  'targetTooSmall' => s.targetTooSmall,
                  _ => s.invalidInput,
                },
                lineKey: const Key('ipv6-subnet-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(netS.results),
                  _row(s.compressed, r.compressed, 'compressed'),
                  _row(s.full, r.full, 'full'),
                  _row(s.networkCidr, r.networkCidr, 'network-cidr'),
                  _row(s.network, r.networkCompressed, 'network'),
                  _row(s.prefix, '/${r.prefix}', 'prefix'),
                  _row(s.targetPrefix, '/${r.targetPrefix}', 'target-prefix'),
                  _row(s.subnetCount, r.subnetCount, 'subnet-count'),
                  _row(s.totalAddresses, r.totalAddresses, 'total-addresses'),
                  _row(s.range, '${r.rangeStart} ~ ${r.rangeEnd}', 'range'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(
                    s.subnetList,
                    trailing: r.truncated
                        ? Text(
                            s.truncated
                                .replaceAll('{n}', '${r.subnets.length}')
                                .replaceAll('{total}', r.subnetCount),
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          )
                        : null,
                  ),
                  NetTable(
                    minWidth: 640,
                    columns: [
                      NetColumn(s.index, width: 40, mono: true),
                      NetColumn(s.cidr, flex: 2, mono: true),
                      NetColumn(s.full, flex: 3, mono: true),
                    ],
                    rows: [
                      for (final row in r.subnets)
                        ['${row.index}', row.cidr, row.full],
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
    copyTooltip: netS.copy,
    onCopy: () => copyOtherText(context, value, netS.copied),
    valueKey: Key('ipv6-subnet-$key'),
    labelWidth: 120,
  );
}
