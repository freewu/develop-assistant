import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'jwt_lang.dart';
import 'jwt_page.dart';

Widget _builder(BuildContext context) => const JwtPage();

/// 「JWT 解析」的工具卡片元数据。
ToolInfo get jwtTool => ToolInfo(
  id: 'jwt',
  category: ToolCategory.codec,
  lang: kJwtLang,
  icon: Icons.vpn_key_rounded,
  color: AppColors.warning,
  builder: _builder,
);
