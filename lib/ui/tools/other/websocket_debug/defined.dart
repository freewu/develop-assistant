import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'ws_lang.dart';
import 'ws_page.dart';

Widget _builder(BuildContext context) => const WsDebugPage();

ToolInfo get wsDebugTool => ToolInfo(
  id: 'websocket_debug',
  category: ToolCategory.other,
  lang: kWsDebugLang,
  icon: Icons.cable_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
