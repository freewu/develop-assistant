import 'package:flutter/services.dart';

/// 外部链接打开器：成功打开系统默认浏览器 / 邮件客户端时返回 true。
typedef ExternalLinkOpener = Future<bool> Function(Uri uri);

const MethodChannel _externalLinkChannel = MethodChannel(
  'develop_assistant/external_link',
);

/// 通过各平台原生实现打开外部链接（浏览器或邮件客户端）。
///
/// 测试环境没有原生宿主时，[MissingPluginException] 会被吞掉并返回 false，
/// 由页面给出打开失败的提示。
Future<bool> openExternalLink(Uri uri) async {
  if (!uri.hasScheme) return false;
  try {
    final opened = await _externalLinkChannel.invokeMethod<bool>(
      'open',
      uri.toString(),
    );
    return opened ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}
