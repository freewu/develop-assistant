import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'unicode_lang.dart';
import 'unicode_page.dart';

Widget _builder(BuildContext context) => const UnicodePage();

/// 「Unicode 实体」的工具卡片元数据。
ToolInfo get unicodeTool => ToolInfo(
  id: 'unicode',
  category: ToolCategory.codec,
  lang: kUnicodeLang,
  icon: Icons.translate_rounded,
  color: AppColors.orange,
  builder: _builder,
);
