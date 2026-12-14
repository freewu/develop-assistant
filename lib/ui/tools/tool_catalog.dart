import 'tool_info.dart';

export 'tool_info.dart';

/// 全部内置工具，顺序即工具页展示顺序。
///
/// 每项元数据都在各自目录的 `defined.dart` 里声明，这里只负责汇总。
/// 工程计算类工具已整体移除，正在按 magic-tools 的分类逐步迁入开发者工具
/// （加解密、编解码……），迁入一个就在下面追加一行。
///
/// 用 getter 而不是 `final` 变量：卡片配色取自 [AppColors]，而顶层 `final`
/// 只在首次访问时求值，切到浅色主题后颜色就会停在旧配色上。
List<ToolInfo> get kTools => List<ToolInfo>.unmodifiable(<ToolInfo>[]);

/// 当前界面语言下应该展示的工具。
List<ToolInfo> get visibleTools =>
    List<ToolInfo>.unmodifiable(kTools.where((tool) => tool.isAvailable));

/// 按 id 查找当前语言下可见的工具，找不到返回 null。
ToolInfo? toolById(String id) {
  for (final tool in visibleTools) {
    if (tool.id == id) return tool;
  }
  return null;
}
