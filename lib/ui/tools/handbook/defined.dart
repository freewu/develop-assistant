import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_info.dart';
import 'handbook_lang.dart';
import 'handbook_page.dart';

Widget _builder(BuildContext context) => const HandbookPage();

/// 「手册」的工具卡片元数据。
ToolInfo get handbookTool => ToolInfo(
  id: 'handbook',
  category: ToolCategory.handbook,
  lang: kHandbookLang,
  icon: Icons.menu_book_rounded,
  color: AppColors.violet,
  builder: _builder,
);
