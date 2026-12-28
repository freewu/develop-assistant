import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'k8s_resource_lang.dart';
import 'k8s_resource_page.dart';

Widget _builder(BuildContext context) => const K8sResourcePage();

ToolInfo get k8sResourceCalcTool => ToolInfo(
  id: 'k8s_resource_calc',
  category: ToolCategory.other,
  lang: kK8sResourceLang,
  icon: Icons.hub_rounded,
  color: AppColors.orange,
  builder: _builder,
);
