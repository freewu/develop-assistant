import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import '../netaddr.dart';
import 'dhcp_pool_core.dart';
import 'dhcp_pool_lang.dart';
import 'dhcp_pool_strings.dart';
import '../net_strings.dart';

class DhcpPoolPage extends StatefulWidget {
  const DhcpPoolPage({super.key});

  @override
  State<DhcpPoolPage> createState() => _DhcpPoolPageState();
}

class _DhcpPoolPageState extends State<DhcpPoolPage> {
  final _cidr = TextEditingController(text: kDhcpSampleCidr);
  final _gw = TextEditingController(text: kDhcpSampleGateway);
  final _start = TextEditingController(text: kDhcpSampleStart);
  final _end = TextEditingController(text: kDhcpSampleEnd);
  final _excl = TextEditingController(text: kDhcpSampleExcluded);

  @override
  void dispose() {
    _cidr.dispose();
    _gw.dispose();
    _start.dispose();
    _end.dispose();
    _excl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = dhcpS;
    final t = toolText(kDhcpPoolLang);
    final r = planDhcpPool(
      cidr: _cidr.text,
      gateway: _gw.text,
      start: _start.text,
      end: _end.text,
      excludedText: _excl.text,
    );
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
                  label: s.cidrLabel,
                  child: ToolField(
                    fieldKey: const Key('dhcp-cidr'),
                    controller: _cidr,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.gatewayLabel,
                  child: ToolField(
                    fieldKey: const Key('dhcp-gateway'),
                    controller: _gw,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: LabeledField(
                        label: s.startLabel,
                        child: ToolField(
                          fieldKey: const Key('dhcp-start'),
                          controller: _start,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LabeledField(
                        label: s.endLabel,
                        child: ToolField(
                          fieldKey: const Key('dhcp-end'),
                          controller: _end,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.excludedLabel,
                  child: ToolField(
                    fieldKey: const Key('dhcp-excluded'),
                    controller: _excl,
                    maxLines: 4,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(s.summary),
                ResultRow(
                  label: s.subnet,
                  value: r.cidr.isEmpty ? netS.none : r.cidr,
                  copyTooltip: netS.copy,
                  onCopy: () {
                    if (r.cidr.isNotEmpty) {
                      copyOtherText(context, r.cidr, netS.copied);
                    }
                  },
                  valueKey: const Key('dhcp-cidr-result'),
                  labelWidth: 190,
                ),
                _row(s.network, r.network, 'network'),
                _row(s.broadcast, r.broadcast, 'broadcast'),
                _row(s.subnetSize, '${r.subnetSize}', 'subnet-size'),
                _row(s.gateway, r.gateway, 'gateway'),
                _row(
                  s.poolRange,
                  r.poolSize > 0 ? '${r.poolStart} ~ ${r.poolEnd}' : netS.none,
                  'pool-range',
                ),
                _row(s.poolSize, '${r.poolSize}', 'pool-size'),
                _row(s.reservedInPool, '${r.reservedInPool}', 'reserved'),
                _row(s.usable, '${r.usable}', 'usable'),
                if (r.errors.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final e in r.errors) ErrorLine(message: s.errorText(e)),
                ],
                if (r.warnings.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final w in r.warnings)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, size: 14, color: AppColors.warning),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              s.warningText(w),
                              style: TextStyle(color: AppColors.warning, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                if (r.invalidExclusions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  NetNotice(
                    isError: true,
                    message: '${netS.invalidLines}: ${r.invalidExclusions.join(', ')}',
                  ),
                ],
                const SizedBox(height: 10),
                OtherSectionTitle(s.reservedList),
                NetTable(
                  minWidth: 560,
                  emptyText: s.noReserved,
                  columns: [
                    NetColumn(s.label, flex: 3, mono: true),
                    NetColumn(s.range, flex: 3, mono: true),
                    NetColumn(s.count, width: 70, mono: true),
                    NetColumn(s.inPool, width: 110),
                  ],
                  rows: [
                    for (final item in r.reserved)
                      [
                        item.label,
                        '${intToIpv4(item.start)} ~ ${intToIpv4(item.end)}',
                        '${item.count}',
                        !item.valid
                            ? s.invalid
                            : item.inPool
                            ? s.inPool
                            : s.outside,
                      ],
                  ],
                ),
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
    valueKey: Key('dhcp-$key'),
    labelWidth: 190,
  );
}
