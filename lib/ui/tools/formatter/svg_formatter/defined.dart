import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'svg_formatter_lang.dart';
import 'svg_formatter_page.dart';

Widget _builder(BuildContext context) => const SvgFormatterPage();

/// 「SVG 格式化」的工具卡片元数据。
ToolInfo get svgFormatterTool => ToolInfo(
  id: 'svg_formatter',
  category: ToolCategory.formatter,
  lang: kSvgFormatterLang,
  icon: Icons.gesture_rounded,
  color: AppColors.violet,
  builder: _builder,
);
