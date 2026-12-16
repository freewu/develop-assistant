import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_theme.dart';
import '../../widgets/tool_scaffold.dart';
import 'generator_strings.dart';

/// 生成器工具的页面外壳：标题栏 + 居中限宽滚动区（见 [ToolScaffold]）。
class GeneratorToolPage extends StatelessWidget {
  const GeneratorToolPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ToolScaffold(title: title, subtitle: subtitle, child: child);
}

/// 页面顶部的说明提示条。
class GeneratorBanner extends StatelessWidget {
  const GeneratorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 15, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 卡片 / 分区的小标题。
class GeneratorSectionTitle extends StatelessWidget {
  const GeneratorSectionTitle(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// 开关样式的过滤芯片（勾选模板 / 选项）。
class GeneratorToggle extends StatelessWidget {
  const GeneratorToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.selectedColor,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final accent = selectedColor ?? AppColors.primary;
    return FilterChip(
      label: Text(label),
      selected: value,
      onSelected: onChanged,
      labelStyle: TextStyle(
        fontSize: 12,
        color: value ? accent : AppColors.textSecondary,
      ),
      selectedColor: accent.withValues(alpha: 0.14),
      backgroundColor: AppColors.surface,
      side: BorderSide(color: value ? accent : AppColors.outline),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

/// 复制文本并弹出提示。
Future<void> copyGeneratorText(
  BuildContext context,
  String text,
  String label,
) async {
  if (text.isEmpty) return;
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('${gs.copied} $label'),
        duration: const Duration(seconds: 1),
      ),
    );
}
