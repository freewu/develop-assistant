import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../xxencode_codec.dart';
import 'xxencode_lang.dart';

/// XXencode 页：每行 45 字节，行首字符记录本行长度。
class XxencodePage extends StatelessWidget {
  const XxencodePage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kXxencodeLang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<String>(
        forward: (input, _) => encodeXx(input),
        backward: (input, _) => decodeXx(input),
      ),
    );
  }
}
