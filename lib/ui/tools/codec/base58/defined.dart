import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'base58_lang.dart';
import 'base58_page.dart';

Widget _builder(BuildContext context) => const Base58Page();

/// 「Base58 编解码」的工具卡片元数据。
ToolInfo get base58Tool => ToolInfo(
  id: 'base58',
  category: ToolCategory.codec,
  lang: kBase58Lang,
  icon: Icons.tag_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
