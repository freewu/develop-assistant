import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'sysctl_lang.dart';
import 'sysctl_page.dart';

Widget _builder(BuildContext context) => const SysctlGenPage();

ToolInfo get sysctlGenTool => ToolInfo(
  id: 'sysctl_gen',
  category: ToolCategory.ops,
  lang: kSysctlGenLang,
  icon: Icons.tune_rounded,
  color: AppColors.violet,
  builder: _builder,
);
