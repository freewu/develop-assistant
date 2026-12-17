import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'cidr_calc_lang.dart';
import 'cidr_calc_page.dart';

Widget _builder(BuildContext context) => const CidrCalcPage();

ToolInfo get cidrCalcTool => ToolInfo(
  id: 'cidr_calc',
  category: ToolCategory.network,
  lang: kCidrCalcLang,
  icon: Icons.lan_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
