import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'ssh_key_lang.dart';
import 'ssh_key_page.dart';

Widget _builder(BuildContext context) => const SshKeyGenPage();

ToolInfo get sshKeyGenTool => ToolInfo(
  id: 'ssh_key_gen',
  category: ToolCategory.ops,
  lang: kSshKeyGenLang,
  icon: Icons.key_rounded,
  color: AppColors.violet,
  builder: _builder,
);
