import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'xxtea_lang.dart';
import 'xxtea_page.dart';

Widget _builder(BuildContext context) => const XxteaPage();

/// 「XXTEA 加解密」的工具卡片元数据。
ToolInfo get xxteaTool => ToolInfo(
  id: 'xxtea',
  category: ToolCategory.crypto,
  lang: kXxteaLang,
  icon: Icons.grid_view_rounded,
  color: AppColors.primary,
  builder: _builder,
);
