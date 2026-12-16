import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'color_convert_lang.dart';
import 'color_convert_page.dart';

Widget _builder(BuildContext context) => const ColorConvertPage();

ToolInfo get colorConvertTool => ToolInfo(
  id: 'color_convert',
  category: ToolCategory.other,
  lang: kColorConvertLang,
  icon: Icons.color_lens_rounded,
  color: AppColors.warning,
  builder: _builder,
);
