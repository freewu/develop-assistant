import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'nvr_calc_lang.dart';
import 'nvr_calc_page.dart';

Widget _builder(BuildContext context) => const NvrCalcPage();

ToolInfo get nvrCalcTool => ToolInfo(
  id: 'nvr_calc',
  category: ToolCategory.other,
  lang: kNvrCalcLang,
  icon: Icons.videocam_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
