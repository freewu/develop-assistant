import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'netplan_static_ip_generator_lang.dart';
import 'netplan_static_ip_generator_page.dart';

Widget _builder(BuildContext context) => const NetplanStaticIpGeneratorPage();

ToolInfo get netplanStaticIpGeneratorTool => ToolInfo(
  id: 'netplan_static_ip_generator',
  category: ToolCategory.ops,
  lang: kNetplanStaticIpGeneratorLang,
  icon: Icons.settings_ethernet_rounded,
  color: AppColors.primary,
  builder: _builder,
);
