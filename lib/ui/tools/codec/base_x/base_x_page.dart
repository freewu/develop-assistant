import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../base_x.dart';
import 'base_x_lang.dart';

/// 任意进制页：同一个字节串在 16 种字母表之间互转（Base16 ~ Base91）。
class BaseXPage extends StatelessWidget {
  const BaseXPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kBaseXLang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<String>(
        forward: (input, alphabet) =>
            BaseXCodec(alphabet ?? kBaseAlphabetNames.first)
                .encode(utf8.encode(input)),
        backward: (input, alphabet) => utf8.decode(
          BaseXCodec(alphabet ?? kBaseAlphabetNames.first).decode(input),
          allowMalformed: true,
        ),
        optionValues: kBaseAlphabetNames,
        optionText: (name) => name,
        initialOption: kBaseAlphabetNames.first,
      ),
    );
  }
}
