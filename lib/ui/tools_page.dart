import 'package:flutter/material.dart';

import '../l10n/app_i18n.dart';
import '../state/app_appearance.dart';
import '../theme/app_theme.dart';
import 'tools/tool_catalog.dart';
import 'widgets/filter_bar.dart';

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
    // 所以自己监听外观变化：切主题 / 语言后列表要跟着重建。
    return ListenableBuilder(
      listenable: appAppearanceRevision,
      // 不能返回 const：语言 / 配色切换后要真的重建，否则文案不会跟着变
      builder: (context, _) => const _ToolsBody(),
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
    return Column(
      children: [
        _buildHeader(matched.length),
        _buildToolbar(),
        Expanded(
          child: matched.isEmpty ? _emptyResults() : _categoryGroups(matched),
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

  /// 工具栏：左搜索框 + 分类下拉（与命令页同高、同宽对齐）。
  Widget _buildToolbar() {
    final border = BorderSide(
      color: AppColors.textSecondary.withValues(alpha: 0.22),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final selectWidth = categorySelectWidth(constraints.maxWidth);
          return SizedBox(
            height: kFilterBarHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('tools-search'),
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(fontSize: 13),
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.surface,
                      hintText: t.toolsSearchHint,
                      hintStyle: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 17,
                        color: AppColors.textSecondary,
                      ),
                      prefixIconConstraints: const BoxConstraints(minWidth: 36),
                      suffixIcon: _searching
                          ? IconButton(
                              key: const Key('tools-search-clear'),
                              tooltip: t.toolsSearchClear,
                              icon: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(
                                width: 32,
                                height: 32,
                              ),
                              onPressed: _clearSearch,
                            )
                          : null,
                      suffixIconConstraints: const BoxConstraints(minWidth: 36),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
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

  /// 分类分组列表：虚线分割 + 一行小卡片。
  Widget _categoryGroups(List<ToolInfo> matched) {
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

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final (category, tools) = groups[index];
        return _ToolGroup(category: category, tools: tools);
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
    return Container(
      key: const Key('tools-category-box'),
      height: kFilterBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textSecondary.withValues(alpha: 0.22),
        ),
      ),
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
          style: TextStyle(fontSize: 12.5, color: AppColors.textPrimary),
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
  const _ToolGroup({required this.category, required this.tools});

  final ToolCategory category;
  final List<ToolInfo> tools;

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
                child: _DashedLine(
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
              _ToolTile(key: Key('tool-${tool.id}'), tool: tool),
          ],
        ),
      ],
    );
  }
}

/// 一条水平虚线（1px，4px 实 / 4px 空）。
class _DashedLine extends StatelessWidget {
  const _DashedLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      child: CustomPaint(
        painter: _DashedLinePainter(color),
        size: Size.infinite,
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 4.0;
    for (double x = 0; x < size.width; x += dash + gap) {
      final end = (x + dash).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, 0.5), Offset(end, 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// 一个工具卡片：图标 + 名称 + 卖点，尺寸与配色对齐「命令」页的手册卡片
/// （168 × 118，左上角渐变色块 + 圆角边框，悬停高亮）。
class _ToolTile extends StatefulWidget {
  const _ToolTile({super.key, required this.tool});

  final ToolInfo tool;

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
              color: accent.withValues(alpha: _hovered ? 0.55 : 0.28),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () =>
                  Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: tool.pageBuilder)),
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
                        color: AppColors.onPrimary,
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
