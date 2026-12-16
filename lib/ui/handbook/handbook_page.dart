import 'package:flutter/material.dart';

import '../../l10n/app_i18n.dart';
import '../../models/handbook_models.dart';
import '../../services/handbook_store.dart';
import '../../state/app_appearance.dart';
import '../../state/settings_controller.dart';
import '../../theme/app_theme.dart';
import 'handbook_content.dart';
import 'handbook_style.dart';

/// 加载完成后的手册树数据：三部手册 + 各自的分区与页面 + 默认首篇。
class _HandbookData {
  const _HandbookData({
    required this.store,
    required this.books,
    required this.sectionsByBook,
    required this.firstPage,
  });

  final HandbookStore store;
  final List<Handbook> books;
  final Map<int, List<HandbookSection>> sectionsByBook;
  final HandbookPageSummary? firstPage;
}

enum _TreeRowKind { book, section, page }

class _TreeRow {
  const _TreeRow.book(this.book)
    : kind = _TreeRowKind.book,
      section = null,
      page = null;

  const _TreeRow.section(this.book, this.section)
    : kind = _TreeRowKind.section,
      page = null;

  const _TreeRow.page(this.page)
    : kind = _TreeRowKind.page,
      book = null,
      section = null;

  final _TreeRowKind kind;
  final Handbook? book;
  final HandbookSection? section;
  final HandbookPageSummary? page;
}

/// 「手册」一级页面：左侧树形目录（手册 → 章节 → 页面 + 全局搜索），
/// 右侧展示选中的文章内容。
class HandbookPage extends StatelessWidget {
  const HandbookPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: currentSettings ?? appAppearanceRevision,
      builder: (context, _) => const _HandbookBody(),
    );
  }
}

class _HandbookBody extends StatefulWidget {
  const _HandbookBody();

  @override
  State<_HandbookBody> createState() => _HandbookBodyState();
}

class _HandbookBodyState extends State<_HandbookBody> with AppAppearanceAware {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _search = TextEditingController();
  final ScrollController _contentScroll = ScrollController();
  final Set<int> _expandedBooks = <int>{};
  final Set<int> _expandedSections = <int>{};

  late Future<_HandbookData> _data = _loadData();
  String _query = '';
  int? _selectedPageId;
  bool _seeded = false;

  bool get _searching => _query.trim().isNotEmpty;

  @override
  void dispose() {
    _search.dispose();
    _contentScroll.dispose();
    super.dispose();
  }

  Future<_HandbookData> _loadData() async {
    final store = await HandbookStore.instance();
    final books = store.handbooks();
    final sectionsByBook = <int, List<HandbookSection>>{};
    HandbookPageSummary? firstPage;
    for (final book in books) {
      final sections = store.sections(book.id);
      sectionsByBook[book.id] = sections;
      for (final section in sections) {
        if (section.pages.isNotEmpty) {
          firstPage ??= section.pages.first;
          break;
        }
      }
    }
    return _HandbookData(
      store: store,
      books: books,
      sectionsByBook: sectionsByBook,
      firstPage: firstPage,
    );
  }

  void _retry() {
    setState(() {
      _data = _loadData();
      _seeded = false;
      _selectedPageId = null;
      _expandedBooks.clear();
      _expandedSections.clear();
    });
  }

  void _ensureSeeded(_HandbookData data) {
    if (_seeded) return;
    _seeded = true;
    final first = data.firstPage;
    if (first == null) return;
    _selectedPageId = first.id;
    _expandedBooks.add(first.handbookId);
    _expandedSections.add(first.sectionId);
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  void _selectPage(HandbookPageSummary page) {
    setState(() {
      _selectedPageId = page.id;
      _expandedBooks.add(page.handbookId);
      _expandedSections.add(page.sectionId);
    });
    _scaffoldKey.currentState?.closeDrawer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _contentScroll.hasClients) _contentScroll.jumpTo(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HandbookData>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _messageScaffold(
            HandbookEmptyState(
              icon: Icons.error_outline_rounded,
              title: ht.loadFailed,
              hint: '',
              actionLabel: ht.retry,
              onAction: _retry,
            ),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return _messageScaffold(
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        _ensureSeeded(data);
        return LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 760;
            final treeWidth = (constraints.maxWidth * 0.28)
                .clamp(248.0, 324.0)
                .toDouble();
            final tree = _treePanel(data);
            return Scaffold(
              key: _scaffoldKey,
              backgroundColor: AppColors.background,
              appBar: _appBar(),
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
                  ? _content(data)
                  : Row(
                      children: [
                        SizedBox(width: treeWidth, child: tree),
                        Container(width: 1, color: AppColors.outline),
                        Expanded(child: _content(data)),
                      ],
                    ),
            );
          },
        );
      },
    );
  }

  PreferredSizeWidget _appBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            ht.title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          Text(
            ht.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _messageScaffold(Widget child) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _appBar(),
      body: Center(child: child),
    );
  }

  Widget _content(_HandbookData data) {
    final pageId = _selectedPageId;
    final detail = pageId == null ? null : data.store.pageById(pageId);
    if (detail == null) {
      return ColoredBox(
        color: AppColors.background,
        child: Center(
          child: HandbookEmptyState(
            icon: Icons.menu_book_outlined,
            title: ht.title,
            hint: ht.subtitle,
          ),
        ),
      );
    }
    return HandbookContent(
      store: data.store,
      detail: detail,
      scrollController: _contentScroll,
      onSelectPage: _selectPage,
    );
  }

  Widget _treePanel(_HandbookData data) {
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
              hintText: ht.searchHint,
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
                ht.overview(
                  data.store.meta.totalHandbooks,
                  data.store.meta.totalPages,
                ),
                key: const Key('handbook-overview'),
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Divider(height: 1, color: AppColors.outline),
          Expanded(child: _searching ? _searchResults(data) : _treeList(data)),
        ],
      ),
    );
  }

  Widget _searchResults(_HandbookData data) {
    final hits = data.store.search(_query, limit: 80);
    if (hits.isEmpty) {
      return SingleChildScrollView(
        child: HandbookEmptyState(
          icon: Icons.search_off_rounded,
          title: ht.searchEmpty,
          titleKey: const Key('handbook-search-empty'),
          hint: ht.searchEmptyHint,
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

  Widget _treeList(_HandbookData data) {
    final rows = <_TreeRow>[];
    for (final book in data.books) {
      rows.add(_TreeRow.book(book));
      if (!_expandedBooks.contains(book.id)) continue;
      final sections =
          data.sectionsByBook[book.id] ?? const <HandbookSection>[];
      for (final section in sections) {
        rows.add(_TreeRow.section(book, section));
        if (!_expandedSections.contains(section.id)) continue;
        for (final page in section.pages) {
          rows.add(_TreeRow.page(page));
        }
      }
    }
    if (rows.isEmpty) {
      return Center(
        child: HandbookEmptyState(
          icon: Icons.menu_book_outlined,
          title: ht.searchEmpty,
          hint: ht.searchEmptyHint,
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
          _TreeRowKind.book => _bookRow(row.book!),
          _TreeRowKind.section => _sectionRow(row.book!, row.section!),
          _TreeRowKind.page => _pageRow(row.page!),
        };
      },
    );
  }

  Widget _bookRow(Handbook book) {
    final expanded = _expandedBooks.contains(book.id);
    final accent = handbookAccent(book.slug);
    return InkWell(
      key: Key('handbook-book-${book.slug}'),
      onTap: () {
        setState(() {
          if (expanded) {
            _expandedBooks.remove(book.id);
          } else {
            _expandedBooks.add(book.id);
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
            Icon(handbookIcon(book.slug), size: 16, color: accent),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                book.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${book.pageCount}',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionRow(Handbook book, HandbookSection section) {
    final expanded = _expandedSections.contains(section.id);
    final accent = handbookAccent(book.slug);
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
        padding: const EdgeInsets.fromLTRB(22, 7, 10, 7),
        child: Row(
          children: [
            Icon(
              expanded
                  ? Icons.expand_more_rounded
                  : Icons.chevron_right_rounded,
              size: 17,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 3),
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
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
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
          padding: const EdgeInsets.fromLTRB(42, 7, 10, 7),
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
                      Icon(
                        handbookIcon(page.handbookSlug),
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
