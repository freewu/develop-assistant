import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'as_check_lang.dart';
import 'as_check_page.dart';

Widget _builder(BuildContext context) => const AsCheckPage();

ToolInfo get asCheckTool => ToolInfo(
  id: 'as_check',
  category: ToolCategory.network,
  lang: kAsCheckLang,
  icon: Icons.badge_outlined,
  color: AppColors.orange,
  builder: _builder,
);
