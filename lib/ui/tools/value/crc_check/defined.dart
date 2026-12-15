import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'crc_check_lang.dart';
import 'crc_check_page.dart';

Widget _builder(BuildContext context) => const CrcCheckPage();

/// 「CRC 校验」的工具卡片元数据。
ToolInfo get crcCheckTool => ToolInfo(
  id: 'crc-check',
  category: ToolCategory.value,
  lang: kValueCrcCheckLang,
  icon: Icons.verified_rounded,
  color: AppColors.violet,
  builder: _builder,
);
