import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'mtu_fragment_lang.dart';
import 'mtu_fragment_page.dart';

Widget _builder(BuildContext context) => const MtuFragmentPage();

ToolInfo get mtuFragmentTool => ToolInfo(
  id: 'mtu_fragment',
  category: ToolCategory.network,
  lang: kMtuFragmentLang,
  icon: Icons.content_cut_rounded,
  color: AppColors.orange,
  builder: _builder,
);
