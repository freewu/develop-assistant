import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../../widgets/mono_field.dart';
import '../../widgets/result_row.dart';
import '../../widgets/tool_controls.dart';
import 'other_common.dart';

/// 其它分类下的运维工具共用的小控件。
class OpsNotice extends StatelessWidget {
  const OpsNotice({
    super.key,
    required this.message,
    this.isError = false,
    this.lineKey,
  });

  final String message;
  final bool isError;
  final Key? lineKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          isError
              ? Icons.error_outline_rounded
              : Icons.check_circle_outline_rounded,
          size: 15,
          color: isError ? AppColors.error : AppColors.primary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            message,
            key: lineKey,
            style: TextStyle(
              color: isError ? AppColors.error : AppColors.primary,
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

/// 带复制按钮的等宽多行文本块（命令 / 配置输出）。
class OpsCodeBlock extends StatelessWidget {
  const OpsCodeBlock({
    super.key,
    required this.text,
    required this.copyLabel,
    this.copiedLabel,
    this.textKey,
  });

  final String text;
  final String copyLabel;
  final String? copiedLabel;
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              TextButton.icon(
                onPressed: () =>
                    copyOtherText(context, text, copiedLabel ?? copyLabel),
                icon: const Icon(Icons.copy_rounded, size: 14),
                label: Text(copyLabel, style: const TextStyle(fontSize: 11.5)),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
          SelectableText(
            text,
            key: textKey,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontFamily: 'monospace',
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// 简单标签值行（只读结果）。
class OpsValueRow extends StatelessWidget {
  const OpsValueRow({
    super.key,
    required this.label,
    required this.value,
    this.valueKey,
  });

  final String label;
  final String value;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              key: valueKey,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                fontFamily: 'monospace',
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 表格表头。
Widget opsTableHeader(List<(String, int)> columns) {
  return Row(
    children: <Widget>[
      for (final (label, flex) in columns)
        Expanded(
          flex: flex,
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
    ],
  );
}

/// 多行输入区（等宽字体）。
class OpsTextArea extends StatelessWidget {
  const OpsTextArea({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.fieldKey,
    this.maxLines = 8,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final Key? fieldKey;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return ToolField(
      fieldKey: fieldKey,
      controller: controller,
      hint: hint,
      onChanged: onChanged,
      maxLines: maxLines,
    );
  }
}

/// 小尺寸复选框按钮（关键字 / 分组选择）。
class OpsCheckTile extends StatelessWidget {
  const OpsCheckTile({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!checked),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: checked ? AppColors.primaryContainer : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: checked ? AppColors.primary : AppColors.outline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              checked
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 16,
              color: checked ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: checked ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 小号操作按钮（填充 / 描边）。
class OpsSmallButton extends StatelessWidget {
  const OpsSmallButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.filled = false,
    this.wrapText = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool filled;
  final bool wrapText;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? AppColors.onPrimary : AppColors.primary;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
        ],
        if (wrapText)
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: onTap == null ? AppColors.textSecondary : fg,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        else
          Text(
            label,
            style: TextStyle(
              color: onTap == null ? AppColors.textSecondary : fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
    return Material(
      color: filled ? AppColors.primary : AppColors.surfaceHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: filled ? AppColors.primary : AppColors.outline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: child,
        ),
      ),
    );
  }
}

/// 工具页里通用的数字输入框（配合 LabeledField 使用）。
Widget opsNumberField({
  required Key key,
  required TextEditingController controller,
  required ValueChanged<String> onChanged,
  String? hint,
}) {
  return ToolField(
    fieldKey: key,
    controller: controller,
    hint: hint,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    onChanged: onChanged,
  );
}

/// 分段选择条（选项少时用 ChoiceChip）。
Widget opsChoiceBar<T>({
  required T value,
  required List<(T, String)> options,
  required ValueChanged<T> onChanged,
  String? keyPrefix,
}) {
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

/// 数值格式化辅助：去掉多余的小数 0。
String opsStripZero(String s) => s
    .replaceFirst(RegExp(r'\.0+$'), '')
    .replaceFirstMapped(RegExp(r'(\.\d*?)0+$'), (m) => m[1]!);

/// 输入框里填入数字（整数不显示 .0）。
String opsFmtNum(double n) => n == n.roundToDouble()
    ? '${n.round()}'
    : opsStripZero(n.toStringAsFixed(4));

/// 错误提示行（带 key）。
Widget opsErrorLine(String message, Key key) =>
    ErrorLine(message: message, lineKey: key);

/// 小节卡片。
Widget opsSectionCard({required String title, required Widget child}) {
  return ToolCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[OtherSectionTitle(title), child],
    ),
  );
}
