import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'ip_subnet_calc_lang.dart';
import 'ip_subnet_calc_page.dart';

Widget _builder(BuildContext context) => const IpSubnetCalcPage();

ToolInfo get ipSubnetCalcTool => ToolInfo(
  id: 'ip_subnet_calc',
  category: ToolCategory.network,
  lang: kIpSubnetCalcLang,
  icon: Icons.calculate_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
