import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'sm2_lang.dart';
import 'sm2_page.dart';

Widget _builder(BuildContext context) => const Sm2Page();

/// 「SM2 加解密」的工具卡片元数据。
ToolInfo get sm2Tool => ToolInfo(
  id: 'sm2',
  category: ToolCategory.crypto,
  lang: kSm2Lang,
  icon: Icons.shield_outlined,
  color: AppColors.violet,
  builder: _builder,
);
