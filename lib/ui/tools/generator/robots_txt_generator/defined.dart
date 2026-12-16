import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'robots_txt_generator_lang.dart';
import 'robots_txt_generator_page.dart';

Widget _builder(BuildContext context) => const RobotsTxtGeneratorPage();

ToolInfo get robotsTxtGeneratorTool => ToolInfo(
  id: 'robots_txt_generator',
  category: ToolCategory.generator,
  lang: kRobotsTxtGeneratorLang,
  icon: Icons.smart_toy_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
