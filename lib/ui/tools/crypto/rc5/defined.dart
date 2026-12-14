import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'rc5_lang.dart';
import 'rc5_page.dart';

Widget _builder(BuildContext context) => const Rc5Page();

/// 「RC5 加解密」的工具卡片元数据。
ToolInfo get rc5Tool => ToolInfo(
  id: 'rc5',
  category: ToolCategory.crypto,
  lang: kRc5Lang,
  icon: Icons.auto_awesome_motion_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
