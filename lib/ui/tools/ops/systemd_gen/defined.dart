import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'systemd_lang.dart';
import 'systemd_page.dart';

Widget _builder(BuildContext context) => const SystemdGenPage();

ToolInfo get systemdGenTool => ToolInfo(
  id: 'systemd_gen',
  category: ToolCategory.ops,
  lang: kSystemdGenLang,
  icon: Icons.settings_suggest_rounded,
  color: AppColors.orange,
  builder: _builder,
);
