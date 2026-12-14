import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../crypto_strings.dart';
import '../text_cipher_workbench.dart';
import '../classical_ciphers.dart';
import '../cipher_core.dart';
import 'cisco_type7_lang.dart';

/// Cisco Type 7 页：内容 + 盐偏移 → 加密 / 解密。
class CiscoType7Page extends StatelessWidget {
  const CiscoType7Page({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kCiscoType7Lang);
    return TextCipherToolPage(
      title: text.name,
      subtitle: text.tagline,
      paramLabel: cryptoT.saltLabel,
      paramHint: cryptoT.saltHint,
      paramInitial: '',
      paramOptional: true,
      encrypt: (input, param) => type7Encrypt(input, _salt(param)),
      decrypt: (input, param) => type7Decrypt(input),
    );
  }
}

/// 盐偏移留空表示随机（0~15）。
int? _salt(String param) {
  if (param.isEmpty) return null;
  final value = int.tryParse(param);
  if (value == null) throw CipherFailure('salt must be an integer');
  return value;
}
