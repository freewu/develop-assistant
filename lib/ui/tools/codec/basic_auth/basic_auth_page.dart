import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../basic_auth_codec.dart';
import 'basic_auth_lang.dart';

/// Basic Auth 页：`用户名:密码` 与 Base64 凭据 / 请求头互转。
class BasicAuthPage extends StatelessWidget {
  const BasicAuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kBasicAuthLang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<String>(
        forward: (input, _) => _encode(input),
        backward: (input, _) {
          final credential = parseBasicAuth(input);
          return '${credential.username}:${credential.password}';
        },
        inputHint: 'admin:123456',
        outputHint: 'Authorization: Basic YWRtaW46MTIzNDU2',
      ),
    );
  }
}

/// `用户名:密码` → `Authorization: Basic xxx`。
String _encode(String input) {
  final (username, password) = _splitUser(input);
  return basicAuthHeader(username, password);
}

/// 把 `用户名:密码` 拆成两段（密码可以含冒号）。
(String, String) _splitUser(String input) {
  final index = input.indexOf(':');
  if (index < 0) {
    throw const FormatException('请按「用户名:密码」的格式输入');
  }
  return (input.substring(0, index), input.substring(index + 1));
}
