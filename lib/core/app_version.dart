/// 应用版本号，与 `pubspec.yaml` 的 `version` 保持一致。
const String kAppVersion = '1.0.0';

/// 托盘悬停提示与右键菜单里的「应用名 + 版本」。
String appTitleWithVersion(String appTitle) => '$appTitle v$kAppVersion';
