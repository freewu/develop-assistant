import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'bcd_lang.dart';
import 'bcd_page.dart';

Widget _builder(BuildContext context) => const BcdPage();

/// 「BCD 码」的工具卡片元数据。
ToolInfo get bcdTool => ToolInfo(
  id: 'bcd',
  category: ToolCategory.codec,
  lang: kBcdLang,
  icon: Icons.memory_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
