import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'ppi_calc_lang.dart';
import 'ppi_calc_page.dart';

Widget _builder(BuildContext context) => const PpiCalcPage();

/// 「PPI 计算」的工具卡片元数据。
ToolInfo get ppiCalcTool => ToolInfo(
  id: 'ppi-calc',
  category: ToolCategory.value,
  lang: kValuePpiCalcLang,
  icon: Icons.monitor_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
