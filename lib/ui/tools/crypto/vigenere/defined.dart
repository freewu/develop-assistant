import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'vigenere_lang.dart';
import 'vigenere_page.dart';

Widget _builder(BuildContext context) => const VigenerePage();

/// 「维吉尼亚密码」的工具卡片元数据。
ToolInfo get vigenereTool => ToolInfo(
  id: 'vigenere',
  category: ToolCategory.crypto,
  lang: kVigenereLang,
  icon: Icons.grid_on_rounded,
  color: AppColors.violet,
  builder: _builder,
);
