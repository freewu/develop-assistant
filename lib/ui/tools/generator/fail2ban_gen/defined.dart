import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'fail2ban_lang.dart';
import 'fail2ban_page.dart';

Widget _builder(BuildContext context) => const Fail2banPage();

ToolInfo get fail2banGenTool => ToolInfo(
  id: 'fail2ban_gen',
  category: ToolCategory.generator,
  lang: kFail2banLang,
  icon: Icons.shield_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
