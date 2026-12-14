# 开发者助手 (develop-assistant)

使用 Flutter 开发的开发者助手：**命令速查** + 内置工具 + 设置，全部离线可用。

## 功能

- **命令**（首页）：把 [tool.geek.cab 命令速查](https://tool.geek.cab/category/cheatsheet) 的内容离线内置，共
  **90 部手册 · 13454 条命令**，覆盖 13 个领域（系统与 Shell、文本处理、网络诊断、压测、容器与 Kubernetes、
  Web 服务与负载均衡、数据库、消息队列、存储与对象存储、监控与可观测、CI/CD 与 IaC、安全与证书、虚拟化）。
  - 顶部搜索框在**全部**手册的命令与说明里检索，结果带出处（手册 · 分组）。
  - 领域筛选条按分类缩小范围。
  - 手册详情页：分组折叠浏览、页内搜索、点击整行或右侧按钮一键复制；
    另有「常用组合」「常见问题 / 实战要点」「关于」等卡片。
- **工具**：开发者小工具（先迁入**编解码**、**加解密**两类），列表页支持搜索。
  工程计算类工具已整体移除，新工具按分类逐个迁入。
- **设置**：主题模式（跟随系统 / 浅色 / 深色）、界面语言（简中 / 繁中 / 英 / 日 / 西）、
  命令数据规模与生成日期、关于与仓库链接。

## 支持平台

`android` · `ios` · `windows` · `macos` · `linux`

## 目录结构

```
lib/
  app.dart                 应用外壳（主题、语言、全局入口）
  main.dart                入口，支持 ?page= / ?sheet= / ?tool= / ?theme= / ?lang= 启动参数
  l10n/                    界面文案（app_strings 通用、command_strings 命令页）
  models/command_models.dart      命令速查的数据模型
  services/command_store.dart     内置 SQLite 数据源（只读查询）
  services/settings_store*.dart   本地设置存储（桌面/移动写文件）
  state/                   设置控制器、外观刷新通知
  theme/app_theme.dart     深/浅两套配色，品牌色 #0C8918
  ui/commands/             命令页（列表、详情、图标映射、复制动作）
  ui/tools/                工具页外壳与各内置工具（目录 = 分类，含逻辑与多语言文案）
  ui/settings_page.dart    设置页
assets/
  db/commands.db           命令速查数据库（构建期生成，勿手改）
  logo.jpg                 应用图标源文件
third_party/sqlite/        SQLite amalgamation 源码（构建期编译，离线可构建）
tool/
  fetch_commands.py        生成 assets/db/commands.db 的抓取脚本
```

## 命令数据

数据库在构建期生成，运行时只读：先由 `tool/fetch_commands.py` 抓取并解析站点页面，
写入 `assets/db/commands.db`（表：`meta`、`category`、`cheatsheet`、`command_group`、
`command`、`recipe`、`faq`、`highlight`），App 启动时把该资产复制到临时目录后以只读方式打开。

重新生成数据：

```bash
python tool/fetch_commands.py --refresh   # 重新抓取（缓存在 tool/.cache/pages/）
python tool/fetch_commands.py             # 用缓存重新生成数据库
```

## SQLite 的编译方式

`package:sqlite3` v3 用 Dart hooks 提供原生库，默认会在构建时从 GitHub 下载预编译二进制。
本项目改为**用仓库内自带的源码编译**（见 `pubspec.yaml` 的 `hooks.user_defines`），
好处是离线可构建、各平台版本一致：

```yaml
hooks:
  user_defines:
    sqlite3:
      source: source
      path: third_party/sqlite/sqlite3.c
```

升级 SQLite 只需用新的 [amalgamation](https://www.sqlite.org/download.html) 覆盖
`third_party/sqlite/sqlite3.c` 与 `sqlite3.h`（当前 3.55.0）。

## 应用图标

图标源文件是 `assets/logo.jpg`，改动后重新生成各平台图标：

```bash
dart run flutter_launcher_icons
```

## 开发

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d windows      # 或 -d macos / -d linux / Android、iOS 设备
```

也可以用仓库自带的 [Justfile](Justfile) 跑同样的步骤（需要 `just`，`just` 不带参数会列出全部命令）：

```bash
just check                  # 格式 + 分析 + 测试
just windows                # 等同 flutter run -d windows
just android                # 自动挑第一个 Android 设备 / 模拟器
just build-apk release      # 构建 release APK
just ship "feat: 改了什么"  # check 通过后 commit + push 到 origin/main
```

## 许可

见 [LICENSE](LICENSE)。
