import 'package:flutter/material.dart';

import 'commands_page.dart';

/// 「命令」tab：用一个内嵌 [Navigator] 承载「速查列表 → 某部手册」的跳转，
/// 这样进入手册后，外层的导航菜单（侧边栏 / 底部栏）仍然保留。
class CommandsTab extends StatefulWidget {
  const CommandsTab({super.key, this.active = true});

  /// 当前是否停留在命令 tab；只有停在命令 tab 时才接管系统返回键，
  /// 否则隐藏的 tab 会抢走返回事件。
  final bool active;

  @override
  State<CommandsTab> createState() => _CommandsTabState();
}

class _CommandsTabState extends State<CommandsTab> {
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
          builder: (_) => const CommandsPage(),
        ),
      ),
    );
  }
}
