import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'scrypt_calc_lang.dart';
import 'scrypt_calc_page.dart';

Widget _builder(BuildContext context) => const ScryptCalcPage();

/// 「Scrypt 派生密钥」的工具卡片元数据。
ToolInfo get scryptCalcTool => ToolInfo(
  id: 'scrypt-calc',
  category: ToolCategory.value,
  lang: kValueScryptCalcLang,
  icon: Icons.lock_open_rounded,
  color: AppColors.orange,
  builder: _builder,
);
