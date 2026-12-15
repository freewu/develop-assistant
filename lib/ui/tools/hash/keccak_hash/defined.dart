import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'keccak_hash_lang.dart';
import 'keccak_hash_page.dart';

Widget _builder(BuildContext context) => const KeccakHashPage();

/// 「Keccak 哈希」的工具卡片元数据。
ToolInfo get keccakHashTool => ToolInfo(
  id: 'keccak-hash',
  category: ToolCategory.hash,
  lang: kKeccakHashLang,
  icon: Icons.grid_on_rounded,
  color: AppColors.orange,
  builder: _builder,
);
