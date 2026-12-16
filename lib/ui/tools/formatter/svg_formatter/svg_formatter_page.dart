import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../formatter_strings.dart';
import '../formatter_workbench.dart';
import '../svg_format.dart';
import 'svg_formatter_lang.dart';

/// SVG 美化 / 压缩页。
class SvgFormatterPage extends StatefulWidget {
  const SvgFormatterPage({super.key});

  @override
  State<SvgFormatterPage> createState() => _SvgFormatterPageState();
}

class _SvgFormatterPageState extends State<SvgFormatterPage> {
  int _indentSize = 2;

  FormatterOutcome _optimize(String input, SvgMode mode) {
    final result = optimizeSvg(input, mode: mode, indentSize: _indentSize);
    return FormatterOutcome(
      result.data,
      note: fs.svgSize(result.beforeBytes, result.afterBytes),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = toolText(kSvgFormatterLang);
    return FormatterToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: FormatterWorkbench(
        inputHint: fs.svgInputHint,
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
            buttonKey: const Key('svg-pretty'),
            label: fs.svgPretty,
            icon: Icons.auto_fix_high_rounded,
            color: AppColors.primary,
            run: (input) => _optimize(input, SvgMode.pretty),
          ),
          FormatterAction(
            buttonKey: const Key('svg-minify'),
            label: fs.svgMinify,
            icon: Icons.compress_rounded,
            color: AppColors.secondary,
            run: (input) => _optimize(input, SvgMode.min),
          ),
        ],
      ),
    );
  }
}
