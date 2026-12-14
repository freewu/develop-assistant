import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../unicode_codec.dart';
import 'unicode_lang.dart';

/// Unicode 实体页：文本与 `&#nnn;` 实体互转。
class UnicodePage extends StatelessWidget {
  const UnicodePage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kUnicodeLang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<String>(
        forward: (input, _) => encodeUnicodeEntity(input),
        backward: (input, _) => decodeUnicodeEntity(input),
      ),
    );
  }
}
