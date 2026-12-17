import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_widgets.dart';
import 'packet_header_core.dart';
import 'packet_header_lang.dart';
import 'packet_header_strings.dart';
import '../../../widgets/result_row.dart';
import '../net_strings.dart';

enum _PacketKind { ipv4, tcp, udp }

class PacketHeaderPage extends StatefulWidget {
  const PacketHeaderPage({super.key});

  @override
  State<PacketHeaderPage> createState() => _PacketHeaderPageState();
}

class _PacketHeaderPageState extends State<PacketHeaderPage> {
  _PacketKind _kind = _PacketKind.ipv4;
  final _srcIp = TextEditingController(text: kPacketSampleSrcIp);
  final _dstIp = TextEditingController(text: kPacketSampleDstIp);
  final _srcPort = TextEditingController(text: '50000');
  final _dstPort = TextEditingController(text: '80');
  final _protocol = TextEditingController(text: '6');
  final _payload = TextEditingController(text: kPacketSamplePayload);
  final Set<String> _flags = {'ACK'};

  @override
  void dispose() {
    _srcIp.dispose();
    _dstIp.dispose();
    _srcPort.dispose();
    _dstPort.dispose();
    _protocol.dispose();
    _payload.dispose();
    super.dispose();
  }

  HeaderBuildResult _build() {
    final payloadBytes = utf8.encode(_payload.text);
    switch (_kind) {
      case _PacketKind.ipv4:
        return buildIpv4Header(
          src: _srcIp.text,
          dst: _dstIp.text,
          protocol: int.tryParse(_protocol.text.trim()) ?? 6,
          payloadLength: payloadBytes.length,
        );
      case _PacketKind.tcp:
        return buildTcpHeader(
          srcIp: _srcIp.text,
          dstIp: _dstIp.text,
          srcPort: int.tryParse(_srcPort.text.trim()),
          dstPort: int.tryParse(_dstPort.text.trim()),
          flags: kTcpFlagOrder.where(_flags.contains).toList(),
          payload: payloadBytes,
        );
      case _PacketKind.udp:
        return buildUdpHeader(
          srcIp: _srcIp.text,
          dstIp: _dstIp.text,
          srcPort: int.tryParse(_srcPort.text.trim()),
          dstPort: int.tryParse(_dstPort.text.trim()),
          payload: payloadBytes,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = pktS;
    final t = toolText(kPacketHeaderLang);
    final r = _build();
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
                  label: s.typeLabel,
                  child: Wrap(
                    spacing: 6,
                    children: [
                      ChoiceChip(
                        label: Text(s.typeIpv4),
                        selected: _kind == _PacketKind.ipv4,
                        onSelected: (_) => setState(() => _kind = _PacketKind.ipv4),
                      ),
                      ChoiceChip(
                        label: Text(s.typeTcp),
                        selected: _kind == _PacketKind.tcp,
                        onSelected: (_) => setState(() => _kind = _PacketKind.tcp),
                      ),
                      ChoiceChip(
                        label: Text(s.typeUdp),
                        selected: _kind == _PacketKind.udp,
                        onSelected: (_) => setState(() => _kind = _PacketKind.udp),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.srcIpLabel,
                  child: ToolField(
                    fieldKey: const Key('packet-src-ip'),
                    controller: _srcIp,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.dstIpLabel,
                  child: ToolField(
                    fieldKey: const Key('packet-dst-ip'),
                    controller: _dstIp,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                if (_kind == _PacketKind.ipv4)
                  LabeledField(
                    label: s.protocolLabel,
                    child: ToolField(
                      fieldKey: const Key('packet-protocol'),
                      controller: _protocol,
                      onChanged: (_) => setState(() {}),
                    ),
                  )
                else ...[
                  LabeledField(
                    label: s.srcPortLabel,
                    child: ToolField(
                      fieldKey: const Key('packet-src-port'),
                      controller: _srcPort,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: s.dstPortLabel,
                    child: ToolField(
                      fieldKey: const Key('packet-dst-port'),
                      controller: _dstPort,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                LabeledField(
                  label: s.payloadLabel,
                  child: ToolField(
                    fieldKey: const Key('packet-payload'),
                    controller: _payload,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (_kind == _PacketKind.tcp) ...[
                  const SizedBox(height: 10),
                  LabeledField(
                    label: s.flagsLabel,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final f in kTcpFlagOrder)
                          FilterChip(
                            label: Text(f),
                            visualDensity: VisualDensity.compact,
                            selected: _flags.contains(f),
                            onSelected: (v) => setState(() {
                              if (v) {
                                _flags.add(f);
                              } else {
                                _flags.remove(f);
                              }
                            }),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (r.error != null)
            ToolCard(
              child: ErrorLine(
                message: switch (r.error!) {
                  'invalidIp' => s.invalidIp,
                  'invalidPort' => s.invalidPort,
                  'tooLong' => s.tooLong,
                  _ => r.error!,
                },
                lineKey: const Key('packet-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(
                    s.hex,
                    trailing: NetButton(
                      label: s.hexCopy,
                      icon: Icons.copy_rounded,
                      onPressed: () => copyOtherText(context, r.hex, netS.copied),
                    ),
                  ),
                  SelectableText(
                    r.hex,
                    key: const Key('packet-hex'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${s.checksum}: ${r.checksumHex}    ${s.totalLength}: ${r.totalLength}',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(s.fields),
                  NetTable(
                    minWidth: 680,
                    columns: [
                      NetColumn(s.fieldName, flex: 2),
                      NetColumn(s.bits, width: 56, mono: true),
                      NetColumn(s.value, flex: 2, mono: true),
                      NetColumn(s.description, flex: 3),
                    ],
                    rows: [
                      for (final f in r.fields)
                        [
                          f.name,
                          '${f.bits}',
                          f.value,
                          f.description,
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
}
