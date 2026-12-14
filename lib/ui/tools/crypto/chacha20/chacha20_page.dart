import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../cipher_specs.dart';
import '../cipher_workbench.dart';
import 'chacha20_lang.dart';

/// ChaCha20 加解密页：内容 + 密钥 + nonce，走共用的对称加解密工作台。
class Chacha20Page extends StatelessWidget {
  const Chacha20Page({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kChacha20Lang);
    return CipherToolPage(
      spec: kChaCha20Spec,
      title: text.name,
      subtitle: text.tagline,
    );
  }
}
