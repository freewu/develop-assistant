import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../crypto_strings.dart';
import '../text_cipher_workbench.dart';
import '../classical_ciphers.dart';
import 'vigenere_lang.dart';

/// 维吉尼亚密码页：内容 + 字母密钥 → 加密 / 解密。
class VigenerePage extends StatelessWidget {
  const VigenerePage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kVigenereLang);
    return TextCipherToolPage(
      title: text.name,
      subtitle: text.tagline,
      paramLabel: cryptoT.keyLabel,
      paramHint: cryptoT.letterKeyHint,
      paramInitial: 'LEMON',
      encrypt: (input, param) => vigenereEncrypt(input, param),
      decrypt: (input, param) => vigenereDecrypt(input, param),
    );
  }
}
