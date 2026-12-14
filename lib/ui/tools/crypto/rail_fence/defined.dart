import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'rail_fence_lang.dart';
import 'rail_fence_page.dart';

Widget _builder(BuildContext context) => const RailFencePage();

/// 「栅栏密码」的工具卡片元数据。
ToolInfo get railFenceTool => ToolInfo(
  id: 'rail_fence',
  category: ToolCategory.crypto,
  lang: kRailFenceLang,
  icon: Icons.table_rows_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
