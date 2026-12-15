import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'lrc_check_lang.dart';
import 'lrc_check_page.dart';

Widget _builder(BuildContext context) => const LrcCheckPage();

/// 「LRC 校验」的工具卡片元数据。
ToolInfo get lrcCheckTool => ToolInfo(
  id: 'lrc-check',
  category: ToolCategory.value,
  lang: kValueLrcCheckLang,
  icon: Icons.rule_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
