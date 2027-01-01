import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'ss_netstat_parser_lang.dart';
import 'ss_netstat_parser_page.dart';

Widget _builder(BuildContext context) => const SsNetstatParserPage();

ToolInfo get ssNetstatParserTool => ToolInfo(
  id: 'ss_netstat_parser',
  category: ToolCategory.ops,
  lang: kSsNetstatParserLang,
  icon: Icons.api_rounded,
  color: AppColors.primary,
  builder: _builder,
);
