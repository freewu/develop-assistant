import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'rc6_lang.dart';

/// RC6 加解密页：内容 + 密钥 + 偏移量 + 模式，走共用的对称加解密工作台。
class Rc6Page extends StatelessWidget {
  const Rc6Page({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kRc6Lang);
    return CipherToolPage(
      spec: kRc6Spec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
