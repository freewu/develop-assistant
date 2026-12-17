import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'wildcard_mask_lang.dart';
import 'wildcard_mask_page.dart';

Widget _builder(BuildContext context) => const WildcardMaskPage();

ToolInfo get wildcardMaskTool => ToolInfo(
  id: 'wildcard_mask',
  category: ToolCategory.network,
  lang: kWildcardMaskLang,
  icon: Icons.masks_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
