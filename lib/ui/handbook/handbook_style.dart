import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// 手册标识色：Java / Java 8 / Java 27 橙、PHP 紫、Python 青、C++ 黄绿、C 绿、C# 紫、Go 青、Rust 橙、React 青、Node.js 绿、Vue 绿、Angular 红，
/// 以及 HTML 橙、CSS 青、JavaScript 黄、TypeScript 红、Kotlin 紫、Bash 绿、Swift 橙、MongoDB 绿、PostgreSQL 青、MySQL 橙、SQLite 青、Dart 青、Ruby 红、Erlang 橙、Chrome 青、VS Code 蓝、eBPF 青绿、Just 青。
Color handbookAccent(String slug) => switch (slug) {
  'java' => AppColors.orange,
  'java8' => AppColors.orange,
  'java27' => AppColors.orange,
  'php' => AppColors.violet,
  'python' => AppColors.secondary,
  'cpp' => AppColors.tertiary,
  'c' => AppColors.primary,
  'cs' => AppColors.violet,
  'go' => AppColors.secondary,
  'rust' => AppColors.orange,
  'react' => AppColors.secondary,
  'nodejs' => AppColors.primary,
  'vue' => AppColors.primary,
  'angular' => AppColors.error,
  'html' => AppColors.orange,
  'css' => AppColors.secondary,
  'js' => AppColors.warning,
  'typescript' => AppColors.error,
  'kotlin' => AppColors.violet,
  'bash' => AppColors.primary,
  'swift' => AppColors.orange,
  'mongodb' => AppColors.primary,
  'postgresql' => AppColors.secondary,
  'mysql' => AppColors.orange,
  'sqlite' => AppColors.secondary,
  'dart' => AppColors.secondary,
  'ruby' => AppColors.error,
  'erlang' => AppColors.orange,
  'chrome' => AppColors.secondary,
  'vscode' => AppColors.secondary,
  'ebpf' => AppColors.secondary,
  'just' => AppColors.secondary,
  _ => AppColors.primary,
};

/// 手册图标：与标识色一起用在卡片和标题栏上。
IconData handbookIcon(String slug) => switch (slug) {
  'java' => Icons.coffee_rounded,
  'java8' => Icons.coffee_rounded,
  'java27' => Icons.coffee_rounded,
  'php' => Icons.web_rounded,
  'python' => Icons.terminal_rounded,
  'cpp' => Icons.memory_rounded,
  'c' => Icons.code_rounded,
  'cs' => Icons.tag_rounded,
  'go' => Icons.bolt_rounded,
  'rust' => Icons.handyman_rounded,
  'react' => Icons.science_rounded,
  'nodejs' => Icons.dns_rounded,
  'vue' => Icons.layers_rounded,
  'angular' => Icons.shield_rounded,
  'html' => Icons.web_rounded,
  'css' => Icons.palette_rounded,
  'js' => Icons.javascript_rounded,
  'typescript' => Icons.code_rounded,
  'kotlin' => Icons.memory_rounded,
  'bash' => Icons.terminal_rounded,
  'swift' => Icons.rocket_launch_rounded,
  'mongodb' => Icons.inventory_2_rounded,
  'postgresql' => Icons.table_chart_rounded,
  'mysql' => Icons.storage_rounded,
  'sqlite' => Icons.data_object_rounded,
  'dart' => Icons.flutter_dash,
  'ruby' => Icons.diamond_rounded,
  'erlang' => Icons.hub_rounded,
  'chrome' => Icons.extension_rounded,
  'vscode' => Icons.developer_mode_rounded,
  'ebpf' => Icons.sensors_rounded,
  'just' => Icons.playlist_play_rounded,
  _ => Icons.menu_book_rounded,
};

/// 手册页搜索框：样式与「命令」页搜索框一致。
class HandbookSearchField extends StatelessWidget {
  const HandbookSearchField({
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
    return TextField(
      key: fieldKey,
      controller: controller,
      textInputAction: TextInputAction.search,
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
                onPressed: onClear,
              )
            : null,
        suffixIconConstraints: const BoxConstraints(minWidth: 38),
        contentPadding: const EdgeInsets.symmetric(vertical: 11),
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
    );
  }
}

/// 搜索 / 加载失败等空态卡片：图标 + 标题 + 说明 + 可选按钮。
class HandbookEmptyState extends StatelessWidget {
  const HandbookEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    this.titleKey,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String hint;
  final Key? titleKey;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 34,
            color: AppColors.textSecondary.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            key: titleKey,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.close_rounded, size: 15),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
