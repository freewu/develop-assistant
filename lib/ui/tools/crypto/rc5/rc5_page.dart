import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'rc5_lang.dart';

/// RC5 加解密页：内容 + 密钥 + 偏移量 + 模式，走共用的对称加解密工作台。
class Rc5Page extends StatelessWidget {
  const Rc5Page({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kRc5Lang);
    return CipherToolPage(
      spec: kRc5Spec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
