import 'package:flutter/material.dart';

import '../../l10n/app_i18n.dart';
import '../../models/command_models.dart';
import '../../services/command_store.dart';
import '../../state/app_appearance.dart';
import '../../state/settings_controller.dart';
import '../../theme/app_theme.dart';
import '../widgets/filter_bar.dart';
import '../widgets/pin_widgets.dart';
import 'cheatsheet_page.dart';
import 'command_actions.dart';
import 'command_icon.dart';

const SliverGridDelegateWithMaxCrossAxisExtent _sheetGridDelegate =
    SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 168,
      mainAxisExtent: 118,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
    );

/// 「命令」页：以应用商店的风格列出 90 部命令速查手册。
///
/// 顶部搜索框在**全部**手册的命令与说明里检索；下面的领域筛选条按
/// 「系统与 Shell / 容器与 Kubernetes / 数据库……」缩小范围。点卡片进入
/// 详情页，那里可以按分组折叠浏览、页内搜索并一键复制命令。
class CommandsPage extends StatelessWidget {
  const CommandsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 页面在内嵌 Navigator 的路由里，外层 setState 不会重跑路由 builder，
    // 所以自己监听设置：置顶 / 主题 / 语言切换后要立刻刷新。
    return ListenableBuilder(
      listenable: currentSettings ?? appAppearanceRevision,
      // 不能返回 const：置顶变化后要真的重建。
      builder: (context, _) => _CommandsBody(),
    );
  }
}

class _CommandsBody extends StatefulWidget {
  const _CommandsBody();

  @override
  State<_CommandsBody> createState() => _CommandsBodyState();
}

class _CommandsBodyState extends State<_CommandsBody> with AppAppearanceAware {
  final TextEditingController _search = TextEditingController();

  /// 全局搜索关键词（原样保存，查询时再 trim）。
  String _query = '';

  /// 当前选中的领域（null 表示全部）。
  String? _category;

  /// 数据源只打开一次；失败时允许点「重试」重新打开。
  late Future<CommandStore> _store = CommandStore.instance();

  bool get _searching => _query.trim().isNotEmpty;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(CheatSheet sheet) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CheatSheetPage(sheet: sheet)),
    );
  }

  Future<void> _togglePin(CheatSheet sheet) async {
    final settings = currentSettings;
    if (settings == null) return;
    await togglePinWithFeedback(
      context,
      toggle: () => settings.togglePinned(PinnedKind.command, sheet.slug),
      limit: settings.pinnedLimit,
    );
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CommandStore>(
      future: _store,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _loadError(
            () => setState(() => _store = CommandStore.instance()),
          );
        }
        final store = snapshot.data;
        if (store == null) {
          return const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        return _buildLoaded(store);
      },
    );
  }

  Widget _loadError(VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 32, color: AppColors.error),
            const SizedBox(height: 12),
            Text(
              ct.loadFailed,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(ct.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoaded(CommandStore store) {
    final categories = store.categories();
    final sheets = store.cheatSheets(categoryKey: _category);
    final hits = _searching ? store.search(_query) : const <CommandEntry>[];
    final sheetHits = _searching
        ? store.searchSheets(_query)
        : const <CheatSheet>[];
    final settings = currentSettings;
    final pinnedIds = settings?.pinnedCommands ?? const <String>[];
    final pinnedLimit =
        settings?.pinnedLimit ?? SettingsController.defaultPinnedLimit;

    return Column(
      children: [
        _header(store),
        _filterRow(categories),
        Expanded(
          child: _searching
              ? _results(hits, sheetHits, store, pinnedIds)
              : _grid(sheets, pinnedIds, pinnedLimit),
        ),
      ],
    );
  }

  Widget _header(CommandStore store) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 窄屏（手机竖屏）放不下「标题 + 副标题 + 计数」，副标题优先让位。
          final compact = constraints.maxWidth < 560;
          final title = Text(
            ct.title,
            key: const Key('commands-title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          );
          return Row(
            children: [
              Icon(Icons.terminal_rounded, size: 19, color: AppColors.primary),
              const SizedBox(width: 8),
              // 窄屏允许标题收缩；宽屏标题保持自然宽度，让副标题贴到最右侧。
              if (compact) Flexible(child: title) else title,
              const SizedBox(width: 10),
              // 大字号（系统辅助字号）下计数文案可能比屏幕还宽，给它上封顶宽度。
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.45,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    ct.overview(store.totalSheets, store.totalCommands),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (!compact) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    ct.subtitle,
                    key: const Key('commands-subtitle'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// 搜索框 + 领域下拉同一行（搜索时下拉让位，搜索框铺满）。
  Widget _filterRow(List<CommandCategory> categories) {
    return Padding(
      padding: kFilterBarPadding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final field = _searchField();
          if (_searching) return field;
          // 窄屏时下拉只留图标 + 名称，宽度规则与工具页共用。
          final selectWidth = categorySelectWidth(constraints.maxWidth);
          return SizedBox(
            height: kFilterBarHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: field),
                const SizedBox(width: 8),
                SizedBox(
                  width: selectWidth,
                  child: _CategorySelect(
                    categories: categories,
                    value: _category,
                    onChanged: (key) => setState(() => _category = key),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _searchField() {
    return FilterSearchField(
      fieldKey: const Key('commands-search'),
      controller: _search,
      hintText: ct.searchHint,
      clearTooltip: ct.searchClear,
      clearKey: const Key('commands-search-clear'),
      searching: _searching,
      onChanged: (value) => setState(() => _query = value),
      onClear: _clearSearch,
    );
  }

  Widget _grid(
    List<CheatSheet> sheets,
    List<String> pinnedIds,
    int pinnedLimit,
  ) {
    if (sheets.isEmpty) return _emptyState();
    final filtered = _category != null;
    final pinned = <CheatSheet>[];
    final others = <CheatSheet>[];
    for (final sheet in sheets) {
      if (!filtered && pinnedIds.contains(sheet.slug)) {
        pinned.add(sheet);
      } else {
        others.add(sheet);
      }
    }
    if (filtered || pinned.isEmpty) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        gridDelegate: _sheetGridDelegate,
        itemCount: sheets.length,
        itemBuilder: (context, index) {
          final sheet = sheets[index];
          return _SheetCard(
            sheet: sheet,
            pinned: pinnedIds.contains(sheet.slug),
            onTap: () => _open(sheet),
            onTogglePin: () => _togglePin(sheet),
          );
        },
      );
    }
    return CustomScrollView(
      key: const Key('commands-pinned-scroll'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(
            child: PinnedSectionHeader(
              key: const Key('commands-pinned'),
              title: ct.pinnedTitle,
              count: pinned.length,
              limit: pinnedLimit,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          sliver: SliverGrid(
            gridDelegate: _sheetGridDelegate,
            delegate: SliverChildBuilderDelegate((context, index) {
              final sheet = pinned[index];
              return _SheetCard(
                sheet: sheet,
                pinned: true,
                onTap: () => _open(sheet),
                onTogglePin: () => _togglePin(sheet),
              );
            }, childCount: pinned.length),
          ),
        ),
        if (others.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            sliver: SliverGrid(
              gridDelegate: _sheetGridDelegate,
              delegate: SliverChildBuilderDelegate((context, index) {
                final sheet = others[index];
                return _SheetCard(
                  sheet: sheet,
                  pinned: false,
                  onTap: () => _open(sheet),
                  onTogglePin: () => _togglePin(sheet),
                );
              }, childCount: others.length),
            ),
          ),
      ],
    );
  }

  /// 全局搜索的结果：上方是按名称命中的命令集，下方是原有命令结果。
  ///
  /// 命令集为空时整个分区不展示；两边都没有命中时才显示空态。
  Widget _results(
    List<CommandEntry> hits,
    List<CheatSheet> sheetHits,
    CommandStore store,
    List<String> pinnedIds,
  ) {
    if (hits.isEmpty && sheetHits.isEmpty) return _emptyState();
    return CustomScrollView(
      slivers: [
        if (sheetHits.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _resultsHeader(
              key: const Key('commands-sheet-results'),
              icon: Icons.menu_book_rounded,
              label: ct.sheetResults,
              count: sheetHits.length,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 168,
                mainAxisExtent: 118,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final sheet = sheetHits[index];
                return _SheetCard(
                  sheet: sheet,
                  pinned: pinnedIds.contains(sheet.slug),
                  onTap: () => _open(sheet),
                  onTogglePin: () => _togglePin(sheet),
                );
              }, childCount: sheetHits.length),
            ),
          ),
        ],
        if (hits.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _resultsHeader(
              key: const Key('commands-hit-results'),
              icon: Icons.search_rounded,
              label: ct.searchResults,
              count: hits.length,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final hit = hits[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == hits.length - 1 ? 0 : 8,
                  ),
                  child: _HitCard(
                    hit: hit,
                    onOpen: () => _openHit(hit, store),
                    onCopy: () => copyCommand(context, hit.command),
                  ),
                );
              }, childCount: hits.length),
            ),
          ),
        ],
      ],
    );
  }

  Widget _resultsHeader({
    required Key key,
    required IconData icon,
    required String label,
    required int count,
  }) {
    return Padding(
      key: key,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 8),
          Text(
            '$count',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  void _openHit(CommandEntry hit, CommandStore store) {
    final sheet = store.cheatSheetById(hit.sheetId ?? -1);
    if (sheet == null || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CheatSheetPage(sheet: sheet, initialQuery: hit.command),
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 34,
            color: AppColors.textSecondary.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 12),
          Text(
            ct.searchEmpty,
            key: const Key('commands-search-empty'),
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            ct.searchEmptyHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: () {
              _clearSearch();
              setState(() => _category = null);
            },
            icon: const Icon(Icons.close_rounded, size: 15),
            label: Text(ct.searchClear),
          ),
        ],
      ),
    );
  }
}

/// 领域筛选条上的图标：没有单独映射，统一用分类图标。
IconData commandIconOf(String categoryKey) => switch (categoryKey) {
  'system' => Icons.terminal_rounded,
  'text' => Icons.text_fields_rounded,
  'netdiag' => Icons.network_check_rounded,
  'benchmark' => Icons.speed_rounded,
  'container' => Icons.inventory_2_rounded,
  'gateway' => Icons.router_rounded,
  'database' => Icons.storage_rounded,
  'mq' => Icons.swap_horiz_rounded,
  'storage' => Icons.dns_rounded,
  'observability' => Icons.monitor_heart_rounded,
  'cicd' => Icons.rocket_launch_rounded,
  'security' => Icons.shield_rounded,
  'virt' => Icons.computer_rounded,
  _ => Icons.terminal_rounded,
};

/// 领域下拉选择：选项为「全部」+ 各分类，菜单项里戴上该分类的手册数。
///
/// 与工具页的分类下拉保持同一外观（圆角填充框 + 右侧展开图标），
/// 换掉原先需要横向滚动的胶囊筛选条。
class _CategorySelect extends StatelessWidget {
  const _CategorySelect({
    required this.categories,
    required this.value,
    required this.onChanged,
  });

  final List<CommandCategory> categories;

  /// 当前选中的分类 key，null 表示全部。
  final String? value;

  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return FilterSelectBox(
      boxKey: const Key('commands-category-box'),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          key: const Key('commands-category'),
          value: value,
          isDense: true,
          isExpanded: true,
          menuMaxHeight: 380,
          borderRadius: BorderRadius.circular(12),
          dropdownColor: AppColors.surface,
          icon: Icon(
            Icons.expand_more_rounded,
            size: 17,
            color: AppColors.textSecondary,
          ),
          style: TextStyle(
            fontSize: 12.5,
            color: AppColors.textPrimary,
            fontFamily: appTextFontFamily(context),
          ),
          selectedItemBuilder: (context) => [
            _categoryLabel(null, ct.allCategories, Icons.apps_rounded),
            for (final category in categories)
              _categoryLabel(
                category.key,
                category.name,
                commandIconOf(category.key),
              ),
          ],
          items: <DropdownMenuItem<String?>>[
            DropdownMenuItem<String?>(
              value: null,
              child: Text(
                ct.allCategories,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
            for (final category in categories)
              DropdownMenuItem<String?>(
                value: category.key,
                child: Row(
                  children: [
                    Icon(
                      commandIconOf(category.key),
                      size: 14,
                      color: commandCategoryColor(category.key),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        category.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${category.sheetCount}',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  /// 收起状态下的文案：图标 + 分类名（数量只在菜单里展示）。
  Widget _categoryLabel(String? key, String label, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: key == null
              ? AppColors.textSecondary
              : commandCategoryColor(key),
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// 商店风格的速查卡片：图标 + 名称 + 命令条数，右上角带图钉。
class _SheetCard extends StatelessWidget {
  const _SheetCard({
    required this.sheet,
    required this.pinned,
    required this.onTap,
    required this.onTogglePin,
  });

  final CheatSheet sheet;
  final bool pinned;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;

  @override
  Widget build(BuildContext context) {
    final color = commandCategoryColor(sheet.categoryKey);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.14),
            AppColors.surface,
            AppColors.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: pinned ? 0.55 : 0.28),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned.fill(
              child: InkWell(
                key: Key('cheatsheet-${sheet.slug}'),
                borderRadius: BorderRadius.circular(16),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              color.withValues(alpha: 0.9),
                              color.withValues(alpha: 0.55),
                            ],
                          ),
                        ),
                        child: Icon(
                          commandIcon(sheet.icon),
                          size: 18,
                          color: AppColors.onSwatchLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Text(
                          sheet.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ct.sheetCommands(sheet.commandCount),
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 2,
              right: 2,
              child: PinButton(
                key: Key('cheatsheet-pin-${sheet.slug}'),
                pinned: pinned,
                onPressed: onTogglePin,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 全局搜索结果卡片：命令 + 说明 + 出处。
class _HitCard extends StatelessWidget {
  const _HitCard({
    required this.hit,
    required this.onOpen,
    required this.onCopy,
  });

  final CommandEntry hit;
  final VoidCallback onOpen;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hit.command,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12.5,
                          height: 1.35,
                          color: AppColors.primary,
                        ),
                      ),
                      if (hit.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          hit.description,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.5,
                            height: 1.45,
                          ),
                        ),
                      ],
                      if (hit.sheetName != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          [hit.sheetName, hit.groupName]
                              .whereType<String>()
                              .where((part) => part.isNotEmpty)
                              .join(' · '),
                          style: TextStyle(
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.85,
                            ),
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: ct.copy,
                  onPressed: onCopy,
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 15,
                    color: AppColors.textSecondary,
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
