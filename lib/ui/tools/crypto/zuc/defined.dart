import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'zuc_lang.dart';
import 'zuc_page.dart';

Widget _builder(BuildContext context) => const ZucPage();

/// 「ZUC 加解密」的工具卡片元数据。
ToolInfo get zucTool => ToolInfo(
  id: 'zuc',
  category: ToolCategory.crypto,
  lang: kZucLang,
  icon: Icons.waves_rounded,
  color: AppColors.orange,
  builder: _builder,
);
