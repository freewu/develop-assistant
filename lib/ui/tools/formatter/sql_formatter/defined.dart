import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'sql_formatter_lang.dart';
import 'sql_formatter_page.dart';

Widget _builder(BuildContext context) => const SqlFormatterPage();

/// 「SQL 格式化」的工具卡片元数据。
ToolInfo get sqlFormatterTool => ToolInfo(
  id: 'sql_formatter',
  category: ToolCategory.formatter,
  lang: kSqlFormatterLang,
  icon: Icons.storage_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
