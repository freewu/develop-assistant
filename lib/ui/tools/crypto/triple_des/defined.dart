import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'triple_des_lang.dart';
import 'triple_des_page.dart';

Widget _builder(BuildContext context) => const TripleDesPage();

/// 「3DES 加解密」的工具卡片元数据。
ToolInfo get tripleDesTool => ToolInfo(
  id: 'triple_des',
  category: ToolCategory.crypto,
  lang: kTripleDesLang,
  icon: Icons.shield_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
