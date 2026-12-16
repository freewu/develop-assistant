import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'gitignore_generator_lang.dart';
import 'gitignore_generator_page.dart';

Widget _builder(BuildContext context) => const GitignoreGeneratorPage();

/// 「.gitignore 生成」的工具卡片元数据。
ToolInfo get gitignoreGeneratorTool => ToolInfo(
  id: 'gitignore_generator',
  category: ToolCategory.generator,
  lang: kGitignoreGeneratorLang,
  icon: Icons.rule_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
