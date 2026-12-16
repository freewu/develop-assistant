import 'package:flutter/material.dart';

import 'handbook_page.dart';

/// 「手册」tab：用一个内嵌 [Navigator] 承载「手册列表 → 某部手册阅读页」
/// 的跳转，这样进入阅读页后，外层的导航菜单（侧边栏 / 底部栏）仍然保留。
class HandbookTab extends StatefulWidget {
  const HandbookTab({super.key, this.active = true});

  /// 当前是否停留在手册 tab；只有停在手册 tab 时才接管系统返回键，
  /// 否则隐藏的 tab 会抢走返回事件。
  final bool active;

  @override
  State<HandbookTab> createState() => _HandbookTabState();
}

class _HandbookTabState extends State<HandbookTab> {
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
          builder: (_) => const HandbookPage(),
        ),
      ),
    );
  }
}
