import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'blowfish_lang.dart';
import 'blowfish_page.dart';

Widget _builder(BuildContext context) => const BlowfishPage();

/// 「Blowfish 加解密」的工具卡片元数据。
ToolInfo get blowfishTool => ToolInfo(
  id: 'blowfish',
  category: ToolCategory.crypto,
  lang: kBlowfishLang,
  icon: Icons.set_meal_rounded,
  color: AppColors.orange,
  builder: _builder,
);
