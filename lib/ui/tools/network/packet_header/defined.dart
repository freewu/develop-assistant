import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'packet_header_lang.dart';
import 'packet_header_page.dart';

Widget _builder(BuildContext context) => const PacketHeaderPage();

ToolInfo get packetHeaderTool => ToolInfo(
  id: 'packet_header',
  category: ToolCategory.network,
  lang: kPacketHeaderLang,
  icon: Icons.layers_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
