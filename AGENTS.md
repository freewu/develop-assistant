# AGENTS.md

给 AI 编码助手（以及人）看的项目约定。**动手前先读完这一页。**

## 提交与推送（必须遵守）

**每次开发任务完成后，必须执行 `git commit` 并 `git push` 到远程，不允许只留在本地。**
远程：`origin https://github.com/freewu/develop-assistant.git`，主分支 **`main`**。

流程：

```bash
flutter analyze                                      # 必须 0 issue
flutter test test/<涉及功能>_test.dart               # 只跑本次改动涉及的测试
git add -A
git commit -m "<type>: <一句话说明>"
git push origin main
```

要求：

- 日常开发提交前 `flutter analyze` 必须 0 issue，并只跑与本次改动相关的测试用例；
  **不需要每次都跑全量 `flutter test`**。
- 修改版本号（发版）时再跑全量 `flutter test`，必须全绿；并同步修改 `pubspec.yaml` 的 `version`、`lib/core/app_version.dart` 的 `kAppVersion` 与 `docs/assets/app.js` 顶部的 `APP_VERSION`。
- 每次修改版本号发版时，必须：
  1. 汇总本版本的更新内容，写成中文 GitHub Release 说明（按新增 / 修复 / 优化等分类，重点写用户可见变化）。
  2. 打并推送版本 tag（`v<版本号>`），触发 GitHub Actions 编译 **Windows / Linux / macOS / Android / iOS** 五个平台的产物并发布到对应 GitHub Release。
  3. 界面或数据规模有变化时重跑 `flutter test tool/screenshots/capture_test.dart` 更新官网截图，同步 `docs/index.html` 里的统计数字。
- 改动了原生平台代码时，至少验证 `flutter build windows --debug`（或对应目标平台）能构建。
- 提交信息用中文，遵循 `type: 说明` 形式（`feat` / `fix` / `chore` / `refactor` / `docs` / `test`）。
- 一个任务一个（或少数几个）逻辑提交，不要把无关改动混在一起。
- 不要提交构建产物：`build/`、`.dart_tool/`、`.idea/`、`tool/.cache/` 已在 `.gitignore` 中。
- 推送失败（网络 / 凭据）时不要把本地改动回滚，向用户说明并给出重试命令。

## 项目概况

Flutter 应用「开发助手」，四个 tab：**命令（速查）/ 工具 / 手册 / 设置**，全离线可用。

支持平台：`android` · `ios` · `windows` · `macos` · `linux`（**不含 web**）。

## 常用命令

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d windows
flutter build windows --debug
flutter build apk --debug
dart run flutter_launcher_icons        # 改完 assets/logo.jpg 后重新生成各平台图标
cp macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_64.png assets/tray/tray_icon.png  # 同步托盘图标（just icons 已包含）
python tool/fetch_commands.py --refresh  # 重新抓取命令数据（需要网络）
```

仓库根目录有 `Justfile`，上面这些都能用 `just` 跑（`just` 不带参数即列出全部
配方）：`just check`（格式 + 分析 + 测试）、`just windows`、`just android`
（借 `tool/pick_target.py` 自动挑第一个 Android 设备 / 模拟器）、
`just build-apk release`、`just ship "feat: 说明"`（check 过后 commit + push）。

## 代码地图

```
lib/
  main.dart / app.dart          入口与外壳（主题、语言注入）
  l10n/                         app_strings（通用）+ command_strings（命令页）+ handbook_strings（手册页），5 种语言
  models/command_models.dart    命令速查数据模型
  models/handbook_models.dart   手册 / 分区 / 页面 / 内容块数据模型
  services/command_store.dart   只读 SQLite 数据源（打包的 commands.db）
  services/handbook_store.dart  只读 SQLite 数据源（打包的 handbook.db）
  services/settings_store*.dart 设置持久化（IO / Web 两个实现，用条件导入）
  services/tray_service.dart    桌面端系统托盘 + 关窗收进托盘
  state/                        SettingsController、AppAppearance
  theme/app_theme.dart          深/浅两套 AppPalette，品牌色 kBrandGreen = #0C8918
  ui/commands/                  命令页、手册详情、图标映射、复制动作
  ui/handbook/                  手册页（卡片列表 → 单部手册左树右文阅读页，窄屏目录进抽屉）
    handbook_content.dart      正文渲染（段落 / 标题 / 列表 / 表格 / 代码块）
    handbook_syntax.dart       纯 Dart 代码高亮（Java / Python / PHP / C++ / C / C# / Go / Rust / React / Node.js / Vue / Angular / HTML 等）
    handbook_language_icon.dart 语言品牌图标（assets/handbook/*.png，按主题着色）
  ui/tools/                     内置工具：tools_page（网格 + 搜索）+ tool_catalog（kTools 汇总）
    codec/                      编解码分类（每个工具一个目录：<tool>_page / _lang / defined）
      codec_workbench.dart      输入 / 输出两栏的通用工作台（编码、解码、复制、清空）
      codec_strings.dart        编解码通用文案（5 种语言）
      base_x.dart               任意字母表的 Base-N 实现（Base58、BaseX 共用）
    crypto/                     加解密分类
      cipher_workbench.dart     统一的输入 / 输出 / 密钥 / IV / 模式选择工作台
      cipher_specs.dart         7 个算法的参数表（const CipherSpec）
      cipher_core.dart          纯算法层：模式 / 填充 / 编码，不依赖 Flutter
    hash/                       哈希分类
      hash_digest.dart          MD5 / SHA-1 / SHA-2 / SHA-3 / RipeMD-160 / SM3 纯算法
      keccak_core.dart          Keccak-f[1600] 海绵：SHA3 / SHAKE / 原始 Keccak
      hmac_digest.dart          8 种 HMAC 摘要
      hash_widgets.dart         哈希类结果行 / 大写开关 / 弱口令快捷填充
      hash_value/ sha3_hash/ keccak_hash/ hmac_hash/  各工具三件套
    network/                    网络工具分类（32 个工具）
      netaddr.dart              IPv4 / IPv6 / CIDR 解析、子网计算、范围合并与汇总等公共逻辑
      net_strings.dart          网络工具通用文案（5 种语言）
      net_widgets.dart          网络工具公共组件（表格 / 统计 / 按钮 / 提示）
      <tool>/                   32 个网络工具目录（每个：defined / <tool>_lang / <tool>_page / <tool>_strings / <tool>_core）
    value/                      值计算分类
      byte_utils.dart           HEX / UTF-8 字节解析与单字节格式化
      check_core.dart           BCC / LRC 算法
      crc_core.dart             55 种 CRC 参数表与参数化逐位引擎
      complement_core.dart      1~64 位原码 / 反码 / 补码（BigInt）
      ppi_core.dart             PPI / Pentile 计算与屏幕预设
      kdf_core.dart             PBKDF2 / Scrypt / HKDF 密钥派生（pointycastle）
      kdf_strings.dart          KDF 通用文案（PBKDF2 / Scrypt / HKDF）
      bcc_check/ lrc_check/ crc_check/ complement_calc/ ppi_calc/ pbkdf2_calc/ scrypt_calc/ hkdf_calc/  各工具三件套
    formatter/                  格式化分类（纯 Dart 逻辑 + 通用工作台）
      formatter_workbench.dart  统一输入 / 选项 / 操作按钮 / 输出工作台
      formatter_strings.dart    格式化通用文案（5 种语言）
      json_format.dart json5_codec.dart
      js_tokenize.dart js_format.dart js_obfuscate.dart
      xml_format.dart html_format.dart svg_format.dart sql_format.dart
      json_formatter/ json5_formatter/ js_formatter/ sql_formatter/
      xml_formatter/ html_formatter/ svg_formatter/  各工具三件套
  ui/widgets/filter_bar.dart    命令页 / 工具页筛选栏公共尺寸（40 高、分类下拉同宽）
  ui/widgets/tool_scaffold.dart 工具页公共外壳（AppBar + 居中限宽滚动区）
  ui/widgets/tool_controls.dart 工具页表单控件（单行输入 / 下拉 / 胶囊切换）
  ui/widgets/result_row.dart    结果行与卡片容器
  ui/settings_page.dart         设置页
assets/db/commands.db           构建期生成，勿手改
assets/db/handbook.db           手册数据库（w3schools + Java 8 / Java 27 + Ruby RDoc + Erlang ExDoc + Chrome Extensions API + VS Code Extension API，抓取生成，勿手改）
assets/handbook/                手册语言品牌图标（96px PNG，Java / PHP / Python / C++ / C / C# / Go / Rust / React / Node.js / Vue / Angular / Dart / Ruby / Erlang / Chrome / VS Code）
assets/tray/tray_icon.png       桌面端托盘图标
assets/tray/menu/               托盘右键菜单项图标（32px 透明底 PNG）
third_party/sqlite/             SQLite amalgamation（构建期编译，离线可构建）
tool/fetch_commands.py          生成 commands.db 的抓取脚本
tool/fetch_handbook.py          生成 handbook.db 的抓取脚本（w3schools + Oracle Java 8 / Java SE 27 API + docs.ruby-lang.org RDoc + erlang.org ExDoc + developer.chrome.google.cn 扩展 API + code.visualstudio.com Extension API）
tool/handbook_examples.json     手册参考条目（类 / 方法 / 函数 / 属性）的使用示例代码，抓取时注入
tool/pick_target.py             从 flutter --machine 输出里挑设备 / AVD（Justfile 用）
tool/screenshots/capture_test.dart  官网截图生成器（flutter test 跑，写入 docs/assets/screenshots/）
docs/                          项目官网（GitHub Pages，纯静态；五语言文案在 docs/assets/i18n/，见 docs/README.md）
Justfile                        常用命令封装（just check / just ship …）
```

## 硬约定

- **配色**：所有颜色从 `AppColors`（`lib/theme/app_theme.dart`）取，不要在组件里写死色值；
  品牌绿 `#0C8918`，深色主题用其加亮版本 `#3ECF5B`。
- **文案**：所有用户可见文案走 `l10n`（`strings` / `ct`），新增文案要同时补齐 5 种语言；
  工具卡片的名字与卖点放在各自的 `<tool>_lang.dart`，编解码通用骨架文字在 `codec_strings.dart`。
- **官网**：`docs/` 是 GitHub Pages 站点（`https://freewu.github.io/develop-assistant/`），
  改文案要同时补齐 `docs/assets/i18n/` 下 zh-CN / zh-TW / en / ja / es 五份语言包；
  截图用 `flutter test tool/screenshots/capture_test.dart` 重新生成，不要手改 PNG。
- **新增工具**：新建 `lib/ui/tools/<分类>/<tool>/`（`<tool>_page.dart`、`<tool>_lang.dart`、
  `defined.dart` 三件套），再在 `tool_catalog.dart` 的 `kTools` 里追加一行；纯算法单独放
  一个文件，不依赖 Flutter，方便在 `test/codec_test.dart` 里直接单测。
  `defined.dart` 里的 `category:` 决定工具页归到哪一组（`ToolCategory`），新增分类要同时补
  5 种语言的分类名（`app_strings.dart` 的 `toolsCategory*`）。
- **SQLite**：`package:sqlite3` 用仓库内源码编译（`pubspec.yaml` 的 `hooks.user_defines`），
  **不要**换回 `sqlite3_flutter_libs`，也不要让构建时去 GitHub 下预编译二进制（本机访问超时）。
- **数据源**：命令数据只由 `tool/fetch_commands.py` 生成，界面上不展示数据来源链接。
  分类页没收但要并进速查库的工具页写进脚本顶部的 `EXTRA_SHEETS`（`slug → 领域 key`，
  目前只有 `adb-commands → system`）；这类「表格 + 前端分页」页面首屏只有 10 条，
  脚本会去页面自己的 JS chunk 里挖整张表。
- **测试**：改命令页 / 数据层 / 主题时同步更新 `test/` 下用例；UI 测试用 1280x900 视口，
  分类筛选条需 `dragUntilVisible` 才能滚到靠后的 chip；新增编解码算法请把参考向量加到
  `test/codec_test.dart`（向量多取自 magic-tools 源码注释）；改手册高亮逻辑跑
  `test/handbook_syntax_test.dart`。窄屏头部布局改动后跑
  `test/commands_page_test.dart` 里那条 360 宽 × 字号 1.0/1.3/1.6 × 5 语言的溢出用例。
- **依赖**：新增依赖前先确认离线可用（`flutter pub get --offline`）；`pubspec.lock` 已纳入版本管理。
  目前除 Flutter 外只有 `sqlite3`、`web`、`crypto`（HMAC）、`pointycastle` + `asn1lib`
  （加解密类工具的分组密码与 RSA 密钥解析、哈希类工具的 MD5 / SHA / RipeMD 摘要）、`tray_manager` + `window_manager`
  （桌面端系统托盘；共用 `nativeapi` C++ 核心，由 Dart build hook 从源码编译，不联网下载）。
  `tray_manager` / `window_manager` 需保持 `0.9.x` / `0.7.x`（要求 Dart ≥ 3.14 / Flutter ≥ 3.50），
  与 CI 的 Flutter 3.50.4 保持一致。

## 环境备忘（本机 Windows）

- Flutter：`/d/flutter/bin/flutter`（3.50.4 / Dart 3.14.4）。
- Flutter 更新 Dart SDK 时 `bin/internal/update_dart_sdk.ps1` 会用 `7z` 解压，但 PATH 里的
  `D:\env\cygwin64\bin\7z` 在 PowerShell 管道下不可用；可手动 `unzip` 下载好的
  `bin/cache/dart-sdk-windows-x64.zip` 到 `bin/cache/dart-sdk`，并把 `bin/cache/engine.stamp`
  内容写入 `bin/cache/engine-dart-sdk.stamp`。
- Flutter 3.50 下 `flutter analyze` 会把 `package:flutter/material.dart` 报为弃用（建议
  `package:material_ui/material_ui.dart`），迁移前属已知 info。
- `services.gradle.org`、GitHub 下载均不稳定：Gradle 用本地缓存里的 `-bin` 分发
  （`android/gradle/wrapper/gradle-wrapper.properties`），SQLite 用仓库内源码。
- 首次 `flutter build apk` 很慢（Gradle 依赖），耐心或先跑一次预热。
- macOS / iOS 构建需要 macOS + Xcode，本机无法验证。
