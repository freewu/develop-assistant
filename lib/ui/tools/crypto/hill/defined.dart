import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'hill_lang.dart';
import 'hill_page.dart';

Widget _builder(BuildContext context) => const HillPage();

/// 「希尔密码」的工具卡片元数据。
ToolInfo get hillTool => ToolInfo(
  id: 'hill',
  category: ToolCategory.crypto,
  lang: kHillLang,
  icon: Icons.grid_4x4_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
