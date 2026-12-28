import 'package:flutter/material.dart';

import '../l10n/app_i18n.dart';
import '../state/app_appearance.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import 'tools/tool_catalog.dart';
import 'widgets/filter_bar.dart';
import 'widgets/pin_widgets.dart';

/// 「工具」页：按分类分组的应用墙，样式对齐 magic-tools 的应用商店——
///
/// - 顶部工具栏：搜索框 + 分类下拉 + 过滤后的应用总数；
/// - 每个分类一条虚线分割（分类名 + 数量），下面一排「图标 + 名称」的小卡片；
/// - 点卡片打开工具页。
///
/// 搜索匹配工具名、卖点与分类名，关键词前后空格忽略、大小写不敏感。
class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 工具页在工具 tab 的内嵌 Navigator 里，外层 setState 不会重跑路由 builder，
    // 所以自己监听设置与外观变化：置顶、切主题 / 语言后列表要跟着重建。
    return ListenableBuilder(
      listenable: currentSettings ?? appAppearanceRevision,
      // 不能返回 const：置顶 / 语言 / 配色切换后要真的重建，否则列表不会更新。
      builder: (context, _) => _ToolsBody(),
    );
  }
}

class _ToolsBody extends StatefulWidget {
  const _ToolsBody();

  @override
  State<_ToolsBody> createState() => _ToolsBodyState();
}

class _ToolsBodyState extends State<_ToolsBody> with AppAppearanceAware {
  final TextEditingController _search = TextEditingController();

  /// 当前的搜索关键词（原样保存，比较时再转小写）。
  String _query = '';

  /// 当前选中的分类，null 表示「全部分类」。
  ToolCategory? _category;

  bool get _searching => _query.trim().isNotEmpty;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  Future<void> _togglePin(ToolInfo tool) async {
    final settings = currentSettings;
    if (settings == null) return;
    await togglePinWithFeedback(
      context,
      toggle: () => settings.togglePinned(PinnedKind.tool, tool.id),
      limit: settings.pinnedLimit,
    );
  }

  /// 只保留分类名 / 工具名 / 卖点命中关键词的工具。
  bool _matches(ToolInfo tool, String query) {
    if (query.isEmpty) return true;
    final category = tool.category;
    return tool.name.toLowerCase().contains(query) ||
        tool.tagline.toLowerCase().contains(query) ||
        category.label.toLowerCase().contains(query);
  }

  /// 过滤后的工具，保持 [kTools] 里的顺序。
  List<ToolInfo> get _matched {
    final query = _query.trim().toLowerCase();
    return <ToolInfo>[
      for (final tool in kTools)
        if (tool.isAvailable &&
            (_category == null || tool.category == _category) &&
            _matches(tool, query))
          tool,
    ];
  }

  /// 下拉里只列出「确实有工具」的分类。
  List<ToolCategory> get _categories => <ToolCategory>[
    for (final category in ToolCategory.values)
      if (kTools.any((tool) => tool.isAvailable && tool.category == category))
        category,
  ];

  @override
  Widget build(BuildContext context) {
    // 分类筛选失效（比如该分类的工具都被语言过滤掉了）时回落到「全部分类」。
    if (_category != null && !_categories.contains(_category)) {
      _category = null;
    }

    if (kTools.every((tool) => !tool.isAvailable)) {
      return Column(
        children: [
          _buildHeader(0),
          const Expanded(child: _EmptyTools()),
        ],
      );
    }

    final matched = _matched;
    final filtering = _searching || _category != null;
    final settings = currentSettings;
    final pinnedIds = settings?.pinnedTools ?? const <String>[];
    final pinnedLimit =
        settings?.pinnedLimit ?? SettingsController.defaultPinnedLimit;
    final pinned = <ToolInfo>[];
    final others = <ToolInfo>[];
    final source = filtering
        ? matched
        : <ToolInfo>[
            for (final tool in kTools)
              if (tool.isAvailable) tool,
          ];
    for (final tool in source) {
      if (!filtering && pinnedIds.contains(tool.id)) {
        pinned.add(tool);
      } else {
        others.add(tool);
      }
    }
    final showPinned = !filtering && pinned.isNotEmpty;
    final grouped = filtering ? matched : others;
    return Column(
      children: [
        _buildHeader(matched.length),
        _buildToolbar(),
        Expanded(
          child: matched.isEmpty
              ? _emptyResults()
              : _categoryGroups(
                  grouped,
                  pinned: pinned,
                  pinnedIds: pinnedIds,
                  pinnedLimit: pinnedLimit,
                  showPinned: showPinned,
                ),
        ),
      ],
    );
  }

  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 窄屏放不下「标题 + 计数 + 副标题」，隐藏副标题并允许标题收缩。
          final compact = constraints.maxWidth < 560;
          final title = Text(
            t.toolsTitle,
            key: const Key('tools-title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          );
          return Row(
            children: [
              Icon(Icons.apps_rounded, size: 19, color: AppColors.primary),
              const SizedBox(width: 8),
              if (compact) Flexible(child: title) else title,
              const SizedBox(width: 10),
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
                    t.toolsCount(count),
                    key: const Key('tools-count'),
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
                    t.toolsOffline,
                    key: const Key('tools-offline'),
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

  /// 工具栏：左搜索框 + 分类下拉（与命令页共用控件，同高、同宽对齐）。
  Widget _buildToolbar() {
    return Padding(
      padding: kFilterBarPadding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final selectWidth = categorySelectWidth(constraints.maxWidth);
          return SizedBox(
            height: kFilterBarHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: FilterSearchField(
                    fieldKey: const Key('tools-search'),
                    controller: _search,
                    hintText: t.toolsSearchHint,
                    clearTooltip: t.toolsSearchClear,
                    clearKey: const Key('tools-search-clear'),
                    searching: _searching,
                    onChanged: (value) => setState(() => _query = value),
                    onClear: _clearSearch,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: selectWidth,
                  child: _CategoryDropdown(
                    categories: _categories,
                    value: _category,
                    onChanged: (value) => setState(() => _category = value),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 分类分组列表：可以前置一个置顶分区（虚线分割 + 一行小卡片）。
  Widget _categoryGroups(
    List<ToolInfo> matched, {
    required List<ToolInfo> pinned,
    required List<String> pinnedIds,
    required int pinnedLimit,
    required bool showPinned,
  }) {
    final groups = <(ToolCategory, List<ToolInfo>)>[
      for (final category in ToolCategory.values)
        if (matched.any((tool) => tool.category == category))
          (
            category,
            [
              for (final tool in matched)
                if (tool.category == category) tool,
            ],
          ),
    ];
    final offset = showPinned ? 1 : 0;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: groups.length + offset,
      itemBuilder: (context, index) {
        if (showPinned && index == 0) {
          return Column(
            key: const Key('tools-pinned'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PinnedSectionHeader(
                title: t.toolsPinned,
                count: pinned.length,
                limit: pinnedLimit,
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final tool in pinned)
                    _ToolTile(
                      key: Key('tool-${tool.id}'),
                      tool: tool,
                      pinned: true,
                      onTogglePin: () => _togglePin(tool),
                    ),
                ],
              ),
            ],
          );
        }
        final (category, tools) = groups[index - offset];
        return _ToolGroup(
          category: category,
          tools: tools,
          pinnedIds: pinnedIds,
          onTogglePin: _togglePin,
        );
      },
    );
  }

  /// 搜不到时的空态：说明 + 清空按钮。
  Widget _emptyResults() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 34,
              color: AppColors.textSecondary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 12),
            Text(
              t.toolsSearchEmpty,
              key: const Key('tools-search-empty'),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              t.toolsSearchEmptyHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: _clearSearch,
              icon: const Icon(Icons.close_rounded, size: 15),
              label: Text(t.toolsSearchClear),
            ),
          ],
        ),
      ),
    );
  }
}

/// 工具分类的图标与颜色，和命令页的领域下拉保持同一套视觉语言。
IconData _toolCategoryIcon(ToolCategory? category) => switch (category) {
  ToolCategory.codec => Icons.swap_horiz_rounded,
  ToolCategory.crypto => Icons.enhanced_encryption_rounded,
  ToolCategory.hash => Icons.fingerprint_rounded,
  ToolCategory.value => Icons.calculate_rounded,
  ToolCategory.formatter => Icons.auto_fix_high_rounded,
  ToolCategory.generator => Icons.auto_awesome_rounded,
  ToolCategory.network => Icons.lan_rounded,
  ToolCategory.ops => Icons.miscellaneous_services_rounded,
  ToolCategory.other => Icons.widgets_rounded,
  null => Icons.apps_rounded,
};

Color _toolCategoryColor(ToolCategory? category) => switch (category) {
  ToolCategory.codec => AppColors.secondary,
  ToolCategory.crypto => AppColors.violet,
  ToolCategory.hash => AppColors.orange,
  ToolCategory.value => AppColors.tertiary,
  ToolCategory.formatter => AppColors.primary,
  ToolCategory.generator => AppColors.violet,
  ToolCategory.network => AppColors.secondary,
  ToolCategory.ops => AppColors.primary,
  ToolCategory.other => AppColors.warning,
  null => AppColors.textSecondary,
};

/// 分类下拉：宽度由外层按与命令页相同的规则给，与搜索框同高。
class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({
    required this.categories,
    required this.value,
    required this.onChanged,
  });

  final List<ToolCategory> categories;
  final ToolCategory? value;
  final ValueChanged<ToolCategory?> onChanged;

  Widget _label(ToolCategory? category, String label, {required bool strong}) {
    return Row(
      children: [
        Icon(
          _toolCategoryIcon(category),
          size: 14,
          color: _toolCategoryColor(category),
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FilterSelectBox(
      boxKey: const Key('tools-category-box'),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ToolCategory?>(
          key: const Key('tools-category'),
          value: value,
          isDense: true,
          isExpanded: true,
          icon: Icon(
            Icons.expand_more_rounded,
            size: 17,
            color: AppColors.textSecondary,
          ),
          dropdownColor: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          style: TextStyle(
            fontSize: 12.5,
            color: AppColors.textPrimary,
            fontFamily: appTextFontFamily(context),
          ),
          selectedItemBuilder: (context) => <Widget>[
            _label(null, t.toolsCategoryAll, strong: true),
            for (final category in categories)
              _label(category, category.label, strong: true),
          ],
          items: <DropdownMenuItem<ToolCategory?>>[
            DropdownMenuItem<ToolCategory?>(
              key: const Key('tools-category-item-all'),
              value: null,
              child: _label(null, t.toolsCategoryAll, strong: false),
            ),
            for (final category in categories)
              DropdownMenuItem<ToolCategory?>(
                key: Key('tools-category-item-${category.name}'),
                value: category,
                child: _label(category, category.label, strong: false),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

/// 一个分类：虚线分割（名称 + 数量）+ 该分类下的小卡片。
class _ToolGroup extends StatelessWidget {
  const _ToolGroup({
    required this.category,
    required this.tools,
    required this.pinnedIds,
    required this.onTogglePin,
  });

  final ToolCategory category;
  final List<ToolInfo> tools;
  final List<String> pinnedIds;
  final ValueChanged<ToolInfo> onTogglePin;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Row(
            children: [
              Text(
                category.label,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '( ${tools.length} )',
                style: TextStyle(
                  color: AppColors.textSecondary.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DashedLine(
                  color: AppColors.textSecondary.withValues(alpha: 0.28),
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final tool in tools)
              _ToolTile(
                key: Key('tool-${tool.id}'),
                tool: tool,
                pinned: pinnedIds.contains(tool.id),
                onTogglePin: () => onTogglePin(tool),
              ),
          ],
        ),
      ],
    );
  }
}

/// 一个工具卡片：图标 + 名称 + 卖点，尺寸与配色对齐「命令」页的手册卡片
/// （168 × 118，左上角渐变色块 + 圆角边框，悬停高亮，右上角图钉）。
class _ToolTile extends StatefulWidget {
  const _ToolTile({
    super.key,
    required this.tool,
    required this.pinned,
    required this.onTogglePin,
  });

  final ToolInfo tool;
  final bool pinned;
  final VoidCallback onTogglePin;

  @override
  State<_ToolTile> createState() => _ToolTileState();
}

class _ToolTileState extends State<_ToolTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tool = widget.tool;
    final accent = tool.color;
    return SizedBox(
      width: 168,
      height: 118,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accent.withValues(alpha: _hovered ? 0.2 : 0.14),
                AppColors.surface,
                AppColors.surface,
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: accent.withValues(
                alpha: _hovered || widget.pinned ? 0.55 : 0.28,
              ),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Positioned.fill(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(
                      context,
                    ).push(MaterialPageRoute<void>(builder: tool.pageBuilder)),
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
                                  accent.withValues(alpha: 0.9),
                                  accent.withValues(alpha: 0.55),
                                ],
                              ),
                            ),
                            child: Icon(
                              tool.icon,
                              size: 18,
                              color: AppColors.onSwatchLight,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Text(
                              tool.name,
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
                            tool.tagline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                    key: Key('tool-pin-${tool.id}'),
                    pinned: widget.pinned,
                    onPressed: widget.onTogglePin,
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

class _EmptyTools extends StatelessWidget {
  const _EmptyTools();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.widgets_outlined,
              size: 34,
              color: AppColors.textSecondary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 12),
            Text(
              t.toolsEmpty,
              key: const Key('tools-empty'),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              t.toolsEmptyHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
