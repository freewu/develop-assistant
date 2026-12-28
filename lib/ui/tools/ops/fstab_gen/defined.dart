import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'fstab_lang.dart';
import 'fstab_page.dart';

Widget _builder(BuildContext context) => const FstabGenPage();

ToolInfo get fstabGenTool => ToolInfo(
  id: 'fstab_gen',
  category: ToolCategory.ops,
  lang: kFstabGenLang,
  icon: Icons.storage_rounded,
  color: AppColors.primary,
  builder: _builder,
);
