import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'cisco_type7_lang.dart';
import 'cisco_type7_page.dart';

Widget _builder(BuildContext context) => const CiscoType7Page();

/// 「Cisco Type 7」的工具卡片元数据。
ToolInfo get ciscoType7Tool => ToolInfo(
  id: 'cisco_type7',
  category: ToolCategory.crypto,
  lang: kCiscoType7Lang,
  icon: Icons.router_rounded,
  color: AppColors.warning,
  builder: _builder,
);
