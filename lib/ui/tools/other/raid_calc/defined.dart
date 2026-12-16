import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'raid_calc_lang.dart';
import 'raid_calc_page.dart';

Widget _builder(BuildContext context) => const RaidCalcPage();

ToolInfo get raidCalcTool => ToolInfo(
  id: 'raid_calc',
  category: ToolCategory.other,
  lang: kRaidCalcLang,
  icon: Icons.storage_rounded,
  color: AppColors.orange,
  builder: _builder,
);
