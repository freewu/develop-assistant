import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// 设置页与工具页共用的下拉选择器（如界面语言、编码进制）。
///
/// 外观是全应用统一的「小标题 + 圆角填充框」：上方可选一行灰色小标题，
/// 选择框本身宽度自适应，适合单独一行或与其它字段并排摆放。
class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key,
    this.label,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
  });

  /// 选择器上方的小标题；为空时只显示选择框（外层卡片已有标题时用）。
  final String? label;

  /// 当前选中的值，必须出现在 [items] 里。
  final T value;

  /// 可选项，顺序即菜单顺序。
  final List<T> items;

  /// 选项文案。
  final String Function(T value) labelOf;

  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
          const SizedBox(height: 5),
        ],
        DropdownButtonFormField<T>(
          // 受控：父级换值后 didUpdateWidget 会同步到 FormField
          initialValue: value,
          isDense: true,
          isExpanded: true,
          menuMaxHeight: 340,
          borderRadius: BorderRadius.circular(12),
          dropdownColor: AppColors.surfaceHigher,
          icon: Icon(
            Icons.expand_more_rounded,
            size: 18,
            color: AppColors.textSecondary,
          ),
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            fontFamily: appTextFontFamily(context),
          ),
          items: [
            for (final item in items)
              DropdownMenuItem<T>(
                value: item,
                child: Text(
                  labelOf(item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ],
    );
  }
}
