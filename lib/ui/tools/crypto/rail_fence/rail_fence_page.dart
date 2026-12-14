import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../crypto_strings.dart';
import '../text_cipher_workbench.dart';
import '../classical_ciphers.dart';
import '../cipher_core.dart';
import 'rail_fence_lang.dart';

/// 栅栏密码页：内容 + 栏数 → 加密 / 解密。
class RailFencePage extends StatelessWidget {
  const RailFencePage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kRailFenceLang);
    return TextCipherToolPage(
      title: text.name,
      subtitle: text.tagline,
      paramLabel: cryptoT.railsLabel,
      paramHint: cryptoT.railsHint,
      paramInitial: '3',
      encrypt: (input, param) => railFenceEncrypt(input, _rails(param)),
      decrypt: (input, param) => railFenceDecrypt(input, _rails(param)),
    );
  }
}

/// 栏数必须是不小于 1 的整数。
int _rails(String param) {
  final value = int.tryParse(param.trim());
  if (value == null) throw CipherFailure('rails must be an integer');
  return parseRails(value);
}
