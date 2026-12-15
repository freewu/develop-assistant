import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_i18n.dart';
import '../../../models/handbook_models.dart';
import '../../../services/handbook_store.dart';
import '../../../state/app_appearance.dart';
import '../../../state/settings_controller.dart';
import '../../../theme/app_theme.dart';
import '../../widgets/tool_scaffold.dart';
import 'handbook_style.dart';

/// 一篇手册文章：按内容块渲染标题 / 段落 / 代码 / 提示 / 列表 / 表格，
/// 底部带同手册的上一篇 / 下一篇导航。
class HandbookArticlePage extends StatelessWidget {
  const HandbookArticlePage({super.key, required this.pageId});

  final int pageId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: currentSettings ?? appAppearanceRevision,
      builder: (context, _) => _HandbookArticleBody(pageId: pageId),
    );
  }
}

class _HandbookArticleBody extends StatefulWidget {
  const _HandbookArticleBody({required this.pageId});

  final int pageId;

  @override
  State<_HandbookArticleBody> createState() => _HandbookArticleBodyState();
}

class _HandbookArticleBodyState extends State<_HandbookArticleBody>
    with AppAppearanceAware {
  late Future<HandbookStore> _store = HandbookStore.instance();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HandbookStore>(
      future: _store,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ToolScaffold(
            title: ht.title,
            child: HandbookEmptyState(
              icon: Icons.error_outline_rounded,
              title: ht.loadFailed,
              hint: '',
              actionLabel: ht.retry,
              onAction: () => setState(() => _store = HandbookStore.instance()),
            ),
          );
        }
        final store = snapshot.data;
        if (store == null) {
          return ToolScaffold(
            title: ht.title,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          );
        }
        final detail = store.pageById(widget.pageId);
        if (detail == null) {
          return ToolScaffold(
            title: ht.title,
            child: HandbookEmptyState(
              icon: Icons.error_outline_rounded,
              title: ht.loadFailed,
              hint: '',
            ),
          );
        }
        return _article(store, detail);
      },
    );
  }

  Widget _article(HandbookStore store, HandbookPageDetail detail) {
    final summary = detail.summary;
    final neighbors = store.neighbors(summary.id);
    final accent = handbookAccent(summary.handbookSlug);
    final blocks = detail.blocks;
    return ToolScaffold(
      title: summary.title,
      subtitle: '${summary.handbookName} · ${summary.sectionTitle}',
      maxWidth: 860,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (detail.description.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [accent.withValues(alpha: 0.12), AppColors.surface],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withValues(alpha: 0.26)),
              ),
              child: Text(
                detail.description,
                key: const Key('handbook-article-description'),
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          for (var i = 0; i < blocks.length; i++)
            _BlockView(block: blocks[i], index: i),
          if (blocks.isEmpty)
            HandbookEmptyState(
              icon: Icons.article_outlined,
              title: summary.title,
              hint: ht.tocEmptyHint,
            ),
          const SizedBox(height: 20),
          _neighbors(neighbors.previous, neighbors.next),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _neighbors(HandbookPageSummary? previous, HandbookPageSummary? next) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _NeighborButton(
            key: const Key('handbook-prev'),
            label: ht.previous,
            page: previous,
            alignEnd: false,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _NeighborButton(
            key: const Key('handbook-next'),
            label: ht.next,
            page: next,
            alignEnd: true,
          ),
        ),
      ],
    );
  }
}

class _NeighborButton extends StatelessWidget {
  const _NeighborButton({
    super.key,
    required this.label,
    required this.page,
    required this.alignEnd,
  });

  final String label;
  final HandbookPageSummary? page;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final target = page;
    if (target == null) return const SizedBox.shrink();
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
          onTap: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => HandbookArticlePage(pageId: target.id),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: alignEnd
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: alignEnd
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  children: [
                    if (!alignEnd)
                      Icon(
                        Icons.arrow_back_rounded,
                        size: 13,
                        color: AppColors.textSecondary,
                      ),
                    if (!alignEnd) const SizedBox(width: 4),
                    Text(
                      label,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                    if (alignEnd) const SizedBox(width: 4),
                    if (alignEnd)
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: AppColors.textSecondary,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  target.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: alignEnd ? TextAlign.end : TextAlign.start,
                  style: const TextStyle(
                    fontSize: 12.5,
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

class _BlockView extends StatelessWidget {
  const _BlockView({required this.block, required this.index});

  final HandbookBlock block;
  final int index;

  @override
  Widget build(BuildContext context) {
    switch (block.type) {
      case 'heading':
        return _heading();
      case 'code':
        return _code(context);
      case 'note':
        return _note();
      case 'list':
        return _list();
      case 'table':
        return _table();
      default:
        return _paragraph();
    }
  }

  Widget _heading() {
    final level = block.level;
    final fontSize = switch (level) {
      <= 2 => 16.0,
      3 => 14.5,
      _ => 13.5,
    };
    return Padding(
      padding: EdgeInsets.only(top: index == 0 ? 4 : 16, bottom: 8),
      child: Text(
        block.text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          height: 1.35,
        ),
      ),
    );
  }

  Widget _paragraph() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        block.text,
        style: const TextStyle(fontSize: 13, height: 1.65),
      ),
    );
  }

  Widget _code(BuildContext context) {
    final lang = block.lang.isEmpty ? 'code' : block.lang;
    final accent = switch (lang) {
      'java' => AppColors.orange,
      'php' => AppColors.violet,
      'python' => AppColors.secondary,
      _ => AppColors.primary,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.1),
                border: Border(bottom: BorderSide(color: AppColors.outline)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      lang,
                      style: TextStyle(
                        color: accent,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (block.title.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        block.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ] else
                    const Spacer(),
                  IconButton(
                    key: Key('handbook-code-copy-$index'),
                    tooltip: ht.copy,
                    visualDensity: VisualDensity.compact,
                    iconSize: 16,
                    icon: Icon(
                      Icons.copy_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => _copyCode(context),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
              child: SelectableText(
                block.text,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.55,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyCode(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: block.text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(ht.copied),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Widget _note() {
    final (color, icon) = switch (block.kind) {
      'warning' => (AppColors.warning, Icons.warning_amber_rounded),
      'tip' => (AppColors.primary, Icons.lightbulb_outline_rounded),
      _ => (AppColors.secondary, Icons.info_outline_rounded),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              block.text,
              style: const TextStyle(fontSize: 12.5, height: 1.55),
            ),
          ),
        ],
      ),
    );
  }

  Widget _list() {
    if (block.items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in block.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6, right: 8),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(fontSize: 12.5, height: 1.55),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _table() {
    if (block.rows.isEmpty) return const SizedBox.shrink();
    final rows = block.rows;
    final columnCount = rows.fold<int>(
      0,
      (max, row) => row.length > max ? row.length : max,
    );
    if (columnCount == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Table(
          border: TableBorder(
            horizontalInside: BorderSide(color: AppColors.outline),
            verticalInside: BorderSide(
              color: AppColors.outline.withValues(alpha: 0.6),
            ),
          ),
          defaultVerticalAlignment: TableCellVerticalAlignment.top,
          children: [
            for (var r = 0; r < rows.length; r++)
              TableRow(
                decoration: BoxDecoration(
                  color: block.header && r == 0
                      ? AppColors.surfaceHigh
                      : AppColors.surface,
                ),
                children: [
                  for (var c = 0; c < columnCount; c++)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 7,
                      ),
                      child: Text(
                        c < rows[r].length ? rows[r][c] : '',
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.45,
                          fontWeight: block.header && r == 0
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
