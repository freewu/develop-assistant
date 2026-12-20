import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'lvm_calc_lang.dart';
import 'lvm_calc_page.dart';

Widget _builder(BuildContext context) => const LvmCalcPage();

ToolInfo get lvmCalcTool => ToolInfo(
  id: 'lvm_calc',
  category: ToolCategory.other,
  lang: kLvmCalcLang,
  icon: Icons.view_sidebar_rounded,
  color: AppColors.orange,
  builder: _builder,
);
