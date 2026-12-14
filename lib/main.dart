import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'l10n/app_language.dart';
import 'services/tray_service.dart';
import 'state/settings_controller.dart';

void main() {
  // 要在读系统语言之前初始化绑定，否则拿不到 platformDispatcher。
  WidgetsFlutterBinding.ensureInitialized();
  // 首次启动跟随系统语言，之后以设置页里存的为准。
  final settings = SettingsController(
    language: AppLanguage.fromLocale(
      WidgetsBinding.instance.platformDispatcher.locale,
    ),
  );
  runApp(DevelopAssistantApp(settings: settings));
  // 桌面端挂系统托盘（关窗收进托盘）；移动端与测试环境里什么也不做。
  unawaited(TrayService.start(settings));
}
