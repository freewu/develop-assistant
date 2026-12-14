import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'gzip_lang.dart';
import 'gzip_page.dart';

Widget _builder(BuildContext context) => const GzipPage();

/// 「Gzip 压缩」的工具卡片元数据。
ToolInfo get gzipTool => ToolInfo(
  id: 'gzip',
  category: ToolCategory.codec,
  lang: kGzipLang,
  icon: Icons.archive_rounded,
  color: AppColors.violet,
  builder: _builder,
);
