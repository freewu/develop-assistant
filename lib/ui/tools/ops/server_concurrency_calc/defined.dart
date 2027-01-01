import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'server_concurrency_calc_lang.dart';
import 'server_concurrency_calc_page.dart';

Widget _builder(BuildContext context) => const ServerConcurrencyCalcPage();

ToolInfo get serverConcurrencyCalcTool => ToolInfo(
  id: 'server_concurrency_calc',
  category: ToolCategory.ops,
  lang: kServerConcurrencyCalcLang,
  icon: Icons.bolt_rounded,
  color: AppColors.primary,
  builder: _builder,
);
