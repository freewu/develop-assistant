import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'subnet_tool_lang.dart';
import 'subnet_tool_page.dart';

Widget _builder(BuildContext context) => const SubnetToolPage();

ToolInfo get subnetTool => ToolInfo(
  id: 'subnet_split',
  category: ToolCategory.network,
  lang: kSubnetToolLang,
  icon: Icons.call_split_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
