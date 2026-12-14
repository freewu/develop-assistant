import 'dart:convert';

/// 用户名:密码 → Base64 token（RFC 7617，UTF-8）。
String basicAuthToken(String username, String password) =>
    base64Encode(utf8.encode('$username:$password'));

/// 用户名:密码 → 完整请求头行 `Authorization: Basic xxx`。
String basicAuthHeader(String username, String password) =>
    'Authorization: Basic ${basicAuthToken(username, password)}';

final RegExp _base64Re = RegExp(r'^[A-Za-z0-9+/]*={0,2}$');

/// 解析后的凭据。
class BasicAuthCredential {
  const BasicAuthCredential({
    required this.username,
    required this.password,
    required this.token,
  });

  final String username;
  final String password;

  /// 原始 Base64 token。
  final String token;
}

/// 解析 `Authorization: Basic xxx` / `Basic xxx` / 裸 token。
///
/// 密码段可以含冒号（按首个冒号切分），解析失败抛 [FormatException]。
BasicAuthCredential parseBasicAuth(String input) {
  var text = input.trim();
  if (text.isEmpty) throw const FormatException('输入为空');
  text = text.replaceFirst(RegExp(r'^\s*[Aa]uthorization\s*:\s*'), '');
  text = text.replaceFirst(RegExp(r'^[Bb]asic\s+'), '');
  text = text.split(RegExp(r'\r?\n')).first.trim();
  if (text.isEmpty) throw const FormatException('未找到 Base64 凭据');
  if (!_base64Re.hasMatch(text) || text.length % 4 == 1) {
    throw const FormatException('无效的 Base64 凭据');
  }

  String decoded;
  try {
    decoded = utf8.decode(base64Decode(text));
  } on Object {
    throw const FormatException('Base64 解码失败');
  }
  final index = decoded.indexOf(':');
  if (index < 0) {
    throw const FormatException('解码内容缺少「用户名:密码」分隔冒号');
  }
  return BasicAuthCredential(
    username: decoded.substring(0, index),
    password: decoded.substring(index + 1),
    token: text,
  );
}

/// 输入是否是合法的 Basic Auth 凭据。
bool isValidBasicAuth(String input) {
  try {
    parseBasicAuth(input);
    return true;
  } on FormatException {
    return false;
  }
}
