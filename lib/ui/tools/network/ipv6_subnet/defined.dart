import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'ipv6_subnet_lang.dart';
import 'ipv6_subnet_page.dart';

Widget _builder(BuildContext context) => const Ipv6SubnetPage();

ToolInfo get ipv6SubnetTool => ToolInfo(
  id: 'ipv6_subnet',
  category: ToolCategory.network,
  lang: kIpv6SubnetLang,
  icon: Icons.public_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
