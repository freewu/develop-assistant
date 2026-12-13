import 'package:flutter/material.dart';

import '../../../state/settings_controller.dart';
import '../widgets/tool_tab_setting.dart';
import 'scaffold_strings.dart';

/// 「脚手架」的设置项：打开时默认展示哪个 tab（外架 / 里架 / 满堂架）。
///
/// 存在 `scaffold.tab`；改完会清掉草稿里记住的 tab，这样下次进来就是新默认值。
class ScaffoldSetting extends StatelessWidget {
  const ScaffoldSetting({super.key, required this.controller});

  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    final s = scaffoldStrings;
    return ToolTabSetting(
      toolId: 'scaffold',
      labels: [s.tabExterior, s.tabInterior, s.tabFullHall],
      controller: controller,
    );
  }
}
