import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'port_planning_generator_lang.dart';
import 'port_planning_generator_page.dart';

Widget _builder(BuildContext context) => const PortPlanningGeneratorPage();

ToolInfo get portPlanningGeneratorTool => ToolInfo(
  id: 'port_planning_generator',
  category: ToolCategory.ops,
  lang: kPortPlanningGeneratorLang,
  icon: Icons.table_chart_rounded,
  color: AppColors.primary,
  builder: _builder,
);
