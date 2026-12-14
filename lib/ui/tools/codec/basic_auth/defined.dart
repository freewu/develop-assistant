import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'basic_auth_lang.dart';
import 'basic_auth_page.dart';

Widget _builder(BuildContext context) => const BasicAuthPage();

/// 「Basic Auth」的工具卡片元数据。
ToolInfo get basicAuthTool => ToolInfo(
  id: 'basic_auth',
  category: ToolCategory.codec,
  lang: kBasicAuthLang,
  icon: Icons.key_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
