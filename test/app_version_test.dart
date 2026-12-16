import 'dart:io';

import 'package:develop_assistant/core/app_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('应用版本号与 pubspec.yaml 保持一致', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull);
    expect(match!.group(1), kAppVersion);
  });

  test('托盘展示应用名与版本号', () {
    expect(appTitleWithVersion('开发助手'), '开发助手 v$kAppVersion');
    expect(appTitleWithVersion('Developer Assistant'), contains(kAppVersion));
  });
}
