import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'cidr_overlap_lang.dart';
import 'cidr_overlap_page.dart';

Widget _builder(BuildContext context) => const CidrOverlapPage();

ToolInfo get cidrOverlapTool => ToolInfo(
  id: 'cidr_overlap',
  category: ToolCategory.network,
  lang: kCidrOverlapLang,
  icon: Icons.warning_amber_rounded,
  color: AppColors.warning,
  builder: _builder,
);
