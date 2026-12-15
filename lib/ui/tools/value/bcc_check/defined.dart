import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'bcc_check_lang.dart';
import 'bcc_check_page.dart';

Widget _builder(BuildContext context) => const BccCheckPage();

/// 「BCC 校验」的工具卡片元数据。
ToolInfo get bccCheckTool => ToolInfo(
  id: 'bcc-check',
  category: ToolCategory.value,
  lang: kValueBccCheckLang,
  icon: Icons.fact_check_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
