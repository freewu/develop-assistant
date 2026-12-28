import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'dmesg_lang.dart';
import 'dmesg_page.dart';

Widget _builder(BuildContext context) => const DmesgFilterPage();

ToolInfo get dmesgFilterTool => ToolInfo(
  id: 'dmesg_filter',
  category: ToolCategory.ops,
  lang: kDmesgFilterLang,
  icon: Icons.terminal_rounded,
  color: AppColors.error,
  builder: _builder,
);
