import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'ip_check_lang.dart';
import 'ip_check_page.dart';

Widget _builder(BuildContext context) => const IpCheckPage();

ToolInfo get ipCheckTool => ToolInfo(
  id: 'ip_check',
  category: ToolCategory.network,
  lang: kIpCheckLang,
  icon: Icons.troubleshoot_rounded,
  color: AppColors.primary,
  builder: _builder,
);
