import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'number_convert_lang.dart';
import 'number_convert_page.dart';

Widget _builder(BuildContext context) => const NumberConvertPage();

ToolInfo get numberConvertTool => ToolInfo(
  id: 'number_convert',
  category: ToolCategory.other,
  lang: kNumberConvertLang,
  icon: Icons.numbers_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
