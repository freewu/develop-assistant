import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'cron_rules_lang.dart';
import 'cron_rules_page.dart';

Widget _builder(BuildContext context) => const CronRulesPage();

/// 「Cron 表达式」的工具卡片元数据。
ToolInfo get cronRulesTool => ToolInfo(
  id: 'cron_rules',
  category: ToolCategory.generator,
  lang: kCronRulesLang,
  icon: Icons.schedule_rounded,
  color: AppColors.primary,
  builder: _builder,
);
