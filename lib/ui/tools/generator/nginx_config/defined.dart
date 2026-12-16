import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'nginx_config_lang.dart';
import 'nginx_config_page.dart';

Widget _builder(BuildContext context) => const NginxConfigPage();

ToolInfo get nginxConfigTool => ToolInfo(
  id: 'nginx_config',
  category: ToolCategory.generator,
  lang: kNginxConfigLang,
  icon: Icons.dns_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
