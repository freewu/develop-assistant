import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../base64_codec.dart';
import 'base64_lang.dart';

/// Base64 编解码页：文本 / Base64 双向转换，可选标准或 URL 安全字母表。
class Base64Page extends StatelessWidget {
  const Base64Page({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kBase64Lang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<Base64Style>(
        forward: (input, style) =>
            encodeBase64(input, style: style ?? Base64Style.standard),
        backward: (input, _) => decodeBase64(input),
        optionValues: Base64Style.values,
        optionText: (style) =>
            style == Base64Style.standard ? 'Base64' : 'Base64 URL-safe',
        initialOption: Base64Style.standard,
      ),
    );
  }
}
