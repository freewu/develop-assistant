import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'chacha20_lang.dart';
import 'chacha20_page.dart';

Widget _builder(BuildContext context) => const Chacha20Page();

/// 「ChaCha20 加解密」的工具卡片元数据。
ToolInfo get chacha20Tool => ToolInfo(
  id: 'chacha20',
  category: ToolCategory.crypto,
  lang: kChacha20Lang,
  icon: Icons.water_drop_rounded,
  color: AppColors.error,
  builder: _builder,
);
