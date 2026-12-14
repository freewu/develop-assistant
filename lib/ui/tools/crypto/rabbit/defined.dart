import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'rabbit_lang.dart';
import 'rabbit_page.dart';

Widget _builder(BuildContext context) => const RabbitPage();

/// 「Rabbit 加解密」的工具卡片元数据。
ToolInfo get rabbitTool => ToolInfo(
  id: 'rabbit',
  category: ToolCategory.crypto,
  lang: kRabbitLang,
  icon: Icons.cruelty_free_rounded,
  color: AppColors.warning,
  builder: _builder,
);
