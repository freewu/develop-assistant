import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'subnet_bits_lang.dart';
import 'subnet_bits_page.dart';

Widget _builder(BuildContext context) => const SubnetBitsPage();

ToolInfo get subnetBitsTool => ToolInfo(
  id: 'subnet_bits',
  category: ToolCategory.network,
  lang: kSubnetBitsLang,
  icon: Icons.grid_on_rounded,
  color: AppColors.violet,
  builder: _builder,
);
