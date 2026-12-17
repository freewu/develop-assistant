import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'ipam_lang.dart';
import 'ipam_page.dart';

Widget _builder(BuildContext context) => const IpamPage();

ToolInfo get ipamTool => ToolInfo(
  id: 'ipam',
  category: ToolCategory.network,
  lang: kIpamLang,
  icon: Icons.storage_rounded,
  color: AppColors.violet,
  builder: _builder,
);
