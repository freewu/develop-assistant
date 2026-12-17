import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'mac_tool_lang.dart';
import 'mac_tool_page.dart';

Widget _builder(BuildContext context) => const MacToolPage();

ToolInfo get macTool => ToolInfo(
  id: 'mac_tool',
  category: ToolCategory.network,
  lang: kMacToolLang,
  icon: Icons.qr_code_rounded,
  color: AppColors.violet,
  builder: _builder,
);
