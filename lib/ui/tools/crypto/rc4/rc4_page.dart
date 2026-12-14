import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'rc4_lang.dart';

/// RC4 加解密页：内容 + 任意长度密钥，走共用的对称加解密工作台。
class Rc4Page extends StatelessWidget {
  const Rc4Page({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kRc4Lang);
    return CipherToolPage(
      spec: kRc4Spec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
