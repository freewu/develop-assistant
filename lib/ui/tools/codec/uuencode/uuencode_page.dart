import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../uuencode_codec.dart';
import 'uuencode_lang.dart';

/// UUencode 页：每行 45 字节，行首字符是「空格 + 本行字节数」。
class UuencodePage extends StatelessWidget {
  const UuencodePage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kUuencodeLang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<String>(
        forward: (input, _) => encodeUu(input),
        backward: (input, _) => decodeUu(input),
      ),
    );
  }
}
