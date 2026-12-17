import 'package:flutter/material.dart';

import '../../l10n/app_i18n.dart';
import '../../models/command_models.dart';
import '../../services/command_store.dart';
import '../../state/app_appearance.dart';
import '../../theme/app_theme.dart';
import 'command_actions.dart';
import 'command_icon.dart';

/// 一部速查手册的详情页：分组命令 + 常用组合 + 常见问题 + 关于。
///
/// 页内搜索只过滤命令与说明，命中的分组保留、未命中的分组隐藏；
/// 搜索时所有分组自动展开，方便一口气看完整结果。
class CheatSheetPage extends StatefulWidget {
  const CheatSheetPage({super.key, required this.sheet, this.initialQuery});

  /// 列表页已经拿到的元数据，用来在数据加载前就能渲染标题。
  final CheatSheet sheet;

  /// 进入页面时的搜索词（从全局搜索结果跳进来时预填）。
  final String? initialQuery;

  @override
  State<CheatSheetPage> createState() => _CheatSheetPageState();
}

class _CheatSheetPageState extends State<CheatSheetPage>
    with AppAppearanceAware {
  late final TextEditingController _search = TextEditingController(
    text: widget.initialQuery ?? '',
  );

  late String _query = widget.initialQuery?.trim() ?? '';

  late final Future<CommandStore> _store = CommandStore.instance();

  bool get _searching => _query.isNotEmpty;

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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Icon(
              commandIcon(widget.sheet.icon),
              size: 18,
              color: commandCategoryColor(widget.sheet.categoryKey),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.sheet.name,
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
      body: FutureBuilder<CommandStore>(
        future: _store,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                ct.loadFailed,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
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
          return _buildBody(store);
        },
      ),
    );
  }

  Widget _buildBody(CommandStore store) {
    final detail = store.detail(widget.sheet.id, query: _query);
    if (detail == null) {
      return Center(
        child: Text(
          ct.loadFailed,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      );
    }

    final children = <Widget>[
      _headerCard(detail),
      const SizedBox(height: 12),
      _searchBar(),
      const SizedBox(height: 12),
      if (detail.groups.isEmpty)
        _emptyState()
      else
        for (var i = 0; i < detail.groups.length; i++) ...[
          _GroupCard(
            key: ValueKey('group-${detail.groups[i].id}-$_query'),
            group: detail.groups[i],
            initiallyExpanded: _searching || i == 0,
          ),
          const SizedBox(height: 10),
        ],
      if (!_searching) ...[
        if (detail.recipes.isNotEmpty) ...[
          _RecipesCard(recipes: detail.recipes),
          const SizedBox(height: 10),
        ],
        if (detail.faqs.isNotEmpty) ...[
          _FaqCard(faqs: detail.faqs),
          const SizedBox(height: 10),
        ],
      ],
      _AboutCard(detail: detail),
      const SizedBox(height: 24),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      children: children,
    );
  }

  /// 顶部简介：一句话说明 + 统计胶囊。
  Widget _headerCard(CheatSheetDetail detail) {
    final sheet = detail.sheet;
    final color = commandCategoryColor(sheet.categoryKey);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.13), AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sheet.tagline.isEmpty ? sheet.summary : sheet.tagline,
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
              _chip(sheet.categoryName, color),
              _chip(ct.sheetCommands(detail.commandCount), AppColors.secondary),
              _chip(ct.categoryCount(sheet.groupCount), AppColors.violet),
              if (detail.updated.isNotEmpty)
                _chip(
                  '${ct.updated} ${detail.updated}',
                  AppColors.textSecondary,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _searchBar() {
    return TextField(
      key: const Key('cheatsheet-search'),
      controller: _search,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 13),
      onChanged: (value) => setState(() => _query = value.trim()),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.surface,
        hintText: ct.detailSearchHint,
        hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 17,
          color: AppColors.textSecondary,
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 38),
        suffixIcon: _searching
            ? IconButton(
                key: const Key('cheatsheet-search-clear'),
                tooltip: ct.searchClear,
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
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 32,
            color: AppColors.textSecondary.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 10),
          Text(
            ct.detailEmpty,
            key: const Key('cheatsheet-search-empty'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            ct.detailEmptyHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// 一个分组：标题行可折叠，展开后列出命令。
class _GroupCard extends StatefulWidget {
  const _GroupCard({
    super.key,
    required this.group,
    required this.initiallyExpanded,
  });

  final CommandGroup group;
  final bool initiallyExpanded;

  @override
  State<_GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<_GroupCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final commands = widget.group.commands;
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
                  if (widget.group.emoji.isNotEmpty) ...[
                    Text(
                      widget.group.emoji,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      widget.group.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${commands.length}',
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
            for (var i = 0; i < commands.length; i++)
              _CommandRow(entry: commands[i], showDivider: i > 0),
        ],
      ),
    );
  }
}

/// 一条命令：整行可点（复制），右侧也有复制按钮。
class _CommandRow extends StatelessWidget {
  const _CommandRow({required this.entry, required this.showDivider});

  final CommandEntry entry;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (showDivider) Divider(height: 1, color: AppColors.outline),
        InkWell(
          onTap: () => copyCommand(context, entry.command),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 9, 4, 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(
                        entry.command,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12.5,
                          height: 1.4,
                          color: AppColors.primary,
                        ),
                      ),
                      if (entry.description.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          entry.description,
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
                const SizedBox(width: 4),
                IconButton(
                  tooltip: ct.copy,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => copyCommand(context, entry.command),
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
      ],
    );
  }
}

/// 「常用组合」卡片：场景名 + 一条组合命令。
class _RecipesCard extends StatelessWidget {
  const _RecipesCard({required this.recipes});

  final List<CommandRecipe> recipes;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.bolt_rounded,
      title: ct.recipes,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < recipes.length; i++) ...[
            if (i > 0) Divider(height: 12, color: AppColors.outline),
            InkWell(
              onTap: () => copyCommand(context, recipes[i].command),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipes[i].name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      recipes[i].command,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        height: 1.45,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 「常见问题 / 实战要点」卡片：问答成对展示。
class _FaqCard extends StatelessWidget {
  const _FaqCard({required this.faqs});

  final List<CommandFaq> faqs;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.help_outline_rounded,
      title: ct.faqs,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < faqs.length; i++) ...[
            if (i > 0) Divider(height: 12, color: AppColors.outline),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    faqs[i].question,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    faqs[i].answer,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 「关于」卡片：正文 + 核心能力 + 数据来源。
class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.detail});

  final CheatSheetDetail detail;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.info_outline_rounded,
      title: ct.about,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (detail.about.isNotEmpty)
            Text(
              detail.about,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                height: 1.6,
              ),
            ),
          if (detail.highlights.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              ct.highlights,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            for (final item in detail.highlights)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5, right: 6),
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// 详情页里统一样式的小卡片。
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
