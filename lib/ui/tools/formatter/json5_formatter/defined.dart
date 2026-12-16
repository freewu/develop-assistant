import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'json5_formatter_lang.dart';
import 'json5_formatter_page.dart';

Widget _builder(BuildContext context) => const Json5FormatterPage();

/// 「JSON5 格式化」的工具卡片元数据。
ToolInfo get json5FormatterTool => ToolInfo(
  id: 'json5_formatter',
  category: ToolCategory.formatter,
  lang: kJson5FormatterLang,
  icon: Icons.code_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
