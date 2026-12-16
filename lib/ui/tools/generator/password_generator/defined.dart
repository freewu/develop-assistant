import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'password_generator_lang.dart';
import 'password_generator_page.dart';

Widget _builder(BuildContext context) => const PasswordGeneratorPage();

/// 「密码生成器」的工具卡片元数据。
ToolInfo get passwordGeneratorTool => ToolInfo(
  id: 'password_generator',
  category: ToolCategory.generator,
  lang: kPasswordGeneratorLang,
  icon: Icons.password_rounded,
  color: AppColors.violet,
  builder: _builder,
);
