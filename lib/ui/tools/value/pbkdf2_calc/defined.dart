import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'pbkdf2_calc_lang.dart';
import 'pbkdf2_calc_page.dart';

Widget _builder(BuildContext context) => const Pbkdf2CalcPage();

/// 「PBKDF2 派生密钥」的工具卡片元数据。
ToolInfo get pbkdf2CalcTool => ToolInfo(
  id: 'pbkdf2-calc',
  category: ToolCategory.value,
  lang: kValuePbkdf2CalcLang,
  icon: Icons.sync_rounded,
  color: AppColors.primary,
  builder: _builder,
);
