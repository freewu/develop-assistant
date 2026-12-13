/// 命令速查的数据模型。
///
/// 数据来自内置的 SQLite 数据库（`assets/db/commands.db`，由
/// `tool/fetch_commands.py` 抓取 https://tool.geek.cab/category/cheatsheet 生成）。
/// 这些类只负责把查询结果装成 Dart 对象，不含任何业务逻辑。
library;

/// 一个领域：系统与 Shell、容器与 Kubernetes……
class CommandCategory {
  const CommandCategory({
    required this.key,
    required this.name,
    required this.description,
    required this.sheetCount,
  });

  /// 领域的稳定标识（`system`、`container`），来自页面的锚点。
  final String key;
  final String name;
  final String description;

  /// 该领域下的速查手册数量。
  final int sheetCount;
}

/// 一部速查手册（对应 tool.geek.cab 的一个工具页）。
class CheatSheet {
  const CheatSheet({
    required this.id,
    required this.slug,
    required this.url,
    required this.name,
    required this.tagline,
    required this.summary,
    required this.icon,
    required this.categoryKey,
    required this.categoryName,
    required this.commandCount,
    required this.groupCount,
  });

  final int id;

  /// URL 尾段，如 `git-ops-commands`，同时用作深链参数。
  final String slug;

  /// 原始网页地址，设置页 / 详情页「数据来源」展示用。
  final String url;

  final String name;

  /// 页面副标题（如「代码拉取更新、发布回滚…… 126 条实战命令」）。
  final String tagline;

  /// 分类页里的一句话介绍。
  final String summary;

  /// lucide 图标名（`git-merge`、`square-terminal`），由 UI 映射成 Material 图标。
  final String icon;

  final String categoryKey;
  final String categoryName;
  final int commandCount;
  final int groupCount;
}

/// 速查内部的分组，如 Git 的「仓库与远程」，附带该组下的命令。
class CommandGroup {
  const CommandGroup({
    required this.id,
    required this.name,
    required this.emoji,
    required this.commands,
  });

  final int id;
  final String name;
  final String emoji;
  final List<CommandEntry> commands;
}

/// 一条命令及其说明。
class CommandEntry {
  const CommandEntry({
    required this.id,
    required this.command,
    required this.description,
    this.sheetId,
    this.sheetName,
    this.groupName,
  });

  final int id;
  final String command;
  final String description;

  /// 全局搜索结果里用来标注出处，详情页内查询时为 null。
  final int? sheetId;
  final String? sheetName;
  final String? groupName;
}

/// 「常用组合」：一条组合命令 + 场景名。
class CommandRecipe {
  const CommandRecipe({required this.name, required this.command});

  final String name;
  final String command;
}

/// 「常见问题 / 实战要点」：一条问答。
class CommandFaq {
  const CommandFaq({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// 详情页需要的全部数据。
class CheatSheetDetail {
  const CheatSheetDetail({
    required this.sheet,
    required this.about,
    required this.updated,
    required this.highlights,
    required this.groups,
    required this.recipes,
    required this.faqs,
  });

  final CheatSheet sheet;

  /// 页面「关于」的长文本。
  final String about;

  /// 「内容更新：2026-11-02」里的日期。
  final String updated;

  /// 「核心能力」列表。
  final List<String> highlights;

  final List<CommandGroup> groups;
  final List<CommandRecipe> recipes;
  final List<CommandFaq> faqs;

  /// 当前数据里的命令条数。
  int get commandCount =>
      groups.fold(0, (sum, group) => sum + group.commands.length);
}
