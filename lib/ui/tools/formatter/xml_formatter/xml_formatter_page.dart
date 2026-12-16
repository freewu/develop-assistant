import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../formatter_strings.dart';
import '../formatter_workbench.dart';
import '../xml_format.dart';
import 'xml_formatter_lang.dart';

/// XML 美化 / 压缩页。
class XmlFormatterPage extends StatefulWidget {
  const XmlFormatterPage({super.key});

  @override
  State<XmlFormatterPage> createState() => _XmlFormatterPageState();
}

class _XmlFormatterPageState extends State<XmlFormatterPage> {
  int _indentSize = 2;

  @override
  Widget build(BuildContext context) {
    final text = toolText(kXmlFormatterLang);
    return FormatterToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: FormatterWorkbench(
        inputHint: fs.xmlInputHint,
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
            buttonKey: const Key('xml-format'),
            label: fs.xmlFormat,
            icon: Icons.auto_fix_high_rounded,
            color: AppColors.primary,
            run: (input) =>
                FormatterOutcome(formatXml(input, indentSize: _indentSize)),
          ),
          FormatterAction(
            buttonKey: const Key('xml-minify'),
            label: fs.xmlMinify,
            icon: Icons.compress_rounded,
            color: AppColors.secondary,
            run: (input) => FormatterOutcome(minifyXml(input)),
          ),
        ],
      ),
    );
  }
}
