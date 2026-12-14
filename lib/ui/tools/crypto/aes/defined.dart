import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'aes_lang.dart';
import 'aes_page.dart';

Widget _builder(BuildContext context) => const AesPage();

/// 「AES 加解密」的工具卡片元数据。
ToolInfo get aesTool => ToolInfo(
  id: 'aes',
  category: ToolCategory.crypto,
  lang: kAesLang,
  icon: Icons.lock_rounded,
  color: AppColors.primary,
  builder: _builder,
);
