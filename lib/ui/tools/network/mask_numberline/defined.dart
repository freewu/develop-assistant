import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'mask_numberline_lang.dart';
import 'mask_numberline_page.dart';

Widget _builder(BuildContext context) => const MaskNumberlinePage();

ToolInfo get maskNumberlineTool => ToolInfo(
  id: 'mask_numberline',
  category: ToolCategory.network,
  lang: kMaskNumberlineLang,
  icon: Icons.linear_scale_rounded,
  color: AppColors.orange,
  builder: _builder,
);
