import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import 'hash_digest.dart';
import 'hash_strings.dart';

/// 哈希类工具共用的「清空」按钮。
class HashClearButton extends StatelessWidget {
  const HashClearButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.delete_outline_rounded, size: 16),
      label: Text(hashT.clear),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        textStyle: TextStyle(
          fontSize: 12.5,
          fontFamily: appTextFontFamily(context),
        ),
      ),
    );
  }
}

/// 哈希类工具共用的「结果大写显示」开关。
class HashUppercaseChip extends StatelessWidget {
  const HashUppercaseChip({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(hashT.uppercase),
      selected: value,
      onSelected: onChanged,
      labelStyle: TextStyle(
        fontSize: 12,
        color: value ? AppColors.primary : AppColors.textSecondary,
      ),
      selectedColor: AppColors.primaryContainer,
      backgroundColor: AppColors.surface,
      side: BorderSide(color: value ? AppColors.primary : AppColors.outline),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
    );
  }
}

/// 「常用弱口令」一行，点一下就把口令填入内容框。
class HashQuickPick extends StatelessWidget {
  const HashQuickPick({
    super.key,
    required this.keyPrefix,
    required this.onPick,
  });

  final String keyPrefix;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(
          hashT.quickLabel,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
        ),
        for (final password in kDefaultPasswordList)
          ActionChip(
            key: Key('$keyPrefix-pick-$password'),
            label: Text(password),
            onPressed: () => onPick(password),
            labelStyle: TextStyle(
              fontSize: 12,
              color: AppColors.textPrimary,
              fontFamily: 'monospace',
            ),
            backgroundColor: AppColors.surface,
            side: BorderSide(color: AppColors.outline),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}

/// 单条摘要结果：算法名 + 只读十六进制值 + 复制按钮。
class HashResultRow extends StatelessWidget {
  const HashResultRow({
    super.key,
    required this.keyPrefix,
    required this.id,
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final String keyPrefix;
  final String id;
  final String label;
  final String value;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              key: Key('$keyPrefix-result-$id'),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                height: 1.45,
                fontFamily: 'monospace',
              ),
            ),
          ),
          IconButton(
            tooltip: hashT.copy,
            onPressed: onCopy,
            visualDensity: VisualDensity.compact,
            iconSize: 15,
            color: AppColors.textSecondary,
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
    );
  }
}
