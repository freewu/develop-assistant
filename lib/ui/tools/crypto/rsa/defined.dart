import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'rsa_lang.dart';
import 'rsa_page.dart';

Widget _builder(BuildContext context) => const RsaPage();

/// 「RSA 加解密」的工具卡片元数据。
ToolInfo get rsaTool => ToolInfo(
  id: 'rsa',
  category: ToolCategory.crypto,
  lang: kRsaLang,
  icon: Icons.vpn_key_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
