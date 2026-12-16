import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'tc_rules_lang.dart';
import 'tc_rules_page.dart';

Widget _builder(BuildContext context) => const TcRulesPage();

ToolInfo get tcRulesTool => ToolInfo(
  id: 'tc_rules',
  category: ToolCategory.generator,
  lang: kTcRulesLang,
  icon: Icons.traffic_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
