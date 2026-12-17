import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'subnet_cheat_sheet_lang.dart';
import 'subnet_cheat_sheet_page.dart';

Widget _builder(BuildContext context) => const SubnetCheatSheetPage();

ToolInfo get subnetCheatSheetTool => ToolInfo(
  id: 'subnet_cheat_sheet',
  category: ToolCategory.network,
  lang: kSubnetCheatSheetLang,
  icon: Icons.table_chart_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
