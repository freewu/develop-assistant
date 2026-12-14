import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'punycode_lang.dart';
import 'punycode_page.dart';

Widget _builder(BuildContext context) => const PunycodePage();

/// 「Punycode 域名」的工具卡片元数据。
ToolInfo get punycodeTool => ToolInfo(
  id: 'punycode',
  category: ToolCategory.codec,
  lang: kPunycodeLang,
  icon: Icons.public_rounded,
  color: AppColors.primary,
  builder: _builder,
);
