import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'complement_calc_lang.dart';
import 'complement_calc_page.dart';

Widget _builder(BuildContext context) => const ComplementCalcPage();

/// 「原码/反码/补码计算」的工具卡片元数据。
ToolInfo get complementCalcTool => ToolInfo(
  id: 'complement-calc',
  category: ToolCategory.value,
  lang: kValueComplementCalcLang,
  icon: Icons.swap_horiz_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
