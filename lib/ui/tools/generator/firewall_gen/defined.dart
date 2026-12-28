import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'firewall_lang.dart';
import 'firewall_page.dart';

Widget _builder(BuildContext context) => const FirewallPage();

ToolInfo get firewallGenTool => ToolInfo(
  id: 'firewall_gen',
  category: ToolCategory.generator,
  lang: kFirewallLang,
  icon: Icons.local_fire_department_rounded,
  color: AppColors.orange,
  builder: _builder,
);
