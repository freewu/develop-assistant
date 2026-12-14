import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'rc2_lang.dart';
import 'rc2_page.dart';

Widget _builder(BuildContext context) => const Rc2Page();

/// 「RC2 加解密」的工具卡片元数据。
ToolInfo get rc2Tool => ToolInfo(
  id: 'rc2',
  category: ToolCategory.crypto,
  lang: kRc2Lang,
  icon: Icons.vpn_key_rounded,
  color: AppColors.violet,
  builder: _builder,
);
