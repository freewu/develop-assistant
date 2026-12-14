import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'rc2_lang.dart';

/// RC2 加解密页：内容 + 密钥 + 偏移量，走共用的对称加解密工作台。
class Rc2Page extends StatelessWidget {
  const Rc2Page({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kRc2Lang);
    return CipherToolPage(
      spec: kRc2Spec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
