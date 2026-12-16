import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// 命令页 / 工具页顶部筛选栏的公共尺寸约定。
///
/// 搜索框与右侧分类下拉必须使用同一高度与宽度规则，保证两页视觉一致。
const double kFilterBarHeight = 40;

/// 搜索框 + 分类下拉所在行的统一内边距。
const EdgeInsets kFilterBarPadding = EdgeInsets.fromLTRB(16, 0, 16, 6);

/// 分类下拉宽度：窄屏按可用宽度收窄，宽屏统一 220。
double categorySelectWidth(double maxWidth) {
  if (maxWidth < 420) {
    return (maxWidth * 0.42).clamp(120.0, 168.0);
  }
  return 220.0;
}

/// 命令页 / 工具页共用的搜索输入框。
///
/// 固定 40 高，边框、图标留白与内边距两页完全一致，避免可见高度出现偏差。
class FilterSearchField extends StatelessWidget {
  const FilterSearchField({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.hintText,
    required this.clearTooltip,
    required this.clearKey,
    required this.searching,
    required this.onChanged,
    required this.onClear,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String hintText;
  final String clearTooltip;
  final Key clearKey;
  final bool searching;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final border = BorderSide(
      color: AppColors.textSecondary.withValues(alpha: 0.22),
    );
    return SizedBox(
      height: kFilterBarHeight,
      child: TextField(
        key: fieldKey,
        controller: controller,
        textInputAction: TextInputAction.search,
        // 让边框容器强制撑满 40 高；桌面端默认的紧凑密度会让内部边框
        // 按内容收缩，导致下边框比右侧下拉高出一截。
        expands: true,
        maxLines: null,
        minLines: null,
        style: const TextStyle(fontSize: 13),
        onChanged: onChanged,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.surface,
          hintText: hintText,
          hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 17,
            color: AppColors.textSecondary,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 38),
          suffixIcon: searching
              ? IconButton(
                  key: clearKey,
                  tooltip: clearTooltip,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 32,
                  ),
                  onPressed: onClear,
                )
              : null,
          suffixIconConstraints: const BoxConstraints(minWidth: 38),
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: border,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: border,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}

/// 命令页 / 工具页共用的分类下拉外框：固定 40 高、圆角填充框。
class FilterSelectBox extends StatelessWidget {
  const FilterSelectBox({super.key, required this.boxKey, required this.child});

  final Key boxKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: boxKey,
      height: kFilterBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textSecondary.withValues(alpha: 0.22),
        ),
      ),
      child: child,
    );
  }
}
