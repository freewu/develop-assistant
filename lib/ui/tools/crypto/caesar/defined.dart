import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'caesar_lang.dart';
import 'caesar_page.dart';

Widget _builder(BuildContext context) => const CaesarPage();

/// 「凯撒密码」的工具卡片元数据。
ToolInfo get caesarTool => ToolInfo(
  id: 'caesar',
  category: ToolCategory.crypto,
  lang: kCaesarLang,
  icon: Icons.swap_horiz_rounded,
  color: AppColors.orange,
  builder: _builder,
);
