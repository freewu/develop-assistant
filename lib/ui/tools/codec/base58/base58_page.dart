import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../base58_codec.dart';
import 'base58_lang.dart';

/// Base58 编解码页：比特币字母表，字符里不含 0 / O / I / l。
class Base58Page extends StatelessWidget {
  const Base58Page({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kBase58Lang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<String>(
        forward: (input, _) => encodeBase58(input),
        backward: (input, _) => decodeBase58(input),
      ),
    );
  }
}
