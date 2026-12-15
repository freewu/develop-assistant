import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../models/handbook_models.dart';
import '../../../services/handbook_store.dart';
import '../../../state/app_appearance.dart';
import '../../../state/settings_controller.dart';
import '../../../theme/app_theme.dart';
import '../../widgets/tool_scaffold.dart';
import 'handbook_article_page.dart';
import 'handbook_style.dart';
import 'handbook_toc_page.dart';

/// 「手册」入口页：Java / PHP / Python 三部离线手册 + 全库搜索。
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
  final TextEditingController _search = TextEditingController();
  String _query = '';
  late Future<HandbookStore> _store = HandbookStore.instance();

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

  void _openBook(HandbookStore store, Handbook book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HandbookTocPage(handbook: book, store: store),
      ),
    );
  }

  void _openHit(int pageId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HandbookArticlePage(pageId: pageId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: ht.title,
      subtitle: ht.subtitle,
      maxWidth: 1080,
      child: FutureBuilder<HandbookStore>(
        future: _store,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return HandbookEmptyState(
              icon: Icons.error_outline_rounded,
              title: ht.loadFailed,
              hint: '',
              actionLabel: ht.retry,
              onAction: () => setState(() => _store = HandbookStore.instance()),
            );
          }
          final store = snapshot.data;
          if (store == null) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          return _loaded(store);
        },
      ),
    );
  }

  Widget _loaded(HandbookStore store) {
    final books = store.handbooks();
    final hits = _searching
        ? store.search(_query, limit: 80)
        : const <HandbookSearchHit>[];
    final meta = store.meta;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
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
            if (!_searching) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  ht.overview(meta.totalHandbooks, meta.totalPages),
                  key: const Key('handbook-overview'),
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        if (_searching) _results(store, hits) else _bookGrid(store, books),
      ],
    );
  }

  Widget _bookGrid(HandbookStore store, List<Handbook> books) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 360,
        mainAxisExtent: 142,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return _HandbookCard(book: book, onTap: () => _openBook(store, book));
      },
    );
  }

  Widget _results(HandbookStore store, List<HandbookSearchHit> hits) {
    if (hits.isEmpty) {
      return HandbookEmptyState(
        icon: Icons.search_off_rounded,
        title: ht.searchEmpty,
        titleKey: const Key('handbook-search-empty'),
        hint: ht.searchEmptyHint,
        actionLabel: ht.searchClear,
        onAction: _clearSearch,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                size: 15,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                ht.searchResults,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${hits.length}',
                key: const Key('handbook-search-count'),
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ),
        for (final hit in hits) ...[
          _HitCard(hit: hit, onTap: () => _openHit(hit.page.id)),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _HandbookCard extends StatefulWidget {
  const _HandbookCard({required this.book, required this.onTap});

  final Handbook book;
  final VoidCallback onTap;

  @override
  State<_HandbookCard> createState() => _HandbookCardState();
}

class _HandbookCardState extends State<_HandbookCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final accent = handbookAccent(book.slug);
    return MouseRegion(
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
            key: Key('handbook-${book.slug}'),
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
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
                          handbookIcon(book.slug),
                          size: 19,
                          color: AppColors.onPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              book.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${ht.pageCount(book.pageCount)} · '
                              '${ht.sectionCount(book.sectionCount)}',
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
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 13,
                        color: _hovered
                            ? accent
                            : AppColors.textSecondary.withValues(alpha: 0.6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Text(
                      ht.tagline(book.slug),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HitCard extends StatelessWidget {
  const _HitCard({required this.hit, required this.onTap});

  final HandbookSearchHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final page = hit.page;
    final accent = handbookAccent(page.handbookSlug);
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
          key: Key('handbook-hit-${page.slug}'),
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      handbookIcon(page.handbookSlug),
                      size: 14,
                      color: accent,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        page.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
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
                  const SizedBox(height: 5),
                  Text(
                    hit.snippet,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
