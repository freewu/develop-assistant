import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'kmac_calc_lang.dart';
import 'kmac_calc_page.dart';

Widget _builder(BuildContext context) => const KmacCalcPage();

/// 「KMAC 计算」的工具卡片元数据。
ToolInfo get kmacCalcTool => ToolInfo(
  id: 'kmac-calc',
  category: ToolCategory.value,
  lang: kValueKmacCalcLang,
  icon: Icons.shield_rounded,
  color: AppColors.violet,
  builder: _builder,
);
