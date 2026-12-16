import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'iptables_lang.dart';
import 'iptables_page.dart';

Widget _builder(BuildContext context) => const IptablesPage();

ToolInfo get iptablesRulesTool => ToolInfo(
  id: 'iptables_rules',
  category: ToolCategory.generator,
  lang: kIptablesLang,
  icon: Icons.security_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
