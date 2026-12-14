import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'xtea_lang.dart';
import 'xtea_page.dart';

Widget _builder(BuildContext context) => const XteaPage();

/// 「XTEA 加解密」的工具卡片元数据。
ToolInfo get xteaTool => ToolInfo(
  id: 'xtea',
  category: ToolCategory.crypto,
  lang: kXteaLang,
  icon: Icons.extension_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
