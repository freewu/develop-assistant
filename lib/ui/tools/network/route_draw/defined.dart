import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'route_draw_lang.dart';
import 'route_draw_page.dart';

Widget _builder(BuildContext context) => const RouteDrawPage();

ToolInfo get routeDrawTool => ToolInfo(
  id: 'route_draw',
  category: ToolCategory.network,
  lang: kRouteDrawLang,
  icon: Icons.alt_route_rounded,
  color: AppColors.primary,
  builder: _builder,
);
