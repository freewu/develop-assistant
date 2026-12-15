import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// 只读结果行：标签 + 等宽值 + 复制按钮，哈希 / 校验类工具共用。
class ResultRow extends StatelessWidget {
  const ResultRow({
    super.key,
    required this.label,
    required this.value,
    required this.copyTooltip,
    required this.onCopy,
    this.valueKey,
    this.labelWidth = 96,
  });

  final String label;
  final String value;
  final String copyTooltip;
  final VoidCallback onCopy;

  /// 值的 Key，方便测试直接取文本。
  final Key? valueKey;
  final double labelWidth;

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
            width: labelWidth,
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
              key: valueKey,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                height: 1.45,
                fontFamily: 'monospace',
              ),
            ),
          ),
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
    );
  }
}

/// 卡片容器：用于参数信息与批量统计。
class ToolCard extends StatelessWidget {
  const ToolCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: child,
    );
  }
}
