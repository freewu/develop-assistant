import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'blowfish_lang.dart';

/// Blowfish 加解密页：内容 + 密钥 + 偏移量，走共用的对称加解密工作台。
class BlowfishPage extends StatelessWidget {
  const BlowfishPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kBlowfishLang);
    return CipherToolPage(
      spec: kBlowfishSpec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
