import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'base_x_lang.dart';
import 'base_x_page.dart';

Widget _builder(BuildContext context) => const BaseXPage();

/// 「任意进制」的工具卡片元数据。
ToolInfo get baseXTool => ToolInfo(
  id: 'base_x',
  category: ToolCategory.codec,
  lang: kBaseXLang,
  icon: Icons.swap_horiz_rounded,
  color: AppColors.violet,
  builder: _builder,
);
