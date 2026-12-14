import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// 工具页面的外壳：标题栏（工具名 + 一行卖点）+ 居中限宽的内容区。
///
/// 各工具页都由工具页的卡片压栈打开，外层 tab 的导航栏仍然保留，所以自带
/// 一个 [AppBar] 提供返回按钮。
class ToolScaffold extends StatelessWidget {
  const ToolScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.maxWidth = 760,
  });

  final String title;

  /// 标题下方的一句话说明，通常取工具卖点。
  final String? subtitle;

  final Widget child;

  /// 内容区的最大宽度：表单类工具有 760 就够，双栏工具可以放宽。
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            child: child,
          ),
        ),
      ),
    );
  }
}
