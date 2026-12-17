import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// 把异常转成给用户看的一句话：自定义异常直接取 message，其余去掉前缀。
String describeError(Object error) {
  final text = error.toString();
  if (text.startsWith('Exception: ')) return text.substring(11);
  if (text.startsWith('FormatException: ')) return text.substring(17);
  return text;
}

/// 带标题、等宽字体与复制按钮的多行输入框，编解码 / 加解密工具共用。
class MonoField extends StatelessWidget {
  const MonoField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.onCopy,
    this.copyTooltip = 'copy',
    this.minLines = 6,
    this.maxLines = 14,
    this.fieldKey,
    this.readOnly = false,
    this.onChanged,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final VoidCallback onCopy;
  final String copyTooltip;
  final int minLines;
  final int maxLines;

  /// 输入框本身（而不是外层包装）的 Key，方便测试直接找 TextField。
  final Key? fieldKey;

  /// 只读（结果输出框）。
  final bool readOnly;

  /// 内容变化回调（可手动编辑的输入框用）。
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
            const Spacer(),
            IconButton(
              tooltip: copyTooltip,
              onPressed: onCopy,
              visualDensity: VisualDensity.compact,
              iconSize: 15,
              color: AppColors.textSecondary,
              icon: const Icon(Icons.copy_rounded),
            ),
          ],
        ),
        TextField(
          key: fieldKey,
          controller: controller,
          readOnly: readOnly,
          onChanged: onChanged,
          minLines: minLines,
          maxLines: maxLines,
          style: TextStyle(
            fontSize: 13,
            height: 1.45,
            color: AppColors.textPrimary,
            fontFamily: 'monospace',
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.surface,
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              fontFamily: 'monospace',
            ),
            contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}

/// 主题统一的实心操作按钮（编码 / 加密这类主操作）。
class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: AppColors.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        textStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          fontFamily: appTextFontFamily(context),
        ),
      ),
    );
  }
}

/// 输入框下方那行红色错误提示。
class ErrorLine extends StatelessWidget {
  const ErrorLine({super.key, required this.message, this.lineKey});

  final String message;
  final Key? lineKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.error_outline_rounded, size: 14, color: AppColors.error),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            message,
            key: lineKey,
            style: TextStyle(
              color: AppColors.error,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
