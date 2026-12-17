import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'bdp_calc_lang.dart';
import 'bdp_calc_page.dart';

Widget _builder(BuildContext context) => const BdpCalcPage();

ToolInfo get bdpCalcTool => ToolInfo(
  id: 'bdp_calc',
  category: ToolCategory.network,
  lang: kBdpCalcLang,
  icon: Icons.straighten_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
