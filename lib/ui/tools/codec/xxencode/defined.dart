import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'xxencode_lang.dart';
import 'xxencode_page.dart';

Widget _builder(BuildContext context) => const XxencodePage();

/// 「XXencode」的工具卡片元数据。
ToolInfo get xxencodeTool => ToolInfo(
  id: 'xxencode',
  category: ToolCategory.codec,
  lang: kXxencodeLang,
  icon: Icons.text_fields_rounded,
  color: AppColors.orange,
  builder: _builder,
);
