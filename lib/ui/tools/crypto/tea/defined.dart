import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'tea_lang.dart';
import 'tea_page.dart';

Widget _builder(BuildContext context) => const TeaPage();

/// 「TEA 加解密」的工具卡片元数据。
ToolInfo get teaTool => ToolInfo(
  id: 'tea',
  category: ToolCategory.crypto,
  lang: kTeaLang,
  icon: Icons.emoji_food_beverage_rounded,
  color: AppColors.primary,
  builder: _builder,
);
