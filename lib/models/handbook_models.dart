/// 「手册」的数据模型。
///
/// 数据来自内置的 SQLite 数据库（`assets/db/handbook.db`，由
/// `tool/fetch_handbook.py` 抓取 w3schools 的 Java / PHP / Python / C++ / C / C# / Go / Rust / React /
/// Node.js / Vue / Angular / HTML / CSS / JavaScript / TypeScript / Kotlin / Bash / Swift / MongoDB / PostgreSQL / MySQL / SQLite / Dart 教程与参考页，
/// 以及 Oracle Java SE 27 API 包摘要页、Ruby RDoc、Erlang ExDoc、Chrome Extensions 与 VS Code Extension API 文档生成）。
/// 这些类只负责把查询结果装成 Dart 对象，不含任何业务逻辑。
library;

/// 一部手册（Java / PHP / Python / C++ / C / C# / Go / Rust / React / Node.js / Vue / Angular /
/// HTML / CSS / JavaScript / TypeScript / Kotlin / Bash / Swift / MongoDB / PostgreSQL / MySQL / SQLite / Dart / Java 27 / Ruby / Erlang / Chrome Extensions / VS Code Extensions）。
class Handbook {
  const Handbook({
    required this.id,
    required this.slug,
    required this.name,
    required this.homeUrl,
    required this.pageCount,
    required this.sectionCount,
  });

  final int id;

  /// 稳定标识：`java` / `php` / `python` / `cpp` / `c` / `cs` / `go` / `rust` / `react` / `nodejs` /
  /// `vue` / `angular` / `html` / `css` / `js` / `typescript` / `kotlin` / `bash` / `swift` / `mongodb` / `postgresql` / `mysql` / `sqlite` / `dart` / `java8` / `java27` / `ruby` / `erlang` / `chrome` / `vscode`。
  final String slug;

  final String name;

  /// 来源首页地址。
  final String homeUrl;

  /// 手册包含的文章总数。
  final int pageCount;

  /// 手册包含的章节分组数。
  final int sectionCount;
}

/// 手册侧栏里的一个分区（如 `Java Tutorial`），附带该分区下的页面。
class HandbookSection {
  const HandbookSection({
    required this.id,
    required this.title,
    required this.pages,
  });

  final int id;
  final String title;
  final List<HandbookPageSummary> pages;
}

/// 文章摘要（列表 / 搜索结果 / 上下篇导航用）。
class HandbookPageSummary {
  const HandbookPageSummary({
    required this.id,
    required this.handbookId,
    required this.handbookSlug,
    required this.handbookName,
    required this.sectionId,
    required this.sectionTitle,
    required this.slug,
    required this.title,
    required this.url,
  });

  final int id;
  final int handbookId;
  final String handbookSlug;
  final String handbookName;
  final int sectionId;
  final String sectionTitle;
  final String slug;
  final String title;
  final String url;
}

/// 全局搜索结果：命中的文章 + 命中位置附近的摘要片段。
class HandbookSearchHit {
  const HandbookSearchHit({required this.page, required this.snippet});

  final HandbookPageSummary page;
  final String snippet;
}

/// 正文里的一个内容块：标题 / 段落 / 代码 / 提示 / 列表 / 表格。
class HandbookBlock {
  const HandbookBlock({
    required this.type,
    this.level = 0,
    this.text = '',
    this.lang = '',
    this.title = '',
    this.kind = 'note',
    this.items = const <String>[],
    this.rows = const <List<String>>[],
    this.header = false,
  });

  final String type;

  /// 标题层级（`type == 'heading'` 时有效）。
  final int level;

  /// 段落 / 代码 / 提示正文。
  final String text;

  /// 代码语言（`java` / `php` / `python` / `cpp` / `c` / `csharp` / `go` / `rust` / `jsx` / `nodejs` / `vue` / `ts` …）。
  final String lang;

  /// 代码块标题（如 `Main.java`）。
  final String title;

  /// 提示类型：`note` / `warning` / `tip`。
  final String kind;

  /// 列表项。
  final List<String> items;

  /// 表格数据（二维数组）。
  final List<List<String>> rows;

  /// 表格首行是否为表头。
  final bool header;

  factory HandbookBlock.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final rawRows = json['rows'];
    return HandbookBlock(
      type: json['type'] as String? ?? 'p',
      level: (json['level'] as num?)?.toInt() ?? 0,
      text: json['text'] as String? ?? '',
      lang: json['lang'] as String? ?? '',
      title: json['title'] as String? ?? '',
      kind: json['kind'] as String? ?? 'note',
      items: rawItems is List
          ? [for (final item in rawItems) '$item']
          : const <String>[],
      rows: rawRows is List
          ? [
              for (final row in rawRows)
                if (row is List) [for (final cell in row) '$cell'],
            ]
          : const <List<String>>[],
      header: json['header'] as bool? ?? false,
    );
  }
}

/// 一篇文章的完整内容。
class HandbookPageDetail {
  const HandbookPageDetail({
    required this.summary,
    required this.description,
    required this.blocks,
  });

  final HandbookPageSummary summary;
  final String description;
  final List<HandbookBlock> blocks;
}
