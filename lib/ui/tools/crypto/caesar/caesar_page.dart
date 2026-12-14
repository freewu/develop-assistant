import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../crypto_strings.dart';
import '../text_cipher_workbench.dart';
import '../classical_ciphers.dart';
import '../cipher_core.dart';
import 'caesar_lang.dart';

/// 凯撒密码页：内容 + 位移量 → 加密 / 解密。
class CaesarPage extends StatelessWidget {
  const CaesarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kCaesarLang);
    return TextCipherToolPage(
      title: text.name,
      subtitle: text.tagline,
      paramLabel: cryptoT.shiftLabel,
      paramHint: cryptoT.shiftHint,
      paramInitial: '3',
      encrypt: (input, param) => caesarEncrypt(input, _shift(param)),
      decrypt: (input, param) => caesarDecrypt(input, _shift(param)),
    );
  }
}

/// 位移量必须为整数（负值表示反向位移）。
int _shift(String param) {
  final value = int.tryParse(param.trim());
  if (value == null) throw CipherFailure('shift must be an integer');
  return value;
}
