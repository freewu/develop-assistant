import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'tea_lang.dart';

/// TEA 加解密页：内容 + 密钥 + 偏移量 + 模式，走共用的对称加解密工作台。
class TeaPage extends StatelessWidget {
  const TeaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kTeaLang);
    return CipherToolPage(
      spec: kTeaSpec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
