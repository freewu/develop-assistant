import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'port_duplex_lang.dart';
import 'port_duplex_page.dart';

Widget _builder(BuildContext context) => const PortDuplexPage();

ToolInfo get portDuplexTool => ToolInfo(
  id: 'port_duplex',
  category: ToolCategory.network,
  lang: kPortDuplexLang,
  icon: Icons.settings_ethernet_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
