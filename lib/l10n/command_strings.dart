import 'app_language.dart';

/// 「命令」页与命令详情页的界面文案。
///
/// 命令数据本身来自 tool.geek.cab，只有中文原文；这里翻译的是界面外壳
/// （标题、搜索、空态、分组标题等）。缺翻译时回落简体中文，与工具语言包
/// 的策略一致。
abstract class CommandStrings {
  const CommandStrings();

  static CommandStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  /// 页面标题。
  String get title;

  /// 标题右侧的一句话说明。
  String get subtitle;

  /// 列出总览：`{0}` 部手册，`{1}` 条命令。
  String overview(int sheets, int commands);

  /// 单部手册的命令条数。
  String sheetCommands(int count);

  /// 「13 个分类」。
  String categoryCount(int count);

  /// 全部领域的筛选项。
  String get allCategories;

  String get searchHint;
  String get searchClear;
  String get searchResults;
  String get sheetResults;

  /// 置顶命令分区的标题。
  String get pinnedTitle;
  String get searchEmpty;
  String get searchEmptyHint;

  /// 详情页内的搜索框提示。
  String get detailSearchHint;

  /// 详情页内搜索没有结果。
  String get detailEmpty;
  String get detailEmptyHint;

  String get recipes;
  String get faqs;
  String get about;
  String get highlights;
  String get updated;

  String get copy;
  String get copied;

  /// 数据加载失败时的标题与重试按钮。
  String get loadFailed;
  String get retry;

  /// 设置页「命令数据」卡片。
  String get settingsCard;
  String get settingsCardHint;
}

class _ZhHans extends CommandStrings {
  const _ZhHans();

  @override
  String get title => '命令';
  @override
  String get subtitle => '全部离线内置';
  @override
  String overview(int sheets, int commands) => '$sheets 部手册 · $commands 条命令';
  @override
  String sheetCommands(int count) => '$count 条命令';
  @override
  String categoryCount(int count) => '$count 个分类';
  @override
  String get allCategories => '全部';
  @override
  String get searchHint => '搜索命令或说明';
  @override
  String get searchClear => '清空搜索';
  @override
  String get searchResults => '搜索结果';
  @override
  String get sheetResults => '匹配的命令集';
  @override
  String get pinnedTitle => '置顶命令';
  @override
  String get searchEmpty => '没有匹配的命令';
  @override
  String get searchEmptyHint => '换个关键词试试，比如 restart、backup、kubectl、备份。';
  @override
  String get detailSearchHint => '在本手册内搜索';
  @override
  String get detailEmpty => '本手册没有匹配的命令';
  @override
  String get detailEmptyHint => '试试更短的关键词，或清空搜索看全部命令。';
  @override
  String get recipes => '常用组合';
  @override
  String get faqs => '常见问题';
  @override
  String get about => '关于';
  @override
  String get highlights => '核心能力';
  @override
  String get updated => '内容更新';
  @override
  String get copy => '复制';
  @override
  String get copied => '命令已复制';
  @override
  String get loadFailed => '命令数据加载失败';
  @override
  String get retry => '重试';
  @override
  String get settingsCard => '命令数据';
  @override
  String get settingsCardHint => '内置的离线命令数据库，按分类、手册与命令三级组织，支持全局搜索。';
}

class _ZhHant extends CommandStrings {
  const _ZhHant();

  @override
  String get title => '命令';
  @override
  String get subtitle => '全部離線內建';
  @override
  String overview(int sheets, int commands) => '$sheets 部手冊 · $commands 條命令';
  @override
  String sheetCommands(int count) => '$count 條命令';
  @override
  String categoryCount(int count) => '$count 個分類';
  @override
  String get allCategories => '全部';
  @override
  String get searchHint => '搜尋命令或說明';
  @override
  String get searchClear => '清空搜尋';
  @override
  String get searchResults => '搜尋結果';
  @override
  String get sheetResults => '符合的命令集';
  @override
  String get pinnedTitle => '置頂命令';
  @override
  String get searchEmpty => '沒有符合的命令';
  @override
  String get searchEmptyHint => '換個關鍵詞試試，例如 restart、backup、kubectl、備份。';
  @override
  String get detailSearchHint => '在本手冊內搜尋';
  @override
  String get detailEmpty => '本手冊沒有符合的命令';
  @override
  String get detailEmptyHint => '試試更短的關鍵詞，或清空搜尋看全部命令。';
  @override
  String get recipes => '常用組合';
  @override
  String get faqs => '常見問題';
  @override
  String get about => '關於';
  @override
  String get highlights => '核心能力';
  @override
  String get updated => '內容更新';
  @override
  String get copy => '複製';
  @override
  String get copied => '命令已複製';
  @override
  String get loadFailed => '命令資料載入失敗';
  @override
  String get retry => '重試';
  @override
  String get settingsCard => '命令資料';
  @override
  String get settingsCardHint => '內建的離線命令資料庫，按分類、手冊與命令三層組織，支援全域搜尋。';
}

class _En extends CommandStrings {
  const _En();

  @override
  String get title => 'Commands';
  @override
  String get subtitle => 'All bundled offline';
  @override
  String overview(int sheets, int commands) =>
      '$sheets handbooks · $commands commands';
  @override
  String sheetCommands(int count) =>
      count == 1 ? '1 command' : '$count commands';
  @override
  String categoryCount(int count) => '$count categories';
  @override
  String get allCategories => 'All';
  @override
  String get searchHint => 'Search commands or descriptions';
  @override
  String get searchClear => 'Clear search';
  @override
  String get searchResults => 'Search results';
  @override
  String get sheetResults => 'Matching command sets';
  @override
  String get pinnedTitle => 'Pinned commands';
  @override
  String get searchEmpty => 'No matching command';
  @override
  String get searchEmptyHint =>
      'Try another keyword, such as restart, backup, kubectl.';
  @override
  String get detailSearchHint => 'Search in this handbook';
  @override
  String get detailEmpty => 'No matching command here';
  @override
  String get detailEmptyHint => 'Try a shorter keyword, or clear the search.';
  @override
  String get recipes => 'Common recipes';
  @override
  String get faqs => 'Common issues';
  @override
  String get about => 'About';
  @override
  String get highlights => 'Highlights';
  @override
  String get updated => 'Updated';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Command copied';
  @override
  String get loadFailed => 'Failed to load command data';
  @override
  String get retry => 'Retry';
  @override
  String get settingsCard => 'Command data';
  @override
  String get settingsCardHint =>
      'Commands ship as a bundled offline database, grouped by '
      'category, handbook and command, with global search.';
}

class _Ja extends CommandStrings {
  const _Ja();

  @override
  String get title => 'コマンド';
  @override
  String get subtitle => 'すべてオフライン内蔵';
  @override
  String overview(int sheets, int commands) => '$sheets 冊 · $commands コマンド';
  @override
  String sheetCommands(int count) => '$count コマンド';
  @override
  String categoryCount(int count) => '$count カテゴリ';
  @override
  String get allCategories => 'すべて';
  @override
  String get searchHint => 'コマンドや説明を検索';
  @override
  String get searchClear => '検索をクリア';
  @override
  String get searchResults => '検索結果';
  @override
  String get sheetResults => '一致するコマンド集';
  @override
  String get pinnedTitle => 'ピン留めしたコマンド';
  @override
  String get searchEmpty => '一致するコマンドがありません';
  @override
  String get searchEmptyHint => 'restart、backup、kubectl など別のキーワードを試してください。';
  @override
  String get detailSearchHint => 'このマニュアル内を検索';
  @override
  String get detailEmpty => '一致するコマンドがありません';
  @override
  String get detailEmptyHint => '短いキーワードにするか、検索をクリアしてください。';
  @override
  String get recipes => 'よく使う組み合わせ';
  @override
  String get faqs => 'よくある問題';
  @override
  String get about => 'このマニュアルについて';
  @override
  String get highlights => '主な内容';
  @override
  String get updated => '更新日';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コマンドをコピーしました';
  @override
  String get loadFailed => 'コマンドデータを読み込めませんでした';
  @override
  String get retry => '再試行';
  @override
  String get settingsCard => 'コマンドデータ';
  @override
  String get settingsCardHint =>
      'コマンドはオフライン内蔵のデータベースで、カテゴリ・マニュアル・コマンドの三層で整理されています。全体検索に対応します。';
}

class _Es extends CommandStrings {
  const _Es();

  @override
  String get title => 'Comandos';
  @override
  String get subtitle => 'Todo incluido sin conexión';
  @override
  String overview(int sheets, int commands) =>
      '$sheets manuales · $commands comandos';
  @override
  String sheetCommands(int count) =>
      count == 1 ? '1 comando' : '$count comandos';
  @override
  String categoryCount(int count) => '$count categorías';
  @override
  String get allCategories => 'Todas';
  @override
  String get searchHint => 'Buscar comandos o descripciones';
  @override
  String get searchClear => 'Limpiar búsqueda';
  @override
  String get searchResults => 'Resultados';
  @override
  String get sheetResults => 'Conjuntos de comandos';
  @override
  String get pinnedTitle => 'Comandos fijados';
  @override
  String get searchEmpty => 'Ningún comando coincide';
  @override
  String get searchEmptyHint =>
      'Prueba otra palabra clave, como restart, backup o kubectl.';
  @override
  String get detailSearchHint => 'Buscar en este manual';
  @override
  String get detailEmpty => 'Ningún comando coincide aquí';
  @override
  String get detailEmptyHint =>
      'Prueba una palabra clave más corta o limpia la búsqueda.';
  @override
  String get recipes => 'Combinaciones habituales';
  @override
  String get faqs => 'Problemas frecuentes';
  @override
  String get about => 'Acerca de';
  @override
  String get highlights => 'Aspectos clave';
  @override
  String get updated => 'Actualizado';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Comando copiado';
  @override
  String get loadFailed => 'No se pudieron cargar los datos';
  @override
  String get retry => 'Reintentar';
  @override
  String get settingsCard => 'Datos de comandos';
  @override
  String get settingsCardHint =>
      'Los comandos son una base de datos incluida sin conexión, '
      'organizada por categoría, manual y comando, con búsqueda global.';
}
