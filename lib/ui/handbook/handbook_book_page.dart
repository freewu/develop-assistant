import 'package:flutter/material.dart';

import '../../l10n/app_i18n.dart';
import '../../models/handbook_models.dart';
import '../../services/handbook_store.dart';
import '../../state/app_appearance.dart';
import '../../state/settings_controller.dart';
import '../../theme/app_theme.dart';
import 'handbook_content.dart';
import 'handbook_language_icon.dart';
import 'handbook_style.dart';

enum _TreeRowKind { section, page }

class _TreeRow {
  const _TreeRow.section(this.section)
    : kind = _TreeRowKind.section,
      page = null;

  const _TreeRow.page(this.page) : kind = _TreeRowKind.page, section = null;

  final _TreeRowKind kind;
  final HandbookSection? section;
  final HandbookPageSummary? page;
}

/// 单部手册的阅读页：左侧只展示该手册的分区与页面目录（可搜索），
/// 右侧展示选中的文章内容；窄屏时目录收进抽屉。
class HandbookBookPage extends StatelessWidget {
  const HandbookBookPage({super.key, required this.store, required this.book});

  final HandbookStore store;
  final Handbook book;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: currentSettings ?? appAppearanceRevision,
      builder: (context, _) => _HandbookBookBody(store: store, book: book),
    );
  }
}

class _HandbookBookBody extends StatefulWidget {
  const _HandbookBookBody({required this.store, required this.book});

  final HandbookStore store;
  final Handbook book;

  @override
  State<_HandbookBookBody> createState() => _HandbookBookBodyState();
}

class _HandbookBookBodyState extends State<_HandbookBookBody>
    with AppAppearanceAware {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _search = TextEditingController();
  final ScrollController _contentScroll = ScrollController();
  final Set<int> _expandedSections = <int>{};

  late final List<HandbookSection> _sections;
  String _query = '';
  int? _selectedPageId;

  bool get _searching => _query.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _sections = widget.store.sections(widget.book.id);
    // 默认落在第一篇，并展开它所在的第一个有内容的分区。
    for (final section in _sections) {
      if (section.pages.isNotEmpty) {
        _selectedPageId = section.pages.first.id;
        _expandedSections.add(section.id);
        break;
      }
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _contentScroll.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  void _selectPage(HandbookPageSummary page) {
    setState(() {
      _selectedPageId = page.id;
      _expandedSections.add(page.sectionId);
    });
    _scaffoldKey.currentState?.closeDrawer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _contentScroll.hasClients) _contentScroll.jumpTo(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 760;
        final treeWidth = (constraints.maxWidth * 0.28)
            .clamp(248.0, 324.0)
            .toDouble();
        final tree = _treePanel();
        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.background,
          appBar: _appBar(narrow),
          drawer: narrow
              ? Drawer(
                  width: (constraints.maxWidth * 0.86)
                      .clamp(240.0, 320.0)
                      .toDouble(),
                  backgroundColor: AppColors.surface,
                  child: SafeArea(child: tree),
                )
              : null,
          body: narrow
              ? _content()
              : Row(
                  children: [
                    SizedBox(width: treeWidth, child: tree),
                    Container(width: 1, color: AppColors.outline),
                    Expanded(child: _content()),
                  ],
                ),
        );
      },
    );
  }

  PreferredSizeWidget _appBar(bool narrow) {
    final accent = handbookAccent(widget.book.slug);
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      leading: narrow
          ? Row(
              children: [
                const BackButton(key: Key('handbook-back')),
                IconButton(
                  key: const Key('handbook-toc-button'),
                  tooltip: ht.title,
                  icon: const Icon(Icons.menu_rounded, size: 20),
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                ),
              ],
            )
          : const BackButton(key: Key('handbook-back')),
      leadingWidth: narrow ? 96 : null,
      titleSpacing: 0,
      title: Row(
        children: [
          HandbookLanguageIcon(slug: widget.book.slug, size: 18, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.book.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${ht.pageCount(widget.book.pageCount)} · '
                  '${ht.sectionCount(widget.book.sectionCount)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _content() {
    final pageId = _selectedPageId;
    final detail = pageId == null ? null : widget.store.pageById(pageId);
    if (detail == null) {
      return ColoredBox(
        color: AppColors.background,
        child: Center(
          child: HandbookEmptyState(
            icon: Icons.menu_book_outlined,
            title: widget.book.name,
            hint: ht.tagline(widget.book.slug),
          ),
        ),
      );
    }
    return HandbookContent(
      store: widget.store,
      detail: detail,
      scrollController: _contentScroll,
      onSelectPage: _selectPage,
    );
  }

  Widget _treePanel() {
    return Container(
      key: const Key('handbook-tree-pane'),
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: HandbookSearchField(
              fieldKey: const Key('handbook-search'),
              controller: _search,
              hintText: ht.tocSearchHint,
              clearTooltip: ht.searchClear,
              clearKey: const Key('handbook-search-clear'),
              searching: _searching,
              onChanged: (value) => setState(() => _query = value),
              onClear: _clearSearch,
            ),
          ),
          if (!_searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 9),
              child: Text(
                '${ht.pageCount(widget.book.pageCount)} · '
                '${ht.sectionCount(widget.book.sectionCount)}',
                key: const Key('handbook-overview'),
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Divider(height: 1, color: AppColors.outline),
          Expanded(child: _searching ? _searchResults() : _treeList()),
        ],
      ),
    );
  }

  Widget _searchResults() {
    final hits = widget.store.search(
      _query,
      handbookSlug: widget.book.slug,
      limit: 80,
    );
    if (hits.isEmpty) {
      return SingleChildScrollView(
        child: HandbookEmptyState(
          icon: Icons.search_off_rounded,
          title: ht.tocEmpty,
          titleKey: const Key('handbook-search-empty'),
          hint: ht.tocEmptyHint,
          actionLabel: ht.searchClear,
          onAction: _clearSearch,
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      itemCount: hits.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(6, 2, 6, 8),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  ht.searchResults,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${hits.length}',
                  key: const Key('handbook-search-count'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          );
        }
        final hit = hits[index - 1];
        return _HitTile(
          hit: hit,
          selected: hit.page.id == _selectedPageId,
          onTap: () => _selectPage(hit.page),
        );
      },
    );
  }

  Widget _treeList() {
    final rows = <_TreeRow>[];
    for (final section in _sections) {
      rows.add(_TreeRow.section(section));
      if (!_expandedSections.contains(section.id)) continue;
      for (final page in section.pages) {
        rows.add(_TreeRow.page(page));
      }
    }
    if (rows.isEmpty) {
      return Center(
        child: HandbookEmptyState(
          icon: Icons.menu_book_outlined,
          title: ht.tocEmpty,
          hint: ht.tocEmptyHint,
        ),
      );
    }
    return ListView.builder(
      key: const Key('handbook-tree-list'),
      padding: const EdgeInsets.fromLTRB(0, 6, 0, 14),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        return switch (row.kind) {
          _TreeRowKind.section => _sectionRow(row.section!),
          _TreeRowKind.page => _pageRow(row.page!),
        };
      },
    );
  }

  Widget _sectionRow(HandbookSection section) {
    final expanded = _expandedSections.contains(section.id);
    final accent = handbookAccent(widget.book.slug);
    return InkWell(
      key: Key('handbook-section-${section.id}'),
      onTap: () {
        setState(() {
          if (expanded) {
            _expandedSections.remove(section.id);
          } else {
            _expandedSections.add(section.id);
          }
        });
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
        child: Row(
          children: [
            Icon(
              expanded
                  ? Icons.expand_more_rounded
                  : Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Icon(
              expanded ? Icons.folder_open_rounded : Icons.folder_outlined,
              size: 15,
              color: accent.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                section.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${section.pages.length}',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageRow(HandbookPageSummary page) {
    final selected = page.id == _selectedPageId;
    final accent = handbookAccent(page.handbookSlug);
    return Material(
      color: selected ? accent.withValues(alpha: 0.12) : Colors.transparent,
      child: InkWell(
        key: Key('handbook-page-${page.slug}'),
        onTap: () => _selectPage(page),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 7, 10, 7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  selected ? Icons.article_rounded : Icons.article_outlined,
                  size: 14,
                  color: selected ? accent : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  page.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? accent : AppColors.textPrimary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HitTile extends StatelessWidget {
  const _HitTile({
    required this.hit,
    required this.selected,
    required this.onTap,
  });

  final HandbookSearchHit hit;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final page = hit.page;
    final accent = handbookAccent(page.handbookSlug);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.12)
              : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.45)
                : AppColors.outline,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            key: Key('handbook-hit-${page.slug}'),
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      HandbookLanguageIcon(
                        slug: page.handbookSlug,
                        size: 13,
                        color: accent,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          page.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${page.handbookName} · ${page.sectionTitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accent,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (hit.snippet.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      hit.snippet,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
