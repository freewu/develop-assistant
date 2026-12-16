import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../formatter_strings.dart';
import '../formatter_workbench.dart';
import '../js_format.dart';
import '../js_obfuscate.dart';
import 'js_formatter_lang.dart';

/// JavaScript 美化 / 压缩 / 混淆 / 还原页。
class JsFormatterPage extends StatefulWidget {
  const JsFormatterPage({super.key});

  @override
  State<JsFormatterPage> createState() => _JsFormatterPageState();
}

class _JsFormatterPageState extends State<JsFormatterPage> {
  String _indent = '  ';
  bool _keepBlankLines = true;
  bool _removeComments = true;
  bool _oneLine = true;
  JsObfuscateMode _obfMode = JsObfuscateMode.pack;

  String _indentLabel(String value) => switch (value) {
    '\t' => fs.tab,
    '    ' => fs.fourSpaces,
    _ => fs.twoSpaces,
  };

  String _modeLabel(JsObfuscateMode mode) => switch (mode) {
    JsObfuscateMode.pack => fs.jsPackMode,
    JsObfuscateMode.escape => fs.jsEscapeMode,
    JsObfuscateMode.unicode => fs.jsUnicodeMode,
  };

  String _sigNote(String input, String output) =>
      jsSignature(input) == jsSignature(output)
      ? fs.jsSignatureOk
      : fs.jsSignatureWarn;

  String _kindLabel(JsObfKind kind) => switch (kind) {
    JsObfKind.packer => fs.jsKindPacker,
    JsObfKind.classicPacker => fs.jsKindClassicPacker,
    JsObfKind.evalWrap => fs.jsKindEval,
    JsObfKind.escape => fs.jsKindEscape,
  };

  @override
  Widget build(BuildContext context) {
    final text = toolText(kJsFormatterLang);
    return FormatterToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: FormatterWorkbench(
        inputHint: fs.jsInputHint,
        outputHint: fs.outputHint,
        options: Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            FormatterOption<String>(
              label: fs.indent,
              value: _indent,
              values: const ['  ', '    ', '\t'],
              labelOf: _indentLabel,
              onChanged: (value) => setState(() => _indent = value),
              width: 130,
            ),
            FormatterOption<JsObfuscateMode>(
              label: fs.jsObfuscateMode,
              value: _obfMode,
              values: JsObfuscateMode.values,
              labelOf: _modeLabel,
              onChanged: (value) => setState(() => _obfMode = value),
              width: 200,
            ),
            FormatterToggle(
              label: fs.keepBlankLines,
              value: _keepBlankLines,
              onChanged: (value) => setState(() => _keepBlankLines = value),
            ),
            FormatterToggle(
              label: fs.removeComments,
              value: _removeComments,
              onChanged: (value) => setState(() => _removeComments = value),
            ),
            FormatterToggle(
              label: fs.singleLine,
              value: _oneLine,
              onChanged: (value) => setState(() => _oneLine = value),
            ),
          ],
        ),
        actions: [
          FormatterAction(
            buttonKey: const Key('js-beautify'),
            label: fs.jsBeautify,
            icon: Icons.auto_fix_high_rounded,
            color: AppColors.primary,
            run: (input) {
              final out = beautifyJs(
                input,
                indent: _indent,
                blankLines: _keepBlankLines,
              );
              return FormatterOutcome(out, note: _sigNote(input, out));
            },
          ),
          FormatterAction(
            buttonKey: const Key('js-minify'),
            label: fs.jsMinify,
            icon: Icons.compress_rounded,
            color: AppColors.secondary,
            run: (input) {
              final out = minifyJs(
                input,
                removeComments: _removeComments,
                oneLine: _oneLine,
              );
              return FormatterOutcome(
                out,
                note: '${_sigNote(input, out)} · ${fs.jsChars(out.length)}',
              );
            },
          ),
          FormatterAction(
            buttonKey: const Key('js-obfuscate'),
            label: fs.jsObfuscate,
            icon: Icons.lock_outline_rounded,
            color: AppColors.violet,
            run: (input) {
              final result = obfuscateJs(input, mode: _obfMode);
              return FormatterOutcome(
                result.data,
                note:
                    '${result.signatureOk ? fs.jsSignatureOk : fs.jsSignatureWarn}'
                    ' · ${fs.jsChars(result.data.length)}',
              );
            },
          ),
          FormatterAction(
            buttonKey: const Key('js-deobfuscate'),
            label: fs.jsDeobfuscate,
            icon: Icons.lock_open_rounded,
            color: AppColors.orange,
            run: (input) {
              final result = deobfuscateJs(input);
              final note = result.changed
                  ? fs.jsRestored(
                      result.layers,
                      result.kinds.map(_kindLabel).join(', '),
                    )
                  : fs.jsNoObfuscation;
              return FormatterOutcome(result.data, note: note);
            },
          ),
        ],
      ),
    );
  }
}
