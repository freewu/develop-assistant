import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'route_priority_lang.dart';
import 'route_priority_page.dart';

Widget _builder(BuildContext context) => const RoutePriorityPage();

ToolInfo get routePriorityTool => ToolInfo(
  id: 'route_priority',
  category: ToolCategory.network,
  lang: kRoutePriorityLang,
  icon: Icons.swap_vert_rounded,
  color: AppColors.orange,
  builder: _builder,
);
