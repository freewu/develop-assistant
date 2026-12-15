import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'hmac_hash_lang.dart';
import 'hmac_hash_page.dart';

Widget _builder(BuildContext context) => const HmacHashPage();

/// 「HMAC 计算」的工具卡片元数据。
ToolInfo get hmacHashTool => ToolInfo(
  id: 'hmac-hash',
  category: ToolCategory.hash,
  lang: kHmacHashLang,
  icon: Icons.key_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
