import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'auditd_rules_generator_lang.dart';
import 'auditd_rules_generator_page.dart';

Widget _builder(BuildContext ctx) => const AuditdRulesGeneratorPage();

ToolInfo get auditdRulesGeneratorTool => ToolInfo(
  id: 'auditd_rules_generator',
  category: ToolCategory.ops,
  lang: kAuditdRulesGeneratorLang,
  icon: Icons.fact_check_outlined,
  color: AppColors.violet,
  builder: _builder,
);
