import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'timestamp_lang.dart';
import 'timestamp_page.dart';

Widget _builder(BuildContext context) => const TimestampConvertPage();

ToolInfo get timestampConvertTool => ToolInfo(
  id: 'timestamp_convert',
  category: ToolCategory.other,
  lang: kTimestampLang,
  icon: Icons.schedule_rounded,
  color: AppColors.primary,
  builder: _builder,
);
