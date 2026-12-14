import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'triple_des_lang.dart';

/// 3DES 加解密页：内容 + 密钥 + 偏移量，走共用的对称加解密工作台。
class TripleDesPage extends StatelessWidget {
  const TripleDesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kTripleDesLang);
    return CipherToolPage(
      spec: kTripleDesSpec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
