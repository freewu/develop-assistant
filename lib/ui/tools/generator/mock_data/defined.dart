import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'mock_data_lang.dart';
import 'mock_data_page.dart';

Widget _builder(BuildContext context) => const MockDataPage();

/// 「数据生成」的工具卡片元数据。
ToolInfo get mockDataTool => ToolInfo(
  id: 'mock_data',
  category: ToolCategory.generator,
  lang: kMockDataLang,
  icon: Icons.dataset_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
