import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'umask_calc_lang.dart';
import 'umask_calc_page.dart';

Widget _builder(BuildContext context) => const UmaskCalcPage();

ToolInfo get umaskCalcTool => ToolInfo(
  id: 'umask_calc',
  category: ToolCategory.other,
  lang: kUmaskCalcLang,
  icon: Icons.masks_rounded,
  color: AppColors.violet,
  builder: _builder,
);
