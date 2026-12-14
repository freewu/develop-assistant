import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'xtea_lang.dart';

/// XTEA 加解密页：内容 + 密钥 + 偏移量 + 模式，走共用的对称加解密工作台。
class XteaPage extends StatelessWidget {
  const XteaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kXteaLang);
    return CipherToolPage(
      spec: kXteaSpec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
