import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'sm4_lang.dart';

/// SM4 加解密页：内容 + 密钥 + 偏移量 + 模式，走共用的对称加解密工作台。
class Sm4Page extends StatelessWidget {
  const Sm4Page({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kSm4Lang);
    return CipherToolPage(
      spec: kSm4Spec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
