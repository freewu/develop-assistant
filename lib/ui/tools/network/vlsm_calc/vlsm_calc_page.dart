import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import '../net_widgets.dart';
import 'vlsm_calc_core.dart';
import 'vlsm_calc_lang.dart';
import 'vlsm_calc_strings.dart';
import '../../../widgets/result_row.dart';

class VlsmCalcPage extends StatefulWidget {
  const VlsmCalcPage({super.key});

  @override
  State<VlsmCalcPage> createState() => _VlsmCalcPageState();
}

class _VlsmCalcPageState extends State<VlsmCalcPage> {
  final _base = TextEditingController(text: kVlsmSampleBase);
  final _demand = TextEditingController(text: kVlsmSample);

  @override
  void dispose() {
    _base.dispose();
    _demand.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = vlsmS;
    final t = toolText(kVlsmCalcLang);
    final parsed = parseVlsmLines(_demand.text);
    final r = allocateVlsm(_base.text, parsed.requests);
    String errorText(String code, String? detail) => switch (code) {
      'invalidCidr' => s.invalidCidr,
      'empty' => s.empty,
      'tooLarge' => '${s.tooLarge}${detail == null ? '' : ' ($detail)'}',
      'noSpace' => '${s.noSpace}${detail == null ? '' : ' ($detail)'}',
      _ => s.invalidRequest,
    };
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
                  label: s.baseLabel,
                  child: ToolField(
                    fieldKey: const Key('vlsm-base'),
                    controller: _base,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.demandLabel,
                  child: ToolField(
                    fieldKey: const Key('vlsm-demands'),
                    controller: _demand,
                    maxLines: 7,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (parsed.invalid.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  NetNotice(
                    isError: true,
                    message: '${s.invalidLines}: ${parsed.invalid.join(' | ')}',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (r.error != null)
            ToolCard(
              child: ErrorLine(
                message: errorText(r.error!, r.detail),
                lineKey: const Key('vlsm-error'),
              ),
            )
          else ...[
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OtherSectionTitle(
                    s.result,
                    trailing: NetButton(
                      label: s.copyText,
                      icon: Icons.copy_rounded,
                      onPressed: () =>
                          copyOtherText(context, vlsmToText(r), netS.copied),
                    ),
                  ),
                  Text(
                    s.summaryText(r.base, r.rows.length, r.freeCidrs.length),
                    key: const Key('vlsm-summary'),
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  NetTable(
                    minWidth: 860,
                    columns: [
                      NetColumn(s.name, flex: 2),
                      NetColumn(s.hosts, width: 84, mono: true),
                      NetColumn(s.cidr, flex: 2, mono: true),
                      NetColumn(s.mask, flex: 2, mono: true),
                      NetColumn(s.range, flex: 3, mono: true),
                      NetColumn(s.broadcast, flex: 2, mono: true),
                      NetColumn(s.usable, width: 70, mono: true),
                    ],
                    rows: [
                      for (final row in r.rows)
                        [
                          row.name,
                          '${row.requestedHosts}',
                          row.cidr,
                          row.mask,
                          '${row.first} ~ ${row.last}',
                          row.broadcast,
                          '${row.usable}',
                        ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  OtherSectionTitle(s.freeSpace),
                  NetTable(
                    minWidth: 380,
                    emptyText: s.noFree,
                    columns: [
                      NetColumn(s.cidr, flex: 2, mono: true),
                      NetColumn(s.freeTotal, width: 100, mono: true),
                    ],
                    rows: [
                      for (final f in r.freeCidrs) [f.cidr, '${f.total}'],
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
