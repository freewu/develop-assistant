import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';

/// 表格列定义。
class NetColumn {
  const NetColumn(
    this.title, {
    this.flex = 1,
    this.mono = false,
    this.width,
    this.align = TextAlign.left,
  });

  final String title;
  final int flex;
  final bool mono;
  final double? width;
  final TextAlign align;
}

/// 网络工具通用轻量表格（可横向滚动，保持等宽 / 依赖注入配色）。
class NetTable extends StatelessWidget {
  const NetTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minWidth = 0,
    this.emptyText,
  });

  final List<NetColumn> columns;
  final List<List<String>> rows;
  final double minWidth;
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Text(
        emptyText ?? '',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth > minWidth
            ? constraints.maxWidth
            : minWidth;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _row(
                    [for (final c in columns) c.title],
                    header: true,
                  ),
                ),
                for (var r = 0; r < rows.length; r++)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: AppColors.outline, width: 0.6),
                      ),
                    ),
                    child: _row(rows[r], header: false),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _row(List<String> cells, {required bool header}) {
    final children = <Widget>[];
    for (var i = 0; i < columns.length; i++) {
      final c = columns[i];
      final value = i < cells.length ? cells[i] : '';
      final text = Text(
        value,
        textAlign: c.align,
        softWrap: true,
        style: TextStyle(
          fontSize: header ? 11 : 11.5,
          fontWeight: header ? FontWeight.w700 : FontWeight.w400,
          color: header ? AppColors.textSecondary : AppColors.textPrimary,
          fontFamily: c.mono && !header ? 'monospace' : null,
          height: 1.35,
        ),
      );
      final padded = Padding(
        padding: const EdgeInsets.only(right: 8),
        child: text,
      );
      children.add(
        c.width != null
            ? SizedBox(width: c.width, child: padded)
            : Expanded(flex: c.flex, child: padded),
      );
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}

/// 结果卡片里的「标签 + 值」小行（不带复制按钮，适合表格外的简要指标）。
class NetStat extends StatelessWidget {
  const NetStat({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                fontFamily: 'monospace',
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 输出按钮行（复制 / 导出 CSV 之类）。
class NetActions extends StatelessWidget {
  const NetActions({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 8, runSpacing: 8, children: children);
  }
}

/// 小型操作按钮（工具页内的复制 / 导出 / 预设等）。
class NetButton extends StatelessWidget {
  const NetButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: AppColors.textPrimary,
      side: BorderSide(color: AppColors.outline),
      backgroundColor: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      minimumSize: const Size(0, 32),
      textStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFamily: appTextFontFamily(context),
      ),
      visualDensity: VisualDensity.compact,
    );
    if (icon == null) {
      return OutlinedButton(onPressed: onPressed, style: style, child: Text(label));
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon, size: 15),
      label: Text(label),
    );
  }
}

/// 提示 / 错误文本行。
class NetNotice extends StatelessWidget {
  const NetNotice({
    super.key,
    required this.message,
    this.isError = false,
    this.messageKey,
  });

  final String message;
  final bool isError;
  final Key? messageKey;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.error : AppColors.warning;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          isError ? Icons.error_outline_rounded : Icons.warning_amber_rounded,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            message,
            key: messageKey,
            style: TextStyle(color: color, fontSize: 11.5, height: 1.4),
          ),
        ),
      ],
    );
  }
}
