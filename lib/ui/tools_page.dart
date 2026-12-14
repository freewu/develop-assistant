import 'package:flutter/material.dart';

import '../l10n/app_i18n.dart';
import '../state/app_appearance.dart';
import '../theme/app_theme.dart';
import 'tools/tool_catalog.dart';

/// 「工具」页：以应用商店的风格列出内置的开发者小工具，点开即可使用。
///
/// 工具按 [visibleTools] 的顺序排列；一个都没有时显示空态（工具正在从
/// magic-tools 逐步迁入）。有关键词时按名称与卖点过滤，大小写不敏感。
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

class _ToolsBodyState extends State<_ToolsBody> {
  final TextEditingController _search = TextEditingController();

  /// 当前的搜索关键词（原样保存，比较时再转小写）。
  String _query = '';

  bool get _searching => _query.trim().isNotEmpty;

  /// 按名称与卖点过滤，关键词前后空格忽略、大小写不敏感。
  List<ToolInfo> get _matched {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return visibleTools;
    return <ToolInfo>[
      for (final tool in visibleTools)
        if (tool.name.toLowerCase().contains(query) ||
            tool.tagline.toLowerCase().contains(query))
          tool,
    ];
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final tools = visibleTools;
    if (tools.isEmpty) {
      return Column(
        children: [_buildHeader(0), const Expanded(child: _EmptyTools())],
      );
    }

    final matched = _matched;
    return Column(
      children: [
        _buildHeader(tools.length),
        _buildSearchBar(),
        Expanded(
          child: CustomScrollView(
            slivers: [
              if (matched.isEmpty)
                _emptyResults()
              else ...[
                if (_searching)
                  _sectionHeader(
                    icon: Icons.search_rounded,
                    title: t.toolsSearchResults,
                    trailing: t.toolsCount(matched.length),
                  ),
                _grid(matched),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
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
          hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 17,
            color: AppColors.textSecondary,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 38),
          suffixIcon: _searching
              ? IconButton(
                  key: const Key('tools-search-clear'),
                  tooltip: t.toolsSearchClear,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: _clearSearch,
                )
              : null,
          suffixIconConstraints: const BoxConstraints(minWidth: 38),
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.textSecondary.withValues(alpha: 0.22),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.textSecondary.withValues(alpha: 0.22),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    );
  }

  /// 搜不到时的空态：说明 + 清空按钮。
  Widget _emptyResults() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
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

  Widget _grid(List<ToolInfo> tools) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid.builder(
        // 卡片是「上图标、下名称」的方形格子，宽度取 132：1440 宽时排 10 列，
        // 手机（390）排三列
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 132,
          mainAxisExtent: 104,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: tools.length,
        itemBuilder: (context, index) => _ToolCard(tool: tools[index]),
      ),
    );
  }

  Widget _sectionHeader({
    required IconData icon,
    required String title,
    required String trailing,
  }) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
      sliver: SliverToBoxAdapter(
        child: Row(
          children: [
            Icon(icon, size: 15, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              trailing,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: Row(
        children: [
          Icon(Icons.apps_rounded, size: 19, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            t.toolsTitle,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              t.toolsCount(count),
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              t.toolsOffline,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// 一个工具都没有时的空态。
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

/// 商店风格的应用卡片：上面是图标，下面是工具名称（居中，最多两行）。
class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.tool});

  final ToolInfo tool;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tool.color.withValues(alpha: 0.14),
            AppColors.surface,
            AppColors.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tool.color.withValues(alpha: 0.28)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: tool.pageBuilder)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 13, 10, 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        tool.color.withValues(alpha: 0.9),
                        tool.color.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                  child: Icon(
                    tool.icon,
                    size: 21,
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tool.name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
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
