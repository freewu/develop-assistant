import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'rabbit_lang.dart';

/// Rabbit 加解密页：内容 + 密钥 + 偏移量 + 模式，走共用的对称加解密工作台。
class RabbitPage extends StatelessWidget {
  const RabbitPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kRabbitLang);
    return CipherToolPage(
      spec: kRabbitSpec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
