import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'bcrypt_calc_lang.dart';
import 'bcrypt_calc_page.dart';

Widget _builder(BuildContext context) => const BcryptCalcPage();

/// 「BCrypt」的工具卡片元数据。
ToolInfo get bcryptCalcTool => ToolInfo(
  id: 'bcrypt-calc',
  category: ToolCategory.value,
  lang: kValueBcryptCalcLang,
  icon: Icons.lock_rounded,
  color: AppColors.orange,
  builder: _builder,
);
