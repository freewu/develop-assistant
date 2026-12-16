import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'color_lang.dart';
import 'color_page.dart';

Widget _builder(BuildContext context) => const CssColorsPage();

ToolInfo get cssColorsTool => ToolInfo(
  id: 'css_colors',
  category: ToolCategory.other,
  lang: kCssColorsLang,
  icon: Icons.palette_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
