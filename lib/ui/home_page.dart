import 'package:flutter/material.dart';

import '../l10n/app_i18n.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import 'commands/commands_tab.dart';
import 'handbook/handbook_tab.dart';
import 'settings_page.dart';
import 'tools/tools_tab.dart';

/// 应用主框架：命令 / 工具 / 手册 / 设置四个页面，顶部固定导航切换。
///
/// 命令 / 工具 / 手册 tab 内部各自维护一个 [Navigator]，所以进到详情后再切换
/// tab，返回栈不丢。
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
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopNavigation(
              selectedIndex: _index,
              onSelected: (index) => setState(() => _index = index),
            ),
            Expanded(
              child: IndexedStack(
                index: _index,
                children: [
                  CommandsTab(active: _index == 0),
                  ToolsTab(active: _index == 1),
                  HandbookTab(active: _index == 2),
                  SettingsPage(controller: widget.settings),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 固定在页面顶部的导航栏：宽屏带品牌标识，窄屏只保留四个 tab。
class _TopNavigation extends StatelessWidget {
  const _TopNavigation({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final labelFontFamily = appTextFontFamily(context);
    final width = MediaQuery.sizeOf(context).width;
    final showBrand = width >= 620;
    final destinations =
        <({Key key, IconData icon, IconData selectedIcon, String label})>[
          (
            key: const Key('nav-tab-commands'),
            icon: Icons.terminal_outlined,
            selectedIcon: Icons.terminal,
            label: t.navCommands,
          ),
          (
            key: const Key('nav-tab-tools'),
            icon: Icons.apps_outlined,
            selectedIcon: Icons.apps,
            label: t.navTools,
          ),
          (
            key: const Key('nav-tab-handbook'),
            icon: Icons.menu_book_outlined,
            selectedIcon: Icons.menu_book_rounded,
            label: t.navHandbook,
          ),
          (
            key: const Key('nav-tab-settings'),
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings,
            label: t.navSettings,
          ),
        ];

    return DecoratedBox(
      key: const Key('home-top-nav'),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.outline)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Row(
              children: [
                if (showBrand) ...[
                  const _Logo(),
                  const SizedBox(width: 8),
                  Text(
                    t.appTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFamily: labelFontFamily,
                    ),
                  ),
                  const SizedBox(width: 20),
                ],
                Expanded(
                  child: Row(
                    children: [
                      for (var i = 0; i < destinations.length; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        Expanded(
                          child: _NavTab(
                            buttonKey: destinations[i].key,
                            icon: destinations[i].icon,
                            selectedIcon: destinations[i].selectedIcon,
                            label: destinations[i].label,
                            selected: selectedIndex == i,
                            fontFamily: labelFontFamily,
                            onTap: () => onSelected(i),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.buttonKey,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.fontFamily,
    required this.onTap,
  });

  final Key buttonKey;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final String? fontFamily;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? AppColors.primary.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: buttonKey,
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(selected ? selectedIcon : icon, size: 20, color: color),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: color,
                    fontSize: 11.5,
                    height: 1.2,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    fontFamily: fontFamily,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
