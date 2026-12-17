import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'ip_sort_lang.dart';
import 'ip_sort_page.dart';

Widget _builder(BuildContext context) => const IpSortPage();

ToolInfo get ipSortTool => ToolInfo(
  id: 'ip_sort',
  category: ToolCategory.network,
  lang: kIpSortLang,
  icon: Icons.sort_rounded,
  color: AppColors.orange,
  builder: _builder,
);
