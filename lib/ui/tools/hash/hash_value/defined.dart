import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'hash_value_lang.dart';
import 'hash_value_page.dart';

Widget _builder(BuildContext context) => const HashValuePage();

/// 「Hash 值计算」的工具卡片元数据。
ToolInfo get hashValueTool => ToolInfo(
  id: 'hash',
  category: ToolCategory.hash,
  lang: kHashValueLang,
  icon: Icons.fingerprint_rounded,
  color: AppColors.violet,
  builder: _builder,
);
