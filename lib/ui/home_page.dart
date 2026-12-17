import 'package:flutter/material.dart';

import '../l10n/app_i18n.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import 'commands/commands_tab.dart';
import 'handbook/handbook_tab.dart';
import 'settings_page.dart';
import 'tools/tools_tab.dart';

/// 应用主框架：命令 / 工具 / 手册 / 设置四个页面。
///
/// 宽屏用 [NavigationRail] 侧栏，窄屏用 [NavigationBar] 底部栏；命令 / 工具 /
/// 手册 tab 内部各自维护一个 [Navigator]，所以进到详情后再切换 tab，返回栈不丢。
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.settings});

  /// 设置控制器，设置页直接读写它。
  final SettingsController settings;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// 当前选中的 tab：0 命令，1 工具，2 手册，3 设置。
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 940;
        final body = IndexedStack(
          index: _index,
          children: [
            CommandsTab(active: _index == 0),
            ToolsTab(active: _index == 1),
            HandbookTab(active: _index == 2),
            SettingsPage(controller: widget.settings),
          ],
        );

        if (wide) {
          final labelFontFamily = appTextFontFamily(context);
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  NavigationRail(
                    backgroundColor: AppColors.surface,
                    selectedIndex: _index,
                    onDestinationSelected: (index) =>
                        setState(() => _index = index),
                    labelType: NavigationRailLabelType.all,
                    selectedIconTheme: IconThemeData(color: AppColors.primary),
                    unselectedIconTheme: IconThemeData(
                      color: AppColors.textSecondary,
                    ),
                    selectedLabelTextStyle: TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      fontFamily: labelFontFamily,
                    ),
                    unselectedLabelTextStyle: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontFamily: labelFontFamily,
                    ),
                    indicatorColor: AppColors.primary.withValues(alpha: 0.15),
                    leading: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: _Logo(),
                    ),
                    destinations: [
                      NavigationRailDestination(
                        icon: const Icon(Icons.terminal_outlined),
                        selectedIcon: const Icon(Icons.terminal),
                        label: Text(t.navCommands),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.apps_outlined),
                        selectedIcon: const Icon(Icons.apps),
                        label: Text(t.navTools),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.menu_book_outlined),
                        selectedIcon: const Icon(Icons.menu_book_rounded),
                        label: Text(t.navHandbook),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.settings_outlined),
                        selectedIcon: const Icon(Icons.settings),
                        label: Text(t.navSettings),
                      ),
                    ],
                  ),
                  Container(width: 1, color: AppColors.outline),
                  Expanded(child: body),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(child: body),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (index) => setState(() => _index = index),
            height: 62,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.terminal_outlined),
                selectedIcon: const Icon(Icons.terminal),
                label: t.navCommands,
              ),
              NavigationDestination(
                icon: const Icon(Icons.apps_outlined),
                selectedIcon: const Icon(Icons.apps),
                label: t.navTools,
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book_rounded),
                label: t.navHandbook,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: t.navSettings,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
      ),
      child: Icon(Icons.terminal_rounded, size: 20, color: AppColors.onPrimary),
    );
  }
}
