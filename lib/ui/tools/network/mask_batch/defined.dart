import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'mask_batch_lang.dart';
import 'mask_batch_page.dart';

Widget _builder(BuildContext context) => const MaskBatchPage();

ToolInfo get maskBatchTool => ToolInfo(
  id: 'mask_batch',
  category: ToolCategory.network,
  lang: kMaskBatchLang,
  icon: Icons.swap_horiz_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
