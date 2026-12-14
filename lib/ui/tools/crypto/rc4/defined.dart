import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'rc4_lang.dart';
import 'rc4_page.dart';

Widget _builder(BuildContext context) => const Rc4Page();

/// 「RC4 加解密」的工具卡片元数据。
ToolInfo get rc4Tool => ToolInfo(
  id: 'rc4',
  category: ToolCategory.crypto,
  lang: kRc4Lang,
  icon: Icons.bolt_rounded,
  color: AppColors.warning,
  builder: _builder,
);
