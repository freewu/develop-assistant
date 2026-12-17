import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../other/other_common.dart';
import '../net_strings.dart';
import '../net_widgets.dart';
import 'mask_batch_core.dart';
import 'mask_batch_lang.dart';
import 'mask_batch_strings.dart';
import '../../../widgets/result_row.dart';

class MaskBatchPage extends StatefulWidget {
  const MaskBatchPage({super.key});

  @override
  State<MaskBatchPage> createState() => _MaskBatchPageState();
}

class _MaskBatchPageState extends State<MaskBatchPage> {
  final _ctrl = TextEditingController(text: kMaskBatchSample);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _bits(String binary) {
    final buf = StringBuffer();
    for (var i = 0; i < binary.length; i += 8) {
      if (i > 0) buf.write(' ');
      buf.write(binary.substring(i, i + 8));
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final s = maskBatchS;
    final t = toolText(kMaskBatchLang);
    final r = convertMaskBatch(_ctrl.text);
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
                    fieldKey: const Key('mask-batch-input'),
                    controller: _ctrl,
                    maxLines: 8,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.summary(r.rows.length, r.valid, r.invalid),
                  key: const Key('mask-batch-summary'),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: NetTable(
              minWidth: 720,
              columns: [
                NetColumn(s.rawInput, flex: 2, mono: true),
                NetColumn(s.status, width: 70),
                NetColumn(s.prefix, width: 56),
                NetColumn(s.mask, flex: 2, mono: true),
                NetColumn(s.wildcard, flex: 2, mono: true),
                NetColumn(s.binary, flex: 3, mono: true),
              ],
              rows: [
                for (final row in r.rows)
                  [
                    row.input,
                    row.valid ? netS.valid : netS.invalid,
                    row.valid ? '/${row.prefix}' : '—',
                    row.valid ? row.subnetMask : '—',
                    row.valid ? row.wildcard : '—',
                    row.valid ? _bits(row.binary) : '—',
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
