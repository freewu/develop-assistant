import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'xml_formatter_lang.dart';
import 'xml_formatter_page.dart';

Widget _builder(BuildContext context) => const XmlFormatterPage();

/// 「XML 格式化」的工具卡片元数据。
ToolInfo get xmlFormatterTool => ToolInfo(
  id: 'xml_formatter',
  category: ToolCategory.formatter,
  lang: kXmlFormatterLang,
  icon: Icons.article_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
