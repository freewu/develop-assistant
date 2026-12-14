import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'des_lang.dart';
import 'des_page.dart';

Widget _builder(BuildContext context) => const DesPage();

/// 「DES 加解密」的工具卡片元数据。
ToolInfo get desTool => ToolInfo(
  id: 'des',
  category: ToolCategory.crypto,
  lang: kDesLang,
  icon: Icons.enhanced_encryption_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
