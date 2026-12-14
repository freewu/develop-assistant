import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../crypto_strings.dart';
import '../text_cipher_workbench.dart';
import '../classical_ciphers.dart';
import 'hill_lang.dart';

/// 希尔密码页：内容 + 密钥矩阵 → 加密 / 解密。
class HillPage extends StatelessWidget {
  const HillPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kHillLang);
    return TextCipherToolPage(
      title: text.name,
      subtitle: text.tagline,
      paramLabel: cryptoT.keyLabel,
      paramHint: cryptoT.hillKeyHint,
      paramInitial: 'GYBNQKURP',
      encrypt: (input, param) => hillEncrypt(input, param),
      decrypt: (input, param) => hillDecrypt(input, param),
    );
  }
}
