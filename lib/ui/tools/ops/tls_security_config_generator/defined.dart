import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'tls_security_config_generator_lang.dart';
import 'tls_security_config_generator_page.dart';

Widget _builder(BuildContext context) => const TlsSecurityConfigGeneratorPage();

ToolInfo get tlsSecurityConfigGeneratorTool => ToolInfo(
  id: 'tls_security_config_generator',
  category: ToolCategory.ops,
  lang: kTlsSecurityConfigGeneratorLang,
  icon: Icons.lock_rounded,
  color: AppColors.primary,
  builder: _builder,
);
