import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'sshd_lang.dart';
import 'sshd_page.dart';

Widget _builder(BuildContext context) => const SshdGenPage();

ToolInfo get sshdGenTool => ToolInfo(
  id: 'sshd_gen',
  category: ToolCategory.ops,
  lang: kSshdGenLang,
  icon: Icons.vpn_key_rounded,
  color: AppColors.violet,
  builder: _builder,
);
