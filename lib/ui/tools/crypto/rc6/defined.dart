import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'rc6_lang.dart';
import 'rc6_page.dart';

Widget _builder(BuildContext context) => const Rc6Page();

/// 「RC6 加解密」的工具卡片元数据。
ToolInfo get rc6Tool => ToolInfo(
  id: 'rc6',
  category: ToolCategory.crypto,
  lang: kRc6Lang,
  icon: Icons.blur_circular_rounded,
  color: AppColors.violet,
  builder: _builder,
);
