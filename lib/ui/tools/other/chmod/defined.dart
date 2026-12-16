import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'chmod_lang.dart';
import 'chmod_page.dart';

Widget _builder(BuildContext context) => const ChmodPage();

ToolInfo get chmodTool => ToolInfo(
  id: 'chmod',
  category: ToolCategory.other,
  lang: kChmodLang,
  icon: Icons.lock_open_rounded,
  color: AppColors.violet,
  builder: _builder,
);
