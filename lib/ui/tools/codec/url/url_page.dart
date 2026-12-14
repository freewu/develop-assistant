import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../url_codec.dart';
import 'url_lang.dart';

/// URL 编解码页：等价于浏览器里的 encodeURI / encodeURIComponent。
class UrlPage extends StatelessWidget {
  const UrlPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kUrlLang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<UrlScope>(
        forward: (input, scope) => switch (scope ?? UrlScope.component) {
          UrlScope.component => encodeUrlComponent(input),
          UrlScope.whole => encodeUrlWhole(input),
        },
        backward: (input, scope) => switch (scope ?? UrlScope.component) {
          UrlScope.component => decodeUrlComponent(input),
          UrlScope.whole => decodeUrlWhole(input),
        },
        optionValues: UrlScope.values,
        optionText: (scope) => switch (scope) {
          UrlScope.component => 'encodeURIComponent',
          UrlScope.whole => 'encodeURI',
        },
        initialOption: UrlScope.component,
      ),
    );
  }
}
