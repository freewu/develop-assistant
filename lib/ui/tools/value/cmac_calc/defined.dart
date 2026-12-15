import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'cmac_calc_lang.dart';
import 'cmac_calc_page.dart';

Widget _builder(BuildContext context) => const CmacCalcPage();

/// 「CMAC 计算」的工具卡片元数据。
ToolInfo get cmacCalcTool => ToolInfo(
  id: 'cmac-calc',
  category: ToolCategory.value,
  lang: kValueCmacCalcLang,
  icon: Icons.fact_check_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
