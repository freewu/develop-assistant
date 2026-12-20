import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'disk_watermark_lang.dart';
import 'disk_watermark_page.dart';

Widget _builder(BuildContext context) => const DiskWatermarkPage();

ToolInfo get diskWatermarkTool => ToolInfo(
  id: 'disk_watermark',
  category: ToolCategory.other,
  lang: kDiskWatermarkLang,
  icon: Icons.water_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
