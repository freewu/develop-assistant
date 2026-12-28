import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'backup_window_lang.dart';
import 'backup_window_page.dart';

Widget _builder(BuildContext context) => const BackupWindowPage();

ToolInfo get backupWindowCalcTool => ToolInfo(
  id: 'backup_window_calc',
  category: ToolCategory.other,
  lang: kBackupWindowLang,
  icon: Icons.backup_rounded,
  color: AppColors.primary,
  builder: _builder,
);
