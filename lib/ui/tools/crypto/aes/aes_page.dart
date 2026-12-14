import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'aes_lang.dart';

/// AES 加解密页：内容 + 密钥 + 偏移量，走共用的对称加解密工作台。
class AesPage extends StatelessWidget {
  const AesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kAesLang);
    return CipherToolPage(
      spec: kAesSpec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
