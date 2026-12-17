import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'route_sum_lang.dart';
import 'route_sum_page.dart';

Widget _builder(BuildContext context) => const RouteSumPage();

ToolInfo get routeSumTool => ToolInfo(
  id: 'route_sum',
  category: ToolCategory.network,
  lang: kRouteSumLang,
  icon: Icons.compress_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
