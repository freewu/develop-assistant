import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'mask_binary_lang.dart';
import 'mask_binary_page.dart';

Widget _builder(BuildContext context) => const MaskBinaryPage();

ToolInfo get maskBinaryTool => ToolInfo(
  id: 'mask_binary',
  category: ToolCategory.network,
  lang: kMaskBinaryLang,
  icon: Icons.view_week_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
