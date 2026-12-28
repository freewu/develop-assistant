# develop-assistant —— 开发助手（命令速查 + 工具 + 设置）
#
#   常用：just check · just test · just windows · just build-windows
#   列表：直接执行 just（不带参数）
#   提交：just ship "feat: 改了什么"（自动 analyze + test + commit + push）
#   在 WSL 中会自动通过 cmd.exe 调用 Windows 侧的 flutter / dart

set shell := ["bash", "-uc"]
# Windows 上用 Git Bash 的 sh（勿用 bash：PATH 里的 bash.exe 通常是 WSL 的，
# 那样会以 Linux 路径执行 flutter 的 shell 脚本而报 $'\r' 错误）
set windows-shell := ["sh", "-uc"]

# 项目根目录、远程与主分支
root := justfile_directory()
remote := "origin"
branch := "main"

# ---------------------------------------------------------------- 运行环境
# WSL 里 flutter 是 Windows 程序，需要经 cmd.exe 执行；这里把两种平台统一成
# 一个可直接在 bash 中使用的命令。
wsl := if os() == "linux" {
  `grep -qi microsoft /proc/version 2>/dev/null && echo 1 || echo 0`
} else {
  "0"
}
# 在 WSL 中把当前目录换算成 Windows 路径后再调用可执行文件；Windows 原生
# shell 里交给 cmd 走 flutter.bat：flutter 本身是带 `#!/usr/bin/env bash` 的
# shell 脚本，而 PATH 里排在前面的往往是 Cygwin / MSYS 的 sh，它们的 `bash`
# 可能指向 WSL 的 bash.exe，于是报 “/cygdrive/…/flutter: No such file or
# directory”。走 cmd 就只执行 flutter.bat，不再看 shell 的脸色。
flutter := if wsl == "1" {
  '_fl() { WSLENV="JAVA_HOME:ANDROID_HOME:ANDROID_SDK_ROOT:${WSLENV:-}" cmd.exe /c "cd /d $(wslpath -w "$PWD") && flutter $*"; }; _fl'
} else if os() == "windows" {
  "cmd.exe /c flutter"
} else {
  "flutter"
}
# dart 同理：`D:\flutter\bin\dart` 也是带 shebang 的 shell 脚本
dart := if wsl == "1" {
  '_dt() { cmd.exe /c "cd /d $(wslpath -w "$PWD") && dart $*"; }; _dt'
} else if os() == "windows" {
  "cmd.exe /c dart"
} else {
  "dart"
}
python := if os() == "windows" { "python" } else { "python3" }
# just dev 使用的桌面端目标：Windows 用 windows，macOS 用 macos，其它平台留空。
dev_target := if os() == "windows" { "windows" } else if os() == "macos" { "macos" } else { "" }

# ---------------------------------------------------------------- 默认
# 列出全部命令
default:
    @just --list

# ---------------------------------------------------------------- 开发
# 拉取依赖（flutter pub get）
[group('开发')]
deps:
    @{{flutter}} pub get

# 升级依赖（flutter pub upgrade）
[group('开发')]
upgrade:
    @{{flutter}} pub upgrade

# 运行应用，可附加参数：just run -d windows
[group('开发')]
run *args:
    @{{flutter}} run {{args}}

# 按当前系统启动桌面端调试（Windows → windows，macOS → macos）
[group('开发')]
dev *args:
    @[ -n "{{dev_target}}" ] || { \
      echo "✗ just dev 仅支持 Windows / macOS。"; \
      echo "  Linux 请用 just linux；Android / iOS 请用 just android / just ios。"; \
      exit 1; }; \
      echo "  调试目标：{{dev_target}}"; \
      {{flutter}} run -d {{dev_target}} {{args}}

# 在 Windows 桌面上调试
[group('开发')]
windows:
    @{{flutter}} run -d windows

# 在 macOS 桌面上调试（需 macOS + Xcode）
[group('开发')]
macos:
    @{{flutter}} run -d macos

# 在 Linux 桌面上调试（需 GTK 开发依赖）
[group('开发')]
linux:
    @{{flutter}} run -d linux

# 在 Android 设备 / 模拟器上调试（自动选中第一个 Android 目标）
[group('开发')]
android:
    @id=$({{flutter}} devices --machine | {{python}} tool/pick_target.py device); \
      [ -n "$id" ] || { \
        echo "✗ 没有检测到 Android 设备或模拟器。"; \
        echo "  · 真机：打开「开发者选项 → USB 调试」，插入后允许本机调试"; \
        echo "  · 模拟器：先 flutter emulators --launch <名字>，再回来运行 just android"; \
        exit 1; }; \
      echo "  目标设备：$id"; \
      {{flutter}} run -d "$id"

# 在 iOS 设备 / 模拟器上调试（需 macOS + Xcode）
[group('开发')]
ios:
    @{{flutter}} run -d ios

# 启动 Android 模拟器（默认第一个 AVD）
[group('开发')]
emulator avd="":
    @id={{avd}}; \
      [ -n "$id" ] || id=$({{flutter}} emulators --machine | {{python}} tool/pick_target.py emulator); \
      [ -n "$id" ] || { echo "✗ 没有可用的 AVD：先看 flutter emulators"; exit 1; }; \
      echo "  启动模拟器：$id"; \
      {{flutter}} emulators --launch "$id"

# 列出可用设备
[group('开发')]
devices:
    @{{flutter}} devices

# 查看环境诊断
[group('开发')]
doctor:
    @{{flutter}} doctor

# ---------------------------------------------------------------- 质量
# 静态分析（flutter analyze，必须 0 issue）
[group('质量')]
analyze:
    @{{flutter}} analyze

# 格式化源码（dart format）
[group('质量')]
fmt:
    @{{dart}} format lib test

# 检查格式（不修改文件，CI 用）
[group('质量')]
fmt-check:
    @{{dart}} format --output=none --set-exit-if-changed lib test

# 全部测试，可按名称过滤：just test 搜索
[group('质量')]
test filter="":
    @{{flutter}} test {{ if filter == "" { "" } else { "--name '" + filter + "'" } }}

# 数据层测试（SQLite 查询、LIKE 转义）
[group('质量')]
test-store:
    @{{flutter}} test test/command_store_test.dart

# 命令页 UI 测试（列表、搜索、空态）
[group('质量')]
test-ui:
    @{{flutter}} test test/commands_page_test.dart

# 主题配色测试（品牌绿 #0C8918）
[group('质量')]
test-theme:
    @{{flutter}} test test/theme_test.dart

# 生成覆盖率数据（coverage/lcov.info）
[group('质量')]
cover:
    @{{flutter}} test --coverage
    @echo "覆盖率报告：coverage/lcov.info"

# 提交前检查：格式 + 分析 + 测试
[group('质量')]
check: fmt-check analyze test
    @echo "✓ 检查全部通过"

# ---------------------------------------------------------------- 构建
# 构建 Windows 桌面版（默认 debug，`just build-windows release` 出 release）
[group('构建')]
build-windows mode="debug":
    @{{flutter}} build windows --{{mode}}
    @echo "✓ build/windows/x64/runner/{{ if mode == "release" { "Release" } else { "Debug" } }}/develop_assistant.exe"

# 构建 Android APK（mode 可选 debug / release）
[group('构建')]
build-apk mode="debug":
    @log=$(mktemp) && status=$(mktemp) && \
      { {{flutter}} build apk --{{mode}} 2>&1; echo $? > "$status"; } | tee "$log" && \
      code=$(cat "$status") && rm -f "$status" && \
      if [ "$code" -eq 0 ]; then \
        rm -f "$log"; \
        echo "✓ APK 输出：build/app/outputs/flutter-apk/app-{{mode}}.apk"; \
        exit 0; \
      fi; \
      if grep -qE "No Android SDK found|Unable to locate Android SDK|ANDROID_HOME" "$log"; then \
        echo ""; \
        echo "✗ 没有检测到 Android SDK。"; \
        echo "  装 Android Studio（自带 SDK/JDK）或在 SDK Manager 里装 platform-tools + build-tools，"; \
        echo "  然后设置 ANDROID_HOME / JAVA_HOME，接受许可 flutter doctor --android-licenses。"; \
      elif grep -qE "requires Java|JAVA_HOME|Unsupported class file" "$log"; then \
        echo ""; \
        echo "✗ 没有找到可用的 JDK（需要 17+），请设置 JAVA_HOME 并新开终端重试。"; \
      fi; \
      rm -f "$log"; exit 1

# 构建 macOS 桌面版（需 macOS + Xcode）
[group('构建')]
build-macos mode="release":
    @{{flutter}} build macos --{{mode}}

# 构建 Linux 桌面版（需 Linux + GTK 开发依赖）
[group('构建')]
build-linux mode="release":
    @{{flutter}} build linux --{{mode}}

# 构建 iOS（需 macOS + Xcode，产物在 build/ios/iphoneos）
[group('构建')]
build-ios mode="release":
    @{{flutter}} build ios --{{mode}}

# 构建 Windows + Android 两个主力平台
[group('构建')]
build: build-windows build-apk

# CI 流水线：依赖 → 检查 → 构建
[group('构建')]
ci: deps check build-windows
    @echo "✓ CI 完成"

# ---------------------------------------------------------------- 命令数据
# 统计内置数据库（手册 / 命令 / 分类数量）
[group('数据')]
stat:
    @sqlite3 -header -column assets/db/commands.db " \
      select (select count(*) from cheatsheet) as 手册, \
             (select count(*) from command)    as 命令, \
             (select count(*) from category)   as 分类, \
             (select count(*) from recipe)     as 常用组合, \
             (select count(*) from faq)        as 常见问题;"

# 列出各分类下的手册数量与命令数
[group('数据')]
stat-category:
    @sqlite3 -header -column assets/db/commands.db " \
      select c.name as 分类, count(distinct s.id) as 手册, count(cmd.id) as 命令 \
      from category c \
      left join cheatsheet s on s.category_id = c.id \
      left join command_group g on g.cheatsheet_id = s.id \
      left join command cmd on cmd.group_id = g.id \
      group by c.id order by c.position;"

# 用缓存重新生成 assets/db/commands.db（不联网）
[group('数据')]
data:
    @{{python}} tool/fetch_commands.py
    @just stat

# 重新抓取站点并生成 assets/db/commands.db（需要网络）
[group('数据')]
data-refresh:
    @{{python}} tool/fetch_commands.py --refresh
    @just stat

# ---------------------------------------------------------------- 工具
# 由 assets/logo.jpg 重新生成各平台应用图标（android/ios/windows/macos）
[group('工具')]
icons:
    @{{dart}} run flutter_launcher_icons
    @cp macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_64.png assets/tray/tray_icon.png

# 清理构建产物
[group('工具')]
[confirm('确定清理 build/、.dart_tool/、coverage/ 吗？')]
clean:
    @{{flutter}} clean
    @rm -rf build .dart_tool coverage
    @echo "✓ 已清理"

# 重新下载引擎产物（Windows 报 flutter_windows.dll.pdb not found 时用）
[group('工具')]
precache:
    @{{flutter}} precache --windows --force

# 查看可升级的依赖
[group('工具')]
outdated:
    @{{flutter}} pub outdated

# 版本信息（Flutter / Dart / 当前提交）
[group('工具')]
version:
    @{{flutter}} --version | head -1
    @git log --oneline -1

# ---------------------------------------------------------------- 提交
# 提交并推送：just ship "feat: 一句话说明"
#
# 按 AGENTS.md 的约定：先跑 check（格式 + 分析 + 测试），通过后 add -A、
# commit、push 到 origin/main；留下一个逻辑提交。
[group('提交')]
ship msg:
    @test -n "{{msg}}" || { echo "用法：just ship \"feat: 改了什么\""; exit 1; }
    @just check
    @git add -A
    @git diff --cached --quiet && { echo "✗ 没有可提交的改动"; exit 1; } || true
    @git commit -m "{{msg}}"
    @git push {{remote}} {{branch}}
    @git log --oneline -1

# 查看尚未提交的改动
[group('提交')]
status:
    @git status --short --branch
