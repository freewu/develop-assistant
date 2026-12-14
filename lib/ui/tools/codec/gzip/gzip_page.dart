import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../gzip_codec.dart';
import 'gzip_lang.dart';

/// Gzip 页：文本压缩成 gzip 字节（Base64 / Hex 展示），或反向解压。
class GzipPage extends StatelessWidget {
  const GzipPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kGzipLang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<GzipFormat>(
        forward: (input, format) =>
            gzipCompressText(input, format ?? GzipFormat.base64),
        backward: (input, format) =>
            gzipDecompressText(input, format ?? GzipFormat.base64),
        optionValues: GzipFormat.values,
        optionText: (format) => format.label,
        initialOption: GzipFormat.base64,
      ),
    );
  }
}
