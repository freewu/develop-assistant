import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'disk_iops_lang.dart';
import 'disk_iops_page.dart';

Widget _builder(BuildContext context) => const DiskIopsPage();

ToolInfo get diskIopsCalcTool => ToolInfo(
  id: 'disk_iops_calc',
  category: ToolCategory.other,
  lang: kDiskIopsLang,
  icon: Icons.speed_rounded,
  color: AppColors.orange,
  builder: _builder,
);
