import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'docker_daemon_json_generator_lang.dart';
import 'docker_daemon_json_generator_page.dart';

Widget _builder(BuildContext context) => const DockerDaemonJsonGeneratorPage();

ToolInfo get dockerDaemonJsonGeneratorTool => ToolInfo(
  id: 'docker_daemon_json_generator',
  category: ToolCategory.ops,
  lang: kDockerDaemonJsonGeneratorLang,
  icon: Icons.dns_rounded,
  color: AppColors.primary,
  builder: _builder,
);
