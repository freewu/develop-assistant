import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'morse_lang.dart';
import 'morse_page.dart';

Widget _builder(BuildContext context) => const MorsePage();

/// 「摩斯电码」的工具卡片元数据。
ToolInfo get morseTool => ToolInfo(
  id: 'morse',
  category: ToolCategory.codec,
  lang: kMorseLang,
  icon: Icons.graphic_eq_rounded,
  color: AppColors.warning,
  builder: _builder,
);
