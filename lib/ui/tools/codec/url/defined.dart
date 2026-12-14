import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'url_lang.dart';
import 'url_page.dart';

Widget _builder(BuildContext context) => const UrlPage();

/// 「URL 编解码」的工具卡片元数据。
ToolInfo get urlTool => ToolInfo(
  id: 'url',
  category: ToolCategory.codec,
  lang: kUrlLang,
  icon: Icons.link_rounded,
  color: AppColors.primary,
  builder: _builder,
);
