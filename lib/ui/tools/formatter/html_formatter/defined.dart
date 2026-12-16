import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'html_formatter_lang.dart';
import 'html_formatter_page.dart';

Widget _builder(BuildContext context) => const HtmlFormatterPage();

/// 「HTML 格式化」的工具卡片元数据。
ToolInfo get htmlFormatterTool => ToolInfo(
  id: 'html_formatter',
  category: ToolCategory.formatter,
  lang: kHtmlFormatterLang,
  icon: Icons.html_rounded,
  color: AppColors.orange,
  builder: _builder,
);
