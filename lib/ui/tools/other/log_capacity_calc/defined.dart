import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'log_capacity_lang.dart';
import 'log_capacity_page.dart';

Widget _builder(BuildContext context) => const LogCapacityPage();

ToolInfo get logCapacityCalcTool => ToolInfo(
  id: 'log_capacity_calc',
  category: ToolCategory.other,
  lang: kLogCapacityLang,
  icon: Icons.storage_rounded,
  color: AppColors.violet,
  builder: _builder,
);
