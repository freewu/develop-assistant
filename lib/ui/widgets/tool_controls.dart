import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';

/// 工具页里单行输入框的统一外观（参数输入：盐、迭代次数、口令……）。
class ToolField extends StatelessWidget {
  const ToolField({
    super.key,
    required this.controller,
    this.hint,
    this.onChanged,
    this.keyboardType,
    this.inputFormatters,
    this.monospace = true,
    this.maxLines = 1,
    this.fieldKey,
  });

  final TextEditingController controller;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool monospace;
  final int maxLines;

  /// 输入框本身的 Key（外层 [ToolField] 的 key 传不到 TextField）。
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      style: TextStyle(
        fontSize: 13,
        height: 1.4,
        color: AppColors.textPrimary,
        fontFamily: monospace ? 'monospace' : null,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.surface,
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}

/// 带标题的一格单行输入（表单参数用）。
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
        ),
        const SizedBox(height: 5),
        child,
      ],
    );
  }
}

/// 下拉选择框，紧凑样式与工具页的分类下拉一致。
class ToolDropdown<T> extends StatelessWidget {
  const ToolDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.width,
  });

  final T value;

  /// 选项：显示文案 + 对应的值。
  final List<(String, T)> options;
  final ValueChanged<T> onChanged;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      constraints: BoxConstraints(minWidth: width ?? 0, maxWidth: width ?? 260),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          isExpanded: width != null,
          icon: Icon(
            Icons.expand_more_rounded,
            size: 17,
            color: AppColors.textSecondary,
          ),
          dropdownColor: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          style: TextStyle(
            fontSize: 12.5,
            color: AppColors.textPrimary,
            fontFamily: appTextFontFamily(context),
          ),
          items: <DropdownMenuItem<T>>[
            for (final (label, itemValue) in options)
              DropdownMenuItem<T>(
                value: itemValue,
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
          ],
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ),
    );
  }
}

/// 一组互斥的胶囊选项（格式切换、模式切换……），样式同芯片按钮。
class ToolChoiceBar<T> extends StatelessWidget {
  const ToolChoiceBar({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.keyPrefix,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  /// 每个选项的 Key：`<keyPrefix>-<index>`。
  final String? keyPrefix;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: <Widget>[
        for (var i = 0; i < options.length; i++)
          ChoiceChip(
            key: keyPrefix == null ? null : Key('$keyPrefix-$i'),
            label: Text(options[i].$2),
            selected: options[i].$1 == value,
            onSelected: (_) => onChanged(options[i].$1),
            labelStyle: TextStyle(
              fontSize: 12,
              color: options[i].$1 == value
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
            selectedColor: AppColors.primaryContainer,
            backgroundColor: AppColors.surface,
            side: BorderSide(
              color: options[i].$1 == value
                  ? AppColors.primary
                  : AppColors.outline,
            ),
            showCheckmark: false,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
      ],
    );
  }
}

/// 一行参数 / 结果的标签与控件布局（窄屏自动折行）。
class FieldRow extends StatelessWidget {
  const FieldRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 10, runSpacing: 10, children: children);
  }
}
