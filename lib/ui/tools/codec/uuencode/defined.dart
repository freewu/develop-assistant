import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'uuencode_lang.dart';
import 'uuencode_page.dart';

Widget _builder(BuildContext context) => const UuencodePage();

/// 「UUencode」的工具卡片元数据。
ToolInfo get uuencodeTool => ToolInfo(
  id: 'uuencode',
  category: ToolCategory.codec,
  lang: kUuencodeLang,
  icon: Icons.attach_file_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
