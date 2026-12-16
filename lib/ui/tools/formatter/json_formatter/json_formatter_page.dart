import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../formatter_strings.dart';
import '../formatter_workbench.dart';
import '../json_format.dart';
import 'json_formatter_lang.dart';

/// JSON 美化 / 压缩页。
class JsonFormatterPage extends StatefulWidget {
  const JsonFormatterPage({super.key});

  @override
  State<JsonFormatterPage> createState() => _JsonFormatterPageState();
}

class _JsonFormatterPageState extends State<JsonFormatterPage> {
  int _indentSize = 2;

  @override
  Widget build(BuildContext context) {
    final text = toolText(kJsonFormatterLang);
    return FormatterToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: FormatterWorkbench(
        inputHint: fs.jsonInputHint,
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
            buttonKey: const Key('json-pretty'),
            label: fs.format,
            icon: Icons.auto_fix_high_rounded,
            color: AppColors.primary,
            run: (input) =>
                FormatterOutcome(jsonPretty(input, indentSize: _indentSize)),
          ),
          FormatterAction(
            buttonKey: const Key('json-compact'),
            label: fs.jsonCompact,
            icon: Icons.compress_rounded,
            color: AppColors.secondary,
            run: (input) => FormatterOutcome(jsonCompact(input)),
          ),
        ],
      ),
    );
  }
}
