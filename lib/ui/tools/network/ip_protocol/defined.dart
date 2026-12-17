import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'ip_protocol_lang.dart';
import 'ip_protocol_page.dart';

Widget _builder(BuildContext context) => const IpProtocolPage();

ToolInfo get ipProtocolTool => ToolInfo(
  id: 'ip_protocol',
  category: ToolCategory.network,
  lang: kIpProtocolLang,
  icon: Icons.receipt_long_rounded,
  color: AppColors.violet,
  builder: _builder,
);
