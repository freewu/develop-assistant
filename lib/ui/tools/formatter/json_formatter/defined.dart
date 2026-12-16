import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'json_formatter_lang.dart';
import 'json_formatter_page.dart';

Widget _builder(BuildContext context) => const JsonFormatterPage();

/// 「JSON 格式化」的工具卡片元数据。
ToolInfo get jsonFormatterTool => ToolInfo(
  id: 'json_formatter',
  category: ToolCategory.formatter,
  lang: kJsonFormatterLang,
  icon: Icons.data_object_rounded,
  color: AppColors.primary,
  builder: _builder,
);
