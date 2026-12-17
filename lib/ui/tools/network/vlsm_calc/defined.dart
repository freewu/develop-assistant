import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'vlsm_calc_lang.dart';
import 'vlsm_calc_page.dart';

Widget _builder(BuildContext context) => const VlsmCalcPage();

ToolInfo get vlsmCalcTool => ToolInfo(
  id: 'vlsm_calc',
  category: ToolCategory.network,
  lang: kVlsmCalcLang,
  icon: Icons.auto_awesome_mosaic_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
