import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'cidr_visualizer_lang.dart';
import 'cidr_visualizer_page.dart';

Widget _builder(BuildContext context) => const CidrVisualizerPage();

ToolInfo get cidrVisualizerTool => ToolInfo(
  id: 'cidr_visualizer',
  category: ToolCategory.network,
  lang: kCidrVisualizerLang,
  icon: Icons.bar_chart_rounded,
  color: AppColors.primary,
  builder: _builder,
);
