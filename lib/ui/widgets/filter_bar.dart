/// 命令页 / 工具页顶部筛选栏的公共尺寸约定。
///
/// 搜索框与右侧分类下拉必须使用同一高度与宽度规则，保证两页视觉一致。
const double kFilterBarHeight = 40;

/// 分类下拉宽度：窄屏按可用宽度收窄，宽屏统一 220。
double categorySelectWidth(double maxWidth) {
  if (maxWidth < 420) {
    return (maxWidth * 0.42).clamp(120.0, 168.0);
  }
  return 220.0;
}
