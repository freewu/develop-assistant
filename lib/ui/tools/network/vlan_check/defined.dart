import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'vlan_check_lang.dart';
import 'vlan_check_page.dart';

Widget _builder(BuildContext context) => const VlanCheckPage();

ToolInfo get vlanCheckTool => ToolInfo(
  id: 'vlan_check',
  category: ToolCategory.network,
  lang: kVlanCheckLang,
  icon: Icons.rule_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
