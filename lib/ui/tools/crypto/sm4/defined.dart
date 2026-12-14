import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'sm4_lang.dart';
import 'sm4_page.dart';

Widget _builder(BuildContext context) => const Sm4Page();

/// 「SM4 加解密」的工具卡片元数据。
ToolInfo get sm4Tool => ToolInfo(
  id: 'sm4',
  category: ToolCategory.crypto,
  lang: kSm4Lang,
  icon: Icons.verified_user_rounded,
  color: AppColors.orange,
  builder: _builder,
);
