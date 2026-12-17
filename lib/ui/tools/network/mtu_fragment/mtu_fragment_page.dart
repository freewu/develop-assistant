import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import '../net_widgets.dart';
import 'mtu_fragment_core.dart';
import 'mtu_fragment_lang.dart';
import 'mtu_fragment_strings.dart';

class MtuFragmentPage extends StatefulWidget {
  const MtuFragmentPage({super.key});

  @override
  State<MtuFragmentPage> createState() => _MtuFragmentPageState();
}

class _MtuFragmentPageState extends State<MtuFragmentPage> {
  final _packet = TextEditingController(text: '3000');
  final _mtu = TextEditingController(text: '1500');
  bool _df = false;

  @override
  void dispose() {
    _packet.dispose();
    _mtu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = mtuS;
    final t = toolText(kMtuFragmentLang);
    final packetSize = int.tryParse(_packet.text.trim());
    final mtu = int.tryParse(_mtu.text.trim());
    final r = packetSize == null || mtu == null
        ? fragmentPacket(0, 0, _df)
        : fragmentPacket(packetSize, mtu, _df);
    final invalidInput = packetSize == null || mtu == null;
    final error = invalidInput ? 'invalidPacket' : r.error;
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
                  label: s.packetLabel,
                  child: ToolField(
                    fieldKey: const Key('mtu-packet-size'),
                    controller: _packet,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.mtuLabel,
                  child: ToolField(
                    fieldKey: const Key('mtu-value'),
                    controller: _mtu,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final preset in kMtuPresets)
                      ActionChip(
                        label: Text('$preset'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          _mtu.text = '$preset';
                          setState(() {});
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(s.dfLabel, style: TextStyle(fontSize: 13)),
                    value: _df,
                    onChanged: (v) => setState(() => _df = v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (error != null)
            ToolCard(
              child: ErrorLine(
                message: error == 'invalidMtu'
                    ? s.invalidMtu
                    : s.invalidPacket.replaceAll('{min}', '${kIpv4HeaderSize + 1}'),
                lineKey: const Key('mtu-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(s.result),
                  _row(s.headerSize, '${r.headerSize}', 'header-size'),
                  _row(s.payloadSize, '${r.payloadSize}', 'payload-size'),
                  _row(s.maxPayload, '${r.maxPayloadPerFragment}', 'max-payload'),
                  _row(s.fragmented, r.fragmented ? s.yes : s.no, 'fragmented'),
                  _row(s.dropped, r.dropped ? s.yes : s.no, 'dropped'),
                  if (r.icmpMessage != null) ...[
                    const SizedBox(height: 4),
                    ErrorLine(
                      message: '${s.icmp}: ${r.icmpMessage}',
                      lineKey: const Key('mtu-icmp'),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(s.fragments),
                  NetTable(
                    minWidth: 640,
                    columns: [
                      NetColumn(s.index, width: 40, mono: true),
                      NetColumn(s.offsetUnits, width: 150, mono: true),
                      NetColumn(s.offsetBytes, width: 96, mono: true),
                      NetColumn(s.payloadSize, width: 84, mono: true),
                      NetColumn(s.totalLength, width: 84, mono: true),
                      NetColumn(s.mf, width: 44, mono: true),
                      NetColumn(s.payloadRange, flex: 2, mono: true),
                    ],
                    rows: [
                      for (final f in r.fragments)
                        [
                          '${f.index}',
                          '${f.offsetUnits}',
                          '${f.offsetBytes}',
                          '${f.payloadSize}',
                          '${f.totalLength}',
                          f.mf ? '1' : '0',
                          '${f.rangeStart} ~ ${f.rangeEnd}',
                        ],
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
    valueKey: Key('mtu-$key'),
    labelWidth: 150,
  );
}
