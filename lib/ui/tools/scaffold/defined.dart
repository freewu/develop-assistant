import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_info.dart';
import 'scaffold_lang.dart';
import 'scaffold_page.dart';

Widget _builder(BuildContext context) => const ScaffoldPage();

/// 「脚手架」的工具卡片元数据。
ToolInfo get scaffoldTool => ToolInfo(
  id: 'scaffold',
  lang: kScaffoldLang,
  icon: Icons.construction_rounded,
  color: AppColors.warning,
  builder: _builder,
);
