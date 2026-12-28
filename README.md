# 开发助手 (develop-assistant)

使用 Flutter 开发的应用「开发助手」：**命令速查** + 内置工具 + 手册（编程教程）+ 设置，四个 tab，全部离线可用。

官网（简体中文 / 繁體中文 / English / 日本語 / Español）：<https://freewu.github.io/develop-assistant/>

## 功能

- **命令**（首页）：把 [tool.geek.cab 命令速查](https://tool.geek.cab/category/cheatsheet) 的内容离线内置，共
  **97 部速查 · 14304 条命令**，覆盖 13 个领域（系统与 Shell、文本处理、网络诊断、压测、容器与 Kubernetes、
  Web 服务与负载均衡、数据库、消息队列、存储与对象存储、监控与可观测、CI/CD 与 IaC、安全与证书、虚拟化）。
  - 顶部搜索框在**全部**手册的命令与说明里检索，结果带出处（手册 · 分组）。
  - 领域筛选条按分类缩小范围；卡片右上角图钉可置顶常用速查，置顶项排在最前。
  - 除站点分类页收录的 90 部速查外，还补入了未在分类页列出的
    [ADB 命令大全](https://tool.geek.cab/tools/adb-commands)（42 条，归入「系统与 Shell」），
    以及按外部教程整理的 awk / grep / supervisor / tc / nc / Linux 性能自定义速查（见 `tool/custom_sheets.json`）。
  - 手册详情页：分组折叠浏览、页内搜索、点击整行或右侧按钮一键复制；
    另有「常用组合」「常见问题 / 实战要点」「关于」等卡片。
- **工具**：开发者小工具（已从 [magic-tools](https://github.com/freewu/magic-tools) 迁入**编解码** 13 个、
  **加解密** 23 个、**哈希** 4 个、**值计算** 11 个、**格式化** 7 个、**生成器** 5 个、**网络** 31 个、**运维** 27 个、**其他** 9 个，共 130 个），列表页支持搜索与置顶（卡片右上角图钉）。工程计算类工具已整体移除，其余分类陆续迁入。

  | 编解码 | 说明 |
  | --- | --- |
  | Base64 / Base58 / 任意进制 | 标准与 URL 安全字母表；16 种字母表的 Base-N 互转 |
  | URL 编解码 | 等价于 `encodeURIComponent` / `encodeURI` 及其解码 |
  | Unicode 实体 | 文本 ↔ `&#nnn;` |
  | 摩斯电码 | 字母、数字、常用标点，单词用 `/` 分隔 |
  | BCD 码 | 8421 / 5421 / 2421 / 余3 / 余3循环 / Gray |
  | Punycode 域名 | 中文域名 ↔ `xn--` 标签 |
  | XXencode / UUencode | 邮件附件编码，每行 45 字节 |
  | Basic Auth | `用户名:密码` ↔ `Authorization: Basic …` |
  | Gzip 压缩 | 文本 ↔ gzip 字节，Base64 / Hex 展示 |
  | JWT 解析 | 拆开 header / payload / 签名（不校验签名） |

  | 加解密 | 说明 |
  | --- | --- |
  | AES / DES / 3DES / RC2 / Blowfish | 分组密码，CBC / CFB / CTR / OFB / ECB（AES 另有 GCM），PKCS7 等 5 种填充 |
  | RC4 / ChaCha20 / Rabbit | 流密码，密钥与 IV 长度按算法校验 |
  | TEA / XTEA / XXTEA | TEA 家族，64 位分组（XXTEA 按整段变换，无模式与填充） |
  | RC5 / RC6 | RC5-32/12/16 与 RC6-32/20/16，参考向量逐条回归 |
  | SM4 | 国密 GB/T 32907，CBC / ECB，与 sm-crypto 互操作 |
  | 凯撒 / 维吉尼亚 / 栅栏 / 希尔 | 古典密码，仅处理英文字母 |
  | Cisco Type 7 | 路由器配置里的可逆混淆口令 |
  | RSA | RSA-OAEP + SHA-256，PEM（PKCS#8 / SPKI）密钥，超长明文自动分段 |
  | SM2 | 国密 GB/T 32918.4，HEX 密钥，C1C3C2 密文，与 OpenSSL / sm-crypto 互操作 |
  | ZUC | 祖冲之序列密码，ZUC-128（GB/T 33133.1）与 ZUC-256，密钥流异或 |
  | SM9 | 国密 GM/T 0044 标识密码，R-ate 双线性对纯 Dart 实现，加解密与签名验签，与 GmSSL 互操作 |

  | 哈希 | 说明 |
  | --- | --- |
  | Hash 值计算 | 边输入边算出 MD5（16 / 32 位）、RipeMD-160、SHA-1、SHA-224/256/384/512、SHA3-512、SM3，可切大写与常用弱口令快捷填充 |
  | SHA3 / SHAKE | FIPS 202 的 SHA3-224/256/384/512 与可指定长度的 SHAKE128/256 |
  | Keccak | 原始 Keccak-224/256/384/512（以太坊使用的 Keccak-256） |
  | HMAC | HMAC-MD5 / SHA-1 / RipeMD-160 / SHA-224/256/384/512 / SHA3-512，支持自定义密钥 |

  | 值计算 | 说明 |
  | --- | --- |
  | BCC / LRC / CRC 校验 | BCC 异或、LRC（Modbus 补码 / 累加和）、CRC（内置 55 种 3~64 位算法），HEX / 文本输入，实时给出 HEX / DEC / OCT / BIN 并可与期望值比对 |
  | 原码/反码/补码计算 | 1~64 位整数在十进制与原码 / 反码 / 补码之间双向转换 |
  | PPI 计算 | 分辨率 + 对角线英寸算标准 RGB PPI 与 Pentile 等效 PPI，含常用屏幕预设 |
  | PBKDF2 / Scrypt / HKDF | 口令 + 盐 + 参数（迭代 / N·r·p / IKM·Info）派生密钥；PBKDF2 支持 MD5 / SHA-1 / SHA-2 / SHA3 / RipeMD-160，HKDF 符合 RFC 5869 |

  | 格式化 | 说明 |
  | --- | --- |
  | JSON 格式化 | 美化 / 压缩，可选 2 / 4 空格缩进，非法 JSON 给出错误提示 |
  | JSON5 格式化 | 解析超集语法（无引号键、单引号、注释、尾逗号），美化保留尾逗号、压缩为单行 |
  | JS 格式化 | 美化 / 压缩 / 词表打包与字符串转义混淆 / 逐层还原，附 token 指纹校验与体积说明 |
  | SQL 格式化 | 16 种方言，关键字大小写（保留 / 大写 / 小写）与标准 / 表格左对齐 / 表格右对齐 |
  | XML / HTML 格式化 | 缩进美化与压缩，保留注释、CDATA / DOCTYPE / PI 与 script / style / pre 原文 |
  | SVG 格式化 | 美化与压缩，清理注释、折叠多余分组、精简数值与路径，显示体积变化 |

  | 网络 | 说明 |
  | --- | --- |
  | 子网 / 掩码 | CIDR 计算器、子网速查表、掩码批量转换、通配符掩码、二进制与数轴视图、子网位可视化、子网划分、IPv4 / IPv6 子网计算、VLSM / IPAM 规划 |
  | 地址与协议 | IP 协议号、IP 排序、公网 / 私网判断、MAC 处理、端口双工校验、带宽时延积（BDP）、数据包首部（IPv4 / TCP / UDP）与 MTU 分片 |
  | DNS / DHCP / ACL / 路由 | DNS 记录校验、DHCP 地址池规划、ACL 规则助手、AS 号校验、CIDR 重叠检测与地址空间可视化、路由汇总 / 路径查找 / 优先级对比 |
  | VLAN | VLAN 校验、VLAN 规划与配置生成、VLAN 隔离可视化 |

- **手册**：内置 w3schools 的 **Java / PHP / Python / C++ / C / C# / Go / Rust / React / Node.js / Vue / Angular / HTML / CSS / JavaScript / TypeScript / Kotlin / Bash / Swift / MongoDB / PostgreSQL / MySQL / SQLite / Dart** 教程与参考，以及 **Oracle Java 8 API**、**Java SE 27 API** 的包文档与 **Ruby 4.0** 核心类 / 标准库文档、**Erlang/OTP 29** 模块 API / 系统指南、**Chrome Extensions Manifest V3** 的 API、权限与清单文件格式参考、**VS Code Extension API** 参考与 **eBPF 官方文档（docs.ebpf.io）** 的概念 / 程序类型 / 映射类型 / 辅助函数 / 系统调用 / KFuncs / Libbpf API 参考，**Just 官方手册（just.systems/man）** 的配方、参数、依赖、模块与语法参考，以及 **Go Effective Go 与标准库（pkg.go.dev/std）** 的语法实践 / 包 API / 示例参考（共 32 部 · 7356 篇），
  卡片列表支持置顶，进入单部手册后左树右文浏览，支持全手册搜索与代码块语法高亮；参考页里的类 / 方法 / 函数 / 属性条目均附带使用示例，完全离线。

- **设置**：主题模式（跟随系统 / 浅色 / 深色）、界面语言（简中 / 繁中 / 英 / 日 / 西）、
  每页置顶数量（2 / 3 / 4 / 5，默认 3）、桌面端「关闭窗口时收进系统托盘」开关、
  命令数据规模与生成日期、开发者头像（点击打开 GitHub）、关于与仓库链接、提交 Issue。
  命令、工具、手册页的卡片右上角都有图钉，置顶项排在最前（搜索或筛选时不单独分组），
  到达上限时给出提示，调小上限会截掉各分区末尾的置顶项。

## 支持平台

`android` · `ios` · `windows` · `macos` · `linux`

## 系统托盘（仅桌面端）

Windows / macOS / Linux 启动时会挂一个托盘图标（图标资源 `assets/tray/tray_icon.png`）：

- 右键菜单（各项均带图标）：**显示主界面** / **显示主题**（跟随系统 / 浅色 / 深色）/ **语言**（5 种）/ **退出**；
  Windows、macOS 上单击图标也把窗口叫回来。
- 默认关闭窗口时收进托盘（应用继续在后台运行），可在设置页的「窗口」卡片里关掉，
  关掉后点关闭即退出。
- 托盘里切换主题或语言立即生效并写回设置，与设置页保持同步；菜单文案跟随界面语言刷新。

实现集中在 `lib/services/tray_service.dart`，用 `tray_manager` + `window_manager`
（两者共用 `nativeapi` C++ 核心，由 Dart build hook 从源码编译，不需要联网下载二进制）。
移动端没有托盘，`TrayService.start` 直接返回，设置页也不显示该卡片。

手动验收清单（改动这块时跑一遍）：应用启动后托盘出现图标 → 关窗口后窗口消失、
进程仍在 → 单击图标或菜单「显示主界面」能恢复 → 菜单「显示主题」切换深浅色、
「语言」切换界面语言且设置页同步 → 菜单「退出」能结束进程 →
设置里关掉开关后点关闭直接退出。
Linux 下托盘是 StatusNotifierItem，GNOME 需装 AppIndicator 扩展才能看到图标。

## 目录结构

```
lib/
  app.dart                 应用外壳（主题、语言、全局入口）
  main.dart                入口，支持 ?page= / ?sheet= / ?tool= / ?theme= / ?lang= 启动参数
  l10n/                    界面文案（app_strings 通用、command_strings 命令页）
  models/command_models.dart      命令速查的数据模型
  services/command_store.dart     内置 SQLite 数据源（只读查询）
  services/tray_service.dart      桌面端系统托盘 + 关窗收进托盘
  services/external_link.dart     打开外部链接（浏览器 / 邮件客户端，原生通道）
  services/settings_store*.dart   本地设置存储（桌面/移动写文件）
  state/                   设置控制器（含置顶列表）、外观刷新通知
  theme/app_theme.dart     深/浅两套配色，品牌色 #0C8918
  ui/commands/             命令页（列表、详情、图标映射、复制动作）
  ui/handbook/             手册页（卡片列表、左树右文阅读、代码语法高亮、搜索）
  ui/tools_page.dart       工具页：搜索 + 分类下拉 + 按分类分组的应用墙（对齐 magic-tools）
  ui/tools/                各内置工具（目录 = 分类）
    tool_catalog.dart      工具汇总（kTools 顺序即展示顺序，也是分组依据）
    codec/                 编解码分类：每个工具一个目录（<tool>_page / _lang / defined）
      *_codec.dart         Base64、Base58、BCD、Gzip、Punycode 等纯算法（可直接单测）
      codec_workbench.dart 输入框 / 输出框 / 编码解码按钮的通用工作台
    hash/                  哈希分类：hash_digest / keccak_core / hmac_digest 纯算法
      hash_value/ sha3_hash/ keccak_hash/ hmac_hash/  各工具三件套
    value/                 值计算分类：byte_utils / check_core / crc_core / complement_core / ppi_core / kdf_core 纯算法
      bcc_check/ lrc_check/ crc_check/ complement_calc/ ppi_calc/ pbkdf2_calc/ scrypt_calc/ hkdf_calc/  各工具三件套
  ui/widgets/pin_widgets.dart 卡片图钉按钮、置顶分区标题与超出上限提示
  ui/settings_page.dart    设置页
assets/
  developer/avatar.png     设置页开发者头像
  db/commands.db           命令速查数据库（构建期生成，勿手改）
  db/handbook.db           手册数据库（构建期生成，勿手改）
  handbook/                手册语言品牌图标（Java / PHP / Python / C++ / C / C# / Go / Rust / React / Node.js / Vue / Angular）
  tray/tray_icon.png       托盘图标（桌面端）
  tray/menu/               托盘右键菜单项图标（32px 透明底 PNG）
  logo.jpg                 应用图标源文件
third_party/sqlite/        SQLite amalgamation 源码（构建期编译，离线可构建）
tool/
  fetch_commands.py        生成 assets/db/commands.db 的抓取脚本
  fetch_handbook.py        生成 assets/db/handbook.db 的抓取脚本
  handbook_examples.json   手册参考条目的使用示例代码（fetch_handbook.py 注入）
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

站点分类页没收、但要并进速查库的工具页，写进脚本顶部的 `EXTRA_SHEETS`
（`slug → 领域 key`）。目前只有 `adb-commands → system`：
[ADB 命令大全](https://tool.geek.cab/tools/adb-commands) 是「表格 + 前端分页」模板，
首屏只渲染前 10 条，所以脚本会额外去页面自己的 JS chunk 里把整张表挖出来，
再按页面内的分类（连接管理 / 应用管理 / 文件传输 / Shell命令 / 模拟输入 / 日志调试 / 设备信息）分组。
新增这类页面时，记得同步 `lib/ui/commands/command_icon.dart` 里的 lucide 图标映射。

站点没有收录、由外部教程整理的速查（如 awk、grep、supervisor、tc、nc、Linux 性能）写在
`tool/custom_sheets.json`：由脚本按 `category` 归入领域、自动计算命令与分组数量，
并在 `tagline` 里替换 `{count}`。新增这类速查同样要检查
`lib/ui/commands/command_icon.dart` 的图标映射。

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
