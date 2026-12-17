# 官网截图生成器

`docs/assets/screenshots/` 下的应用截图由 `tool/screenshots/capture_test.dart` 生成：

```bash
flutter test tool/screenshots/capture_test.dart
```

脚本用 `flutter_test` 以 1280×900 渲染真实界面（字体加载系统里的 Noto Sans SC 与
Consolas，否则测试环境默认字体是 Ahem，中文会变方块），把 PNG 直接写到
`docs/assets/screenshots/`。只在更新官网截图时手工运行，不参与日常 `flutter test`。

字体目录写死为 Windows 的 `C:\Windows\Fonts`（另附几个 Linux / macOS 常见路径），
换机器时改文件顶部的 `_fontDirs`。
