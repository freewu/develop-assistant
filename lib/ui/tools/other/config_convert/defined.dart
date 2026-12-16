import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'config_convert_lang.dart';
import 'config_convert_page.dart';

Widget _builder(BuildContext context) => const ConfigConvertPage();

/// 「配置转换」的工具卡片元数据。
ToolInfo get configConvertTool => ToolInfo(
  id: 'config_convert',
  category: ToolCategory.other,
  lang: kConfigConvertLang,
  icon: Icons.sync_alt_rounded,
  color: AppColors.warning,
  builder: _builder,
);
