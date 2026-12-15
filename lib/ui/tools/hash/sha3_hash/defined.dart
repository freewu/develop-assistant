import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'sha3_hash_lang.dart';
import 'sha3_hash_page.dart';

Widget _builder(BuildContext context) => const Sha3HashPage();

/// 「SHA3 / SHAKE 哈希」的工具卡片元数据。
ToolInfo get sha3HashTool => ToolInfo(
  id: 'sha3-hash',
  category: ToolCategory.hash,
  lang: kSha3HashLang,
  icon: Icons.scatter_plot_rounded,
  color: AppColors.primary,
  builder: _builder,
);
