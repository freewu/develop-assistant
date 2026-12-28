import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'quota_lang.dart';
import 'quota_page.dart';

Widget _builder(BuildContext context) => const QuotaPlannerPage();

ToolInfo get quotaPlannerTool => ToolInfo(
  id: 'quota_planner',
  category: ToolCategory.ops,
  lang: kQuotaPlannerLang,
  icon: Icons.pie_chart_outline_rounded,
  color: AppColors.warning,
  builder: _builder,
);
