import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'swap_ulimit_planner_lang.dart';
import 'swap_ulimit_planner_page.dart';

Widget _builder(BuildContext context) => const SwapUlimitPlannerPage();

ToolInfo get swapUlimitPlannerTool => ToolInfo(
  id: 'swap_ulimit_planner',
  category: ToolCategory.ops,
  lang: kSwapUlimitPlannerLang,
  icon: Icons.tune_rounded,
  color: AppColors.primary,
  builder: _builder,
);
