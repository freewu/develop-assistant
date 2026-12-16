import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'js_formatter_lang.dart';
import 'js_formatter_page.dart';

Widget _builder(BuildContext context) => const JsFormatterPage();

/// 「JS 格式化」的工具卡片元数据。
ToolInfo get jsFormatterTool => ToolInfo(
  id: 'js_formatter',
  category: ToolCategory.formatter,
  lang: kJsFormatterLang,
  icon: Icons.javascript_rounded,
  color: AppColors.orange,
  builder: _builder,
);
