import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'hkdf_calc_lang.dart';
import 'hkdf_calc_page.dart';

Widget _builder(BuildContext context) => const HkdfCalcPage();

/// 「HKDF 派生密钥」的工具卡片元数据。
ToolInfo get hkdfCalcTool => ToolInfo(
  id: 'hkdf-calc',
  category: ToolCategory.value,
  lang: kValueHkdfCalcLang,
  icon: Icons.account_tree_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
