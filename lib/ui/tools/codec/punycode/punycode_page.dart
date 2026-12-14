import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../punycode_codec.dart';
import 'punycode_lang.dart';

/// Punycode 页：中文（IDN）域名与 `xn--` 编码互转。
class PunycodePage extends StatelessWidget {
  const PunycodePage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kPunycodeLang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<String>(
        forward: (input, _) => encodePunycode(input),
        backward: (input, _) => decodePunycode(input),
        inputHint: '中文.中国',
        outputHint: 'xn--fiq228c.xn--fiqs8s',
      ),
    );
  }
}
