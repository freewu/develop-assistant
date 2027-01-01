import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'prometheus_storage_calc_lang.dart';
import 'prometheus_storage_calc_page.dart';

Widget _builder(BuildContext context) => const PrometheusStorageCalcPage();

ToolInfo get prometheusStorageCalcTool => ToolInfo(
  id: 'prometheus_storage_calc',
  category: ToolCategory.ops,
  lang: kPrometheusStorageCalcLang,
  icon: Icons.monitor_heart_rounded,
  color: AppColors.primary,
  builder: _builder,
);
