import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'pomodoro_lang.dart';
import 'pomodoro_page.dart';

Widget _builder(BuildContext context) => const PomodoroPage();

ToolInfo get pomodoroTool => ToolInfo(
  id: 'pomodoro',
  category: ToolCategory.other,
  lang: kPomodoroLang,
  icon: Icons.timer_rounded,
  color: AppColors.orange,
  builder: _builder,
);
