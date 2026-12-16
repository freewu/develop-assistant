import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../formatter_strings.dart';
import '../formatter_workbench.dart';
import '../html_format.dart';
import 'html_formatter_lang.dart';

/// HTML 美化 / 压缩页。
class HtmlFormatterPage extends StatefulWidget {
  const HtmlFormatterPage({super.key});

  @override
  State<HtmlFormatterPage> createState() => _HtmlFormatterPageState();
}

class _HtmlFormatterPageState extends State<HtmlFormatterPage> {
  int _indentSize = 2;

  @override
  Widget build(BuildContext context) {
    final text = toolText(kHtmlFormatterLang);
    return FormatterToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: FormatterWorkbench(
        inputHint: fs.htmlInputHint,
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
            buttonKey: const Key('html-format'),
            label: fs.htmlFormat,
            icon: Icons.auto_fix_high_rounded,
            color: AppColors.primary,
            run: (input) =>
                FormatterOutcome(formatHtml(input, indentSize: _indentSize)),
          ),
          FormatterAction(
            buttonKey: const Key('html-minify'),
            label: fs.minify,
            icon: Icons.compress_rounded,
            color: AppColors.secondary,
            run: (input) => FormatterOutcome(minifyHtml(input)),
          ),
        ],
      ),
    );
  }
}
