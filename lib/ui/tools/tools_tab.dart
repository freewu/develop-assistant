import 'package:flutter/material.dart';

import '../tools_page.dart';

/// 「工具」tab：用一个内嵌 [Navigator] 承载「工具列表 → 具体工具」的跳转，
/// 这样打开某个工具后，外层的导航菜单（侧边栏 / 底部栏）仍然保留。
class ToolsTab extends StatefulWidget {
  const ToolsTab({super.key, this.active = true});

  /// 当前是否停留在工具 tab；只有停在工具 tab 时才接管系统返回键，
  /// 否则隐藏的 tab 会抢走返回事件。
  final bool active;

  @override
  State<ToolsTab> createState() => _ToolsTabState();
}

class _ToolsTabState extends State<ToolsTab> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return NavigatorPopHandler<Object?>(
      enabled: widget.active,
      onPopWithResult: (_) => _navigatorKey.currentState?.maybePop(),
      child: Navigator(
        key: _navigatorKey,
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ToolsPage(),
        ),
      ),
    );
  }
}
