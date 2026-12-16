import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../formatter_strings.dart';
import '../formatter_workbench.dart';
import '../json5_codec.dart';
import 'json5_formatter_lang.dart';

/// JSON5 美化 / 压缩页。
class Json5FormatterPage extends StatefulWidget {
  const Json5FormatterPage({super.key});

  @override
  State<Json5FormatterPage> createState() => _Json5FormatterPageState();
}

class _Json5FormatterPageState extends State<Json5FormatterPage> {
  int _indentSize = 2;

  @override
  Widget build(BuildContext context) {
    final text = toolText(kJson5FormatterLang);
    return FormatterToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: FormatterWorkbench(
        inputHint: fs.json5InputHint,
        outputHint: fs.outputHint,
        options: Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            FormatterOption<int>(
              label: fs.indent,
              value: _indentSize,
              values: const [2, 4],
              labelOf: (value) => value == 2 ? fs.twoSpaces : fs.fourSpaces,
              onChanged: (value) => setState(() => _indentSize = value),
            ),
          ],
        ),
        actions: [
          FormatterAction(
            buttonKey: const Key('json5-pretty'),
            label: fs.format,
            icon: Icons.auto_fix_high_rounded,
            color: AppColors.primary,
            run: (input) =>
                FormatterOutcome(j5Pretty(input, indentSize: _indentSize)),
          ),
          FormatterAction(
            buttonKey: const Key('json5-compact'),
            label: fs.jsonCompact,
            icon: Icons.compress_rounded,
            color: AppColors.secondary,
            run: (input) => FormatterOutcome(j5Compact(input)),
          ),
        ],
      ),
    );
  }
}
