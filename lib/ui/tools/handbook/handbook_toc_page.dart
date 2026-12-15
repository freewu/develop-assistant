import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../models/handbook_models.dart';
import '../../../services/handbook_store.dart';
import '../../../state/app_appearance.dart';
import '../../../state/settings_controller.dart';
import '../../../theme/app_theme.dart';
import 'handbook_article_page.dart';
import 'handbook_style.dart';

/// 一部手册的目录页：分区折叠列表 + 页内标题搜索。
class HandbookTocPage extends StatelessWidget {
  const HandbookTocPage({
    super.key,
    required this.handbook,
    required this.store,
  });

  final Handbook handbook;
  final HandbookStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: currentSettings ?? appAppearanceRevision,
      builder: (context, _) =>
          _HandbookTocBody(handbook: handbook, store: store),
    );
  }
}

class _HandbookTocBody extends StatefulWidget {
  const _HandbookTocBody({required this.handbook, required this.store});

  final Handbook handbook;
  final HandbookStore store;

  @override
  State<_HandbookTocBody> createState() => _HandbookTocBodyState();
}

class _HandbookTocBodyState extends State<_HandbookTocBody>
    with AppAppearanceAware {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  late final List<HandbookSection> _sections = widget.store.sections(
    widget.handbook.id,
  );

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

  void _openPage(HandbookPageSummary page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HandbookArticlePage(pageId: page.id),
      ),
    );
  }

  /// 搜索时过滤页面；分区标题命中则保留该分区全部页面。
  List<HandbookSection> get _filteredSections {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _sections;
    final result = <HandbookSection>[];
    for (final section in _sections) {
      if (section.title.toLowerCase().contains(query)) {
        result.add(section);
        continue;
      }
      final pages = [
        for (final page in section.pages)
          if (page.title.toLowerCase().contains(query)) page,
      ];
      if (pages.isNotEmpty) {
        result.add(
          HandbookSection(id: section.id, title: section.title, pages: pages),
        );
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final accent = handbookAccent(widget.handbook.slug);
    final sections = _filteredSections;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Row(
          children: [
            Icon(handbookIcon(widget.handbook.slug), size: 18, color: accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.handbook.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            children: [
              _headerCard(accent),
              const SizedBox(height: 12),
              HandbookSearchField(
                fieldKey: const Key('handbook-toc-search'),
                controller: _search,
                hintText: ht.tocSearchHint,
                clearTooltip: ht.searchClear,
                clearKey: const Key('handbook-toc-search-clear'),
                searching: _searching,
                onChanged: (value) => setState(() => _query = value),
                onClear: _clearSearch,
              ),
              const SizedBox(height: 12),
              if (sections.isEmpty)
                HandbookEmptyState(
                  icon: Icons.search_off_rounded,
                  title: ht.tocEmpty,
                  titleKey: const Key('handbook-toc-empty'),
                  hint: ht.tocEmptyHint,
                  actionLabel: ht.searchClear,
                  onAction: _clearSearch,
                )
              else
                for (var i = 0; i < sections.length; i++) ...[
                  _TocSectionCard(
                    key: ValueKey('handbook-section-${sections[i].id}-$_query'),
                    section: sections[i],
                    initiallyExpanded: _searching || i == 0,
                    onOpenPage: _openPage,
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerCard(Color accent) {
    final book = widget.handbook;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent.withValues(alpha: 0.13), AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ht.tagline(book.slug),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _chip(Icons.menu_book_rounded, ht.pageCount(book.pageCount)),
              _chip(Icons.folder_outlined, ht.sectionCount(book.sectionCount)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TocSectionCard extends StatefulWidget {
  const _TocSectionCard({
    super.key,
    required this.section,
    required this.initiallyExpanded,
    required this.onOpenPage,
  });

  final HandbookSection section;
  final bool initiallyExpanded;
  final ValueChanged<HandbookPageSummary> onOpenPage;

  @override
  State<_TocSectionCard> createState() => _TocSectionCardState();
}

class _TocSectionCardState extends State<_TocSectionCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final pages = widget.section.pages;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.section.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${pages.length}',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            for (var i = 0; i < pages.length; i++)
              _TocPageRow(
                page: pages[i],
                showDivider: i > 0,
                onTap: () => widget.onOpenPage(pages[i]),
              ),
        ],
      ),
    );
  }
}

class _TocPageRow extends StatelessWidget {
  const _TocPageRow({
    required this.page,
    required this.showDivider,
    required this.onTap,
  });

  final HandbookPageSummary page;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (showDivider) Divider(height: 1, color: AppColors.outline),
        InkWell(
          key: Key('handbook-page-${page.slug}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    page.title,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 17,
                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
