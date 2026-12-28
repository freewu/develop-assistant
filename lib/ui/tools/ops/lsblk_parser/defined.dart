import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'lsblk_lang.dart';
import 'lsblk_page.dart';

Widget _builder(BuildContext context) => const LsblkParserPage();

ToolInfo get lsblkParserTool => ToolInfo(
  id: 'lsblk_parser',
  category: ToolCategory.ops,
  lang: kLsblkParserLang,
  icon: Icons.storage_rounded,
  color: AppColors.primary,
  builder: _builder,
);
