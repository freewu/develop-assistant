import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'sm9_lang.dart';
import 'sm9_page.dart';

Widget _builder(BuildContext context) => const Sm9Page();

/// 「SM9 标识密码」的工具卡片元数据。
ToolInfo get sm9Tool => ToolInfo(
  id: 'sm9',
  category: ToolCategory.crypto,
  lang: kSm9Lang,
  icon: Icons.fingerprint_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
