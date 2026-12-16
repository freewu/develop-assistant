import 'package:flutter/material.dart';

import '../../l10n/app_i18n.dart';
import '../../models/handbook_models.dart';
import '../../services/handbook_store.dart';
import '../../state/app_appearance.dart';
import '../../state/settings_controller.dart';
import '../../theme/app_theme.dart';
import 'handbook_book_page.dart';
import 'handbook_language_icon.dart';
import 'handbook_style.dart';

/// 加载完成后的手册列表数据：全部手册 + 数据源。
class _HandbookListData {
  const _HandbookListData({required this.store, required this.books});

  final HandbookStore store;
  final List<Handbook> books;
}

/// 「手册」一级页面：用与「命令」页一致的卡片网格展示各语言手册；
/// 点击卡片进入该手册的左右双栏阅读页（目录树 + 正文）。
class HandbookPage extends StatelessWidget {
  const HandbookPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: currentSettings ?? appAppearanceRevision,
      builder: (context, _) => const _HandbookListBody(),
    );
  }
}

class _HandbookListBody extends StatefulWidget {
  const _HandbookListBody();

  @override
  State<_HandbookListBody> createState() => _HandbookListBodyState();
}

class _HandbookListBodyState extends State<_HandbookListBody>
    with AppAppearanceAware {
  late Future<_HandbookListData> _data = _loadData();

  Future<_HandbookListData> _loadData() async {
    final store = await HandbookStore.instance();
    return _HandbookListData(store: store, books: store.handbooks());
  }

  void _retry() => setState(() => _data = _loadData());

  void _open(HandbookStore store, Handbook book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HandbookBookPage(store: store, book: book),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HandbookListData>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: HandbookEmptyState(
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
          return const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        return Column(
          children: [
            _header(data),
            Expanded(child: _grid(data)),
          ],
        );
      },
    );
  }

  Widget _header(_HandbookListData data) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          return Row(
            children: [
              Icon(Icons.menu_book_rounded, size: 19, color: AppColors.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  ht.title,
                  key: const Key('handbook-title'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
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
                    ht.overview(data.books.length, data.store.totalPages),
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
                const Spacer(),
                Flexible(
                  child: Text(
                    ht.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

  Widget _grid(_HandbookListData data) {
    if (data.books.isEmpty) {
      return Center(
        child: HandbookEmptyState(
          icon: Icons.menu_book_outlined,
          title: ht.searchEmpty,
          hint: ht.searchEmptyHint,
        ),
      );
    }
    return SingleChildScrollView(
      key: const Key('handbook-grid'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final book in data.books)
            _HandbookCard(book: book, onTap: () => _open(data.store, book)),
        ],
      ),
    );
  }
}

/// 手册卡片：尺寸与「工具」页的小卡片一致（168 × 118），
/// 沿用渐变风格，保留品牌图标、名称、简介与统计。
class _HandbookCard extends StatelessWidget {
  const _HandbookCard({required this.book, required this.onTap});

  final Handbook book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = handbookAccent(book.slug);
    return SizedBox(
      width: 168,
      height: 118,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.16),
              AppColors.surface,
              AppColors.surface,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            key: Key('handbook-card-${book.slug}'),
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                        child: HandbookLanguageIcon(
                          slug: book.slug,
                          size: 18,
                          color: AppColors.onPrimary,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: color.withValues(alpha: 0.85),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      ht.tagline(book.slug),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.article_outlined,
                        size: 12,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${ht.pageCount(book.pageCount)} · '
                          '${ht.sectionCount(book.sectionCount)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ],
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
