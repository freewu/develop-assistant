import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'vlan_planner_lang.dart';
import 'vlan_planner_page.dart';

Widget _builder(BuildContext context) => const VlanPlannerPage();

ToolInfo get vlanPlannerTool => ToolInfo(
  id: 'vlan_planner',
  category: ToolCategory.network,
  lang: kVlanPlannerLang,
  icon: Icons.account_tree_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
