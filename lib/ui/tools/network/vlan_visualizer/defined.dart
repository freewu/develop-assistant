import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'vlan_visualizer_lang.dart';
import 'vlan_visualizer_page.dart';

Widget _builder(BuildContext context) => const VlanVisualizerPage();

ToolInfo get vlanVisualizerTool => ToolInfo(
  id: 'vlan_visualizer',
  category: ToolCategory.network,
  lang: kVlanVisualizerLang,
  icon: Icons.hub_rounded,
  color: AppColors.violet,
  builder: _builder,
);
