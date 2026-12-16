/// .gitignore 生成核心逻辑（纯函数，不依赖 Flutter）。
library;

import 'gitignore_data.dart';

export 'gitignore_data.dart';

/// 生成选项。
class GitignoreOptions {
  const GitignoreOptions({
    this.header = true,
    this.groupComments = true,
    this.sortLibraryOrder = true,
    this.dedupe = true,
  });

  /// 顶部说明注释。
  final bool header;

  /// 每个模板前的分组注释。
  final bool groupComments;

  /// 按模板库顺序输出（否则按勾选顺序）。
  final bool sortLibraryOrder;

  /// 跨模板去重。
  final bool dedupe;
}

const GitignoreOptions kDefaultGitignoreOptions = GitignoreOptions();

/// 选项默认值。
GitignoreOptions emptyGitignoreOptions() => const GitignoreOptions();

/// 输出分组。
class GitignoreSection {
  const GitignoreSection({
    required this.id,
    required this.label,
    required this.category,
    required this.lines,
  });

  final String id;
  final String label;
  final String category;
  final List<String> lines;
}

/// 生成计划 / 结果。
class GitignorePlan {
  const GitignorePlan({
    required this.errors,
    required this.warnings,
    required this.sections,
    required this.content,
    required this.templateCount,
    required this.ruleCount,
    required this.commentCount,
    required this.duplicateCount,
    required this.fileName,
  });

  /// 错误码（`gi-*`）。
  final List<String> errors;

  /// 警告码（`gi-*`）。
  final List<String> warnings;
  final List<GitignoreSection> sections;

  /// 最终 .gitignore 文本。
  final String content;
  final int templateCount;
  final int ruleCount;
  final int commentCount;
  final int duplicateCount;
  final String fileName;
}

/// 全部模板 id（按模板库顺序）。
List<String> allTemplateIds() =>
    kGitignoreTemplates.map((t) => t.id).toList(growable: false);

final Map<String, GitignoreTemplate> _templateMap = <String, GitignoreTemplate>{
  for (final t in kGitignoreTemplates) t.id: t,
};

/// 规范化行：去 `\r` / 首尾空白 / 空行（注释行保留）。
List<String> normalizeLines(String text) => text
    .split('\n')
    .map((l) => l.replaceAll('\r', '').trim())
    .where((l) => l.isNotEmpty)
    .toList(growable: false);

/// 解析自定义追加内容（逐行），行内重复只保留第一条。
List<String> parseCustom(String text) {
  final out = <String>[];
  final seen = <String>{};
  for (final line in normalizeLines(text)) {
    if (seen.add(line)) out.add(line);
  }
  return out;
}

/// 勾选 / 取消勾选（返回新数组，保持勾选顺序）。
List<String> toggleTemplate(List<String> selected, String id) =>
    selected.contains(id)
    ? selected.where((v) => v != id).toList(growable: false)
    : <String>[...selected, id];

/// 界面阈值：分类内选项超过此值时改用下拉多选（否则平铺复选框）。
const int kMaxInlineOptions = 5;

/// 分组多选回写：用某个分类的新选择替换该分类原有的勾选，
/// 其它分类保持不变；新选项追加在末尾。
List<String> mergeGroupSelection(
  List<String> selected,
  List<String> groupIds,
  List<String> nextIds,
) {
  final group = groupIds.toSet();
  return <String>[...selected.where((id) => !group.contains(id)), ...nextIds];
}

/// 应用组合预设：返回新的勾选集合（按预设顺序，过滤未知 id）。
List<String> applyPresetSelection(GitignorePreset preset) => preset.ids
    .where((id) => _templateMap.containsKey(id))
    .toList(growable: false);

const String _header1 = '# .gitignore — 由 MagicTools「.gitignore 生成」生成';
const String _header2 = '# 校验某文件为何被忽略: git check-ignore -v <路径>';

/// 构建 .gitignore 输出计划。
GitignorePlan buildGitignore(
  List<String> selected,
  String customText,
  GitignoreOptions options,
) {
  final errors = <String>[];
  final warnings = <String>[];
  final selectedSet = selected.toSet();

  final ids = options.sortLibraryOrder
      ? kGitignoreTemplates
            .where((t) => selectedSet.contains(t.id))
            .map((t) => t.id)
            .toList(growable: false)
      : selected
            .where((id) => _templateMap.containsKey(id))
            .toList(growable: false);

  final customLines = parseCustom(customText);

  if (ids.isEmpty && customLines.isEmpty) {
    errors.add('gi-empty');
  }

  final seen = <String>{};
  var duplicateCount = 0;
  final sections = <GitignoreSection>[];

  for (final id in ids) {
    final t = _templateMap[id]!;
    final lines = <String>[];
    for (final line in normalizeLines(t.lines.join('\n'))) {
      if (line.startsWith('#') || !options.dedupe) {
        lines.add(line);
        continue;
      }
      if (!seen.add(line)) {
        duplicateCount += 1;
        continue;
      }
      lines.add(line);
    }
    if (lines.isNotEmpty) {
      sections.add(
        GitignoreSection(
          id: t.id,
          label: t.label,
          category: t.category,
          lines: lines,
        ),
      );
    }
  }

  // 自定义追加（始终放在最后；同样参与去重）
  if (customLines.isNotEmpty) {
    final lines = <String>[];
    for (final line in customLines) {
      if (line.startsWith('#') || !options.dedupe) {
        lines.add(line);
        continue;
      }
      if (!seen.add(line)) {
        duplicateCount += 1;
        continue;
      }
      lines.add(line);
    }
    if (lines.isNotEmpty) {
      sections.add(
        GitignoreSection(
          id: 'custom',
          label: '自定义追加',
          category: 'misc',
          lines: lines,
        ),
      );
    }
  }

  // 组装文本
  final out = <String>[];
  if (sections.isNotEmpty && options.header) {
    out.add(_header1);
    out.add(_header2);
  }
  for (final s in sections) {
    if (out.isNotEmpty) out.add('');
    if (options.groupComments) out.add('# ---- ${s.label} ----');
    out.addAll(s.lines);
  }
  final content = out.isNotEmpty ? '${out.join('\n')}\n' : '';

  final ruleCount = out.where((l) => l.isNotEmpty && !l.startsWith('#')).length;
  final commentCount = out.where((l) => l.startsWith('#')).length;

  if (duplicateCount > 0) warnings.add('gi-dedupe');
  if (ids.isNotEmpty && !selectedSet.contains('env')) {
    warnings.add('gi-env-tip');
  }

  // 自定义规则顺序：例外 (!) 出现在任何忽略规则之前时不生效
  var firstPlain = -1;
  var firstNegate = -1;
  for (var i = 0; i < customLines.length; i++) {
    final l = customLines[i];
    if (firstPlain == -1 &&
        !l.startsWith('#') &&
        !l.startsWith('!') &&
        !l.startsWith('\\')) {
      firstPlain = i;
    }
    if (firstNegate == -1 && l.startsWith('!')) firstNegate = i;
    if (firstPlain != -1 && firstNegate != -1) break;
  }
  if (firstNegate != -1 && (firstPlain == -1 || firstNegate < firstPlain)) {
    warnings.add('gi-negation-first');
  }
  if (customLines.any((l) => l.startsWith('/') && !l.startsWith('//'))) {
    warnings.add('gi-anchored');
  }

  return GitignorePlan(
    errors: errors,
    warnings: warnings,
    sections: sections,
    content: content,
    templateCount: sections.length,
    ruleCount: ruleCount,
    commentCount: commentCount,
    duplicateCount: duplicateCount,
    fileName: '.gitignore',
  );
}
