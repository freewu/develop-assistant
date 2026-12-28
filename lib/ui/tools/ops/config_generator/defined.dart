import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'config_lang.dart';
import 'config_page.dart';

Widget _builder(BuildContext context) => const ConfigGeneratorPage();

ToolInfo get configGeneratorTool => ToolInfo(
  id: 'config_generator',
  category: ToolCategory.ops,
  lang: kConfigGeneratorLang,
  icon: Icons.settings_ethernet_rounded,
  color: AppColors.primary,
  builder: _builder,
);
