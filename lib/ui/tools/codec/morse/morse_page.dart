import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../morse_codec.dart';
import 'morse_lang.dart';

/// 摩斯电码页：字母、数字与常用标点编解码。
class MorsePage extends StatelessWidget {
  const MorsePage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kMorseLang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<String>(
        forward: (input, _) => encodeMorse(input),
        backward: (input, _) => decodeMorse(input),
        inputHint: 'SOS / 73',
        outputHint: '... --- ... / --... ...--',
      ),
    );
  }
}
