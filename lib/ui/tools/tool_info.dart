import 'package:flutter/material.dart';

import '../../l10n/app_i18n.dart';
import '../../l10n/app_language.dart';
import '../../state/app_appearance.dart';

/// 工具分类。工具页按这个顺序分组展示，分类名随界面语言变化。
///
/// 分类只影响「怎么分组」，具体的展示顺序仍是 `tool_catalog.dart` 里 `kTools`
/// 的顺序；加新分类时追加在 other 之前，`other` 固定排在最后，并在 [label] 里补一条分支。
enum ToolCategory {
  /// 编解码（Base64、URL、BCD……）。
  codec,

  /// 加解密（AES、RSA、古典密码……）。
  crypto,

  /// 哈希 / 摘要（MD5、SHA 系列、SM3、HMAC……）。
  hash,

  /// 值计算（校验和、编码补码、PPI、KDF……）。
  value,

  /// 格式化（JSON、JS、SQL、XML、HTML、SVG……）。
  formatter,

  /// 生成器（数据生成、Cron 规则、.gitignore、htpasswd、密码……）。
  generator,

  /// 网络工具（IPv4/IPv6、子网、VLAN、路由……）。
  network,

  /// 运维工具（防火墙、sshd、存储与容量计算……）。
  ops,

  /// 其他（配置转换……），固定排在最后。
  other;

  /// 当前语言下的分类名。
  String get label => switch (this) {
    ToolCategory.codec => t.toolsCategoryCodec,
    ToolCategory.crypto => t.toolsCategoryCrypto,
    ToolCategory.hash => t.toolsCategoryHash,
    ToolCategory.value => t.toolsCategoryValue,
    ToolCategory.formatter => t.toolsCategoryFormatter,
    ToolCategory.generator => t.toolsCategoryGenerator,
    ToolCategory.other => t.toolsCategoryOther,
    ToolCategory.network => t.toolsCategoryNetwork,
    ToolCategory.ops => t.toolsCategoryOps,
  };
}

/// 一张工具卡片的文案：名称与卖点。
@immutable
class ToolText {
  const ToolText(this.name, this.tagline);

  final String name;

  /// 一句话卖点，显示在卡片标题下方。
  final String tagline;
}

/// 工具页里一张「应用卡片」的元数据。
///
/// 每个工具在自己的 `defined.dart` 里声明一份（如 `codec/base64/defined.dart`），
/// 多语言文案放在同目录的 `<tool>_lang.dart`，由 `tool_catalog.dart`
/// 汇总成 [kTools]。新增工具只需三处改动：新建 `defined.dart`、
/// 新建 `<tool>_lang.dart` 语言包，再在 `kTools` 里追加一行。
class ToolInfo {
  const ToolInfo({
    required this.id,
    required this.category,
    required this.lang,
    required this.icon,
    required this.color,
    required this.builder,
    this.availableIn,
  });

  /// 深链与测试用的稳定标识，同时也是 `?tool=` 参数值。
  final String id;

  /// 所属分类，决定在工具页里归到哪一组。
  final ToolCategory category;

  /// 多语言文案，缺某语言时回落简体中文。
  final Map<AppLanguage, ToolText> lang;

  final IconData icon;
  final Color color;

  /// 打开工具页面的构造器。
  final WidgetBuilder builder;

  /// 只在部分语言下提供的工具（如某些工具只适用于特定地区的规范）。
  ///
  /// 为空表示所有语言都展示；否则只在这些语言的界面里出现。
  final Set<AppLanguage>? availableIn;

  /// 当前语言下是否展示这个工具。
  bool get isAvailable => availableIn?.contains(appLanguage) ?? true;

  /// 当前语言下的文案。
  ToolText get text => toolText(lang);

  String get name => text.name;
  String get tagline => text.tagline;

  /// 打开工具页面：外面包一层 [ListenableBuilder] 监听
  /// [appAppearanceRevision]，切主题 / 语言时已压栈的页面也会重建。
  WidgetBuilder get pageBuilder =>
      (context) => ListenableBuilder(
        listenable: appAppearanceRevision,
        builder: (context, _) => builder(context),
      );
}
