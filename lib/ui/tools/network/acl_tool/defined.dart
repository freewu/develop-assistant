import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'acl_tool_lang.dart';
import 'acl_tool_page.dart';

Widget _builder(BuildContext context) => const AclToolPage();

ToolInfo get aclTool => ToolInfo(
  id: 'acl_tool',
  category: ToolCategory.network,
  lang: kAclToolLang,
  icon: Icons.shield_outlined,
  color: AppColors.secondary,
  builder: _builder,
);
