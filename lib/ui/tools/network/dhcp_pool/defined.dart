import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'dhcp_pool_lang.dart';
import 'dhcp_pool_page.dart';

Widget _builder(BuildContext context) => const DhcpPoolPage();

ToolInfo get dhcpPoolTool => ToolInfo(
  id: 'dhcp_pool',
  category: ToolCategory.network,
  lang: kDhcpPoolLang,
  icon: Icons.cloud_upload_outlined,
  color: AppColors.secondary,
  builder: _builder,
);
