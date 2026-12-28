import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'sudoers_lang.dart';
import 'sudoers_page.dart';

Widget _builder(BuildContext context) => const SudoersPage();

ToolInfo get sudoersGenTool => ToolInfo(
  id: 'sudoers_gen',
  category: ToolCategory.generator,
  lang: kSudoersLang,
  icon: Icons.admin_panel_settings_rounded,
  color: AppColors.violet,
  builder: _builder,
);
