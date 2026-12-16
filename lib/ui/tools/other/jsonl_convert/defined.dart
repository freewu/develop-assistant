import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'jsonl_convert_lang.dart';
import 'jsonl_convert_page.dart';

Widget _builder(BuildContext context) => const JsonlConvertPage();

/// 「JSONL 转换」的工具卡片元数据。
ToolInfo get jsonlConvertTool => ToolInfo(
  id: 'jsonl_convert',
  category: ToolCategory.other,
  lang: kJsonlConvertLang,
  icon: Icons.swap_vert_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
