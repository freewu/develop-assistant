import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'base64_lang.dart';
import 'base64_page.dart';

Widget _builder(BuildContext context) => const Base64Page();

/// 「Base64 编解码」的工具卡片元数据。
ToolInfo get base64Tool => ToolInfo(
  id: 'base64',
  category: ToolCategory.codec,
  lang: kBase64Lang,
  icon: Icons.code_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
