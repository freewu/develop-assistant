import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'regex_tester_lang.dart';
import 'regex_tester_page.dart';

Widget _builder(BuildContext context) => const RegexTesterPage();

ToolInfo get regexTesterTool => ToolInfo(
  id: 'regex_tester',
  category: ToolCategory.other,
  lang: kRegexTesterLang,
  icon: Icons.pattern_rounded,
  color: AppColors.primary,
  builder: _builder,
);
