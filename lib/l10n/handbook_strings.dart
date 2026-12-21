import 'app_language.dart';

/// 「手册」页与文章详情页的界面文案。
///
/// 正文内容来自 w3schools 的英文原文，只有界面外壳做多语言翻译。
abstract class HandbookStrings {
  const HandbookStrings();

  static HandbookStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  /// 工具卡片与页面标题。
  String get title;

  /// 列出总览：`{0}` 部手册，`{1}` 篇文章。
  String overview(int handbooks, int pages);

  /// 单部手册的文章数 / 某分区下的文章数。
  String pageCount(int count);

  /// 单部手册的章节分组数。
  String sectionCount(int count);

  /// 各部手册的简介。
  String get taglineJava;
  String get taglinePhp;
  String get taglinePython;
  String get taglineCpp;
  String get taglineC;
  String get taglineCs;
  String get taglineGo;
  String get taglineRust;
  String get taglineReact;
  String get taglineNodejs;
  String get taglineVue;
  String get taglineAngular;
  String get taglineHtml;
  String get taglineCss;
  String get taglineJs;
  String get taglineTypescript;
  String get taglineKotlin;
  String get taglineBash;
  String get taglineSwift;
  String get taglineMongodb;
  String get taglinePostgresql;
  String get taglineMysql;
  String get taglineSqlite;
  String get taglineDart;
  String get taglineJava8;
  String get taglineJava27;
  String get taglineRuby;
  String get taglineErlang;
  String get taglineChrome;
  String get taglineVscode;
  String get taglineEbpf;
  String get taglineJust;

  String tagline(String slug) => switch (slug) {
    'php' => taglinePhp,
    'python' => taglinePython,
    'cpp' => taglineCpp,
    'c' => taglineC,
    'cs' => taglineCs,
    'go' => taglineGo,
    'rust' => taglineRust,
    'react' => taglineReact,
    'nodejs' => taglineNodejs,
    'vue' => taglineVue,
    'angular' => taglineAngular,
    'html' => taglineHtml,
    'css' => taglineCss,
    'js' => taglineJs,
    'typescript' => taglineTypescript,
    'kotlin' => taglineKotlin,
    'bash' => taglineBash,
    'swift' => taglineSwift,
    'mongodb' => taglineMongodb,
    'postgresql' => taglinePostgresql,
    'mysql' => taglineMysql,
    'sqlite' => taglineSqlite,
    'dart' => taglineDart,
    'java8' => taglineJava8,
    'java27' => taglineJava27,
    'ruby' => taglineRuby,
    'erlang' => taglineErlang,
    'chrome' => taglineChrome,
    'vscode' => taglineVscode,
    'ebpf' => taglineEbpf,
    'just' => taglineJust,
    _ => taglineJava,
  };

  String get searchHint;
  String get searchClear;
  String get searchResults;

  /// 置顶手册分区的标题。
  String get pinnedTitle;
  String get searchEmpty;
  String get searchEmptyHint;

  /// 手册目录页内的搜索框提示。
  String get tocSearchHint;

  /// 目录页内搜索没有结果。
  String get tocEmpty;
  String get tocEmptyHint;

  String get copy;
  String get copied;

  String get previous;
  String get next;

  /// 数据加载失败时的标题与重试按钮。
  String get loadFailed;
  String get retry;

  /// 设置页「番外 / 数据来源」不需要暴露链接，这里只保留给目录页的副标题。
  String get source => 'w3schools';
}

class _ZhHans extends HandbookStrings {
  const _ZhHans();

  @override
  String get title => '手册';
  @override
  String overview(int handbooks, int pages) => '$handbooks 部手册 · $pages 篇文章';
  @override
  String pageCount(int count) => '$count 篇';
  @override
  String sectionCount(int count) => '$count 个章节';
  @override
  String get taglineJava => 'Java 基础语法、面向对象、集合与常用 API 参考';
  @override
  String get taglinePhp => 'PHP 语法、表单、面向对象、数据库与函数参考';
  @override
  String get taglinePython => 'Python 基础、类、模块、数据处理与内置参考';
  @override
  String get taglineCpp => 'C++ 基础语法、函数、类、STL 与标准库参考';
  @override
  String get taglineC => 'C 基础语法、指针、结构体、内存管理与标准库参考';
  @override
  String get taglineCs => 'C# 语法、面向对象、集合、LINQ 与 .NET 基础';
  @override
  String get taglineGo => 'Go 语法、Effective Go 实践与标准库参考';
  @override
  String get taglineRust => 'Rust 语法、所有权、借用、数据结构与错误处理';
  @override
  String get taglineReact => 'React 组件、JSX、Hooks、表单与常用库';
  @override
  String get taglineNodejs => 'Node.js 模块、异步、核心模块、Express 与数据库';
  @override
  String get taglineVue => 'Vue 指令、组件、表单、路由与 Composition API';
  @override
  String get taglineAngular => 'Angular 模板、组件、依赖注入、路由与 Signals';
  @override
  String get taglineHtml => 'HTML 基础标签、表单、图形、媒体与 Web API 入门';
  @override
  String get taglineCss => 'CSS 选择器、盒模型、Flexbox、Grid 与响应式布局';
  @override
  String get taglineJs => 'JavaScript 语法、DOM、事件、异步、Web API 与高级特性';
  @override
  String get taglineTypescript => 'TypeScript 类型系统、接口、泛型、配置与高级用法';
  @override
  String get taglineKotlin => 'Kotlin 语法、集合、类与对象、异常与实战示例';
  @override
  String get taglineBash => 'Bash 脚本、基本命令、管道重定向、文本处理与系统管理';
  @override
  String get taglineSwift => 'Swift 语法、函数、面向对象、并发与 SwiftUI 开发基础';
  @override
  String get taglineMongodb => 'MongoDB 文档数据库、CRUD、聚合、索引与 mongosh 实战';
  @override
  String get taglinePostgresql => 'PostgreSQL 数据库、建表、增删改查与 SQL 语法基础';
  @override
  String get taglineMysql => 'MySQL 数据库、SQL 查询、表操作与内置函数参考';
  @override
  String get taglineSqlite => 'SQLite 数据库、SQL 查询、表结构与内置函数参考';
  @override
  String get taglineDart => 'Dart 语法、集合、函数、面向对象、异步与 Dart 3 新特性';
  @override
  String get taglineJava8 => 'Java 8 标准库 API 参考：包、类与接口速查';
  @override
  String get taglineJava27 => 'Java SE 27 标准库 API 参考：模块、包、类与接口速查';
  @override
  String get taglineRuby => 'Ruby 4.0 核心类与标准库 API 参考：类、模块与方法速查';
  @override
  String get taglineErlang => 'Erlang/OTP 29 模块 API 与系统参考：函数、类型与 OTP 设计指南';
  @override
  String get taglineChrome => 'Chrome 扩展程序 Manifest V3 参考：API、权限与清单文件字段速查';
  @override
  String get taglineVscode =>
      'VS Code 扩展开发指南与 Extension API 参考：贡献点、语言扩展与 API 速查';
  @override
  String get taglineEbpf => 'eBPF 官方文档：核心概念、程序与映射类型、辅助函数、KFuncs 与 Libbpf API';
  @override
  String get taglineJust => 'Just 命令运行器官方手册：配方、参数、依赖、模块与语法参考';
  @override
  String get searchHint => '搜索全部手册';
  @override
  String get searchClear => '清空搜索';
  @override
  String get searchResults => '搜索结果';
  @override
  String get pinnedTitle => '置顶手册';
  @override
  String get searchEmpty => '没有找到相关内容';
  @override
  String get searchEmptyHint => '换个关键词，或点右侧的叉号清空搜索。';
  @override
  String get tocSearchHint => '在本手册内搜索页面';
  @override
  String get tocEmpty => '没有匹配的页面';
  @override
  String get tocEmptyHint => '换个关键词，或清空搜索查看全部章节。';
  @override
  String get copy => '复制代码';
  @override
  String get copied => '已复制代码';
  @override
  String get previous => '上一篇';
  @override
  String get next => '下一篇';
  @override
  String get loadFailed => '手册数据加载失败';
  @override
  String get retry => '重试';
  @override
  String get source => 'w3schools';
}

class _ZhHant extends HandbookStrings {
  const _ZhHant();

  @override
  String get title => '手冊';
  @override
  String overview(int handbooks, int pages) => '$handbooks 部手冊 · $pages 篇文章';
  @override
  String pageCount(int count) => '$count 篇';
  @override
  String sectionCount(int count) => '$count 個章節';
  @override
  String get taglineJava => 'Java 基礎語法、物件導向、集合與常用 API 參考';
  @override
  String get taglinePhp => 'PHP 語法、表單、物件導向、資料庫與函式參考';
  @override
  String get taglinePython => 'Python 基礎、類別、模組、資料處理與內建參考';
  @override
  String get taglineCpp => 'C++ 基礎語法、函式、類別、STL 與標準函式庫參考';
  @override
  String get taglineC => 'C 基礎語法、指標、結構體、記憶體管理與標準函式庫參考';
  @override
  String get taglineCs => 'C# 語法、物件導向、集合、LINQ 與 .NET 基礎';
  @override
  String get taglineGo => 'Go 語法、Effective Go 實踐與標準函式庫參考';
  @override
  String get taglineRust => 'Rust 語法、所有權、借用、資料結構與錯誤處理';
  @override
  String get taglineReact => 'React 元件、JSX、Hooks、表單與常用函式庫';
  @override
  String get taglineNodejs => 'Node.js 模組、非同步、核心模組、Express 與資料庫';
  @override
  String get taglineVue => 'Vue 指令、元件、表單、路由與 Composition API';
  @override
  String get taglineAngular => 'Angular 範本、元件、依賴注入、路由與 Signals';
  @override
  String get taglineHtml => 'HTML 基礎標籤、表單、圖形、媒體與 Web API 入門';
  @override
  String get taglineCss => 'CSS 選擇器、盒模型、Flexbox、Grid 與響應式版面';
  @override
  String get taglineJs => 'JavaScript 語法、DOM、事件、非同步、Web API 與進階特性';
  @override
  String get taglineTypescript => 'TypeScript 型別系統、介面、泛型、設定與進階用法';
  @override
  String get taglineKotlin => 'Kotlin 語法、集合、類別與物件、例外與實戰範例';
  @override
  String get taglineBash => 'Bash 腳本、基本指令、管線重新導向、文字處理與系統管理';
  @override
  String get taglineSwift => 'Swift 語法、函式、物件導向、並行與 SwiftUI 開發基礎';
  @override
  String get taglineMongodb => 'MongoDB 文件資料庫、CRUD、彙總、索引與 mongosh 實戰';
  @override
  String get taglinePostgresql => 'PostgreSQL 資料庫、建表、增刪改查與 SQL 語法基礎';
  @override
  String get taglineMysql => 'MySQL 資料庫、SQL 查詢、資料表操作與內建函式參考';
  @override
  String get taglineSqlite => 'SQLite 資料庫、SQL 查詢、資料表結構與內建函式參考';
  @override
  String get taglineDart => 'Dart 語法、集合、函式、物件導向、非同步與 Dart 3 新特性';
  @override
  String get taglineJava8 => 'Java 8 標準函式庫 API 參考：套件、類別與介面速查';
  @override
  String get taglineJava27 => 'Java SE 27 標準函式庫 API 參考：模組、套件、類別與介面速查';
  @override
  String get taglineRuby => 'Ruby 4.0 核心類別與標準函式庫 API 參考：類別、模組與方法速查';
  @override
  String get taglineErlang => 'Erlang/OTP 29 模組 API 與系統參考：函式、型別與 OTP 設計指南';
  @override
  String get taglineChrome => 'Chrome 擴充功能 Manifest V3 參考：API、權限與資訊清單檔案欄位速查';
  @override
  String get taglineVscode =>
      'VS Code 擴充功能開發指南與 Extension API 參考：貢獻點、語言擴充與 API 速查';
  @override
  String get taglineEbpf => 'eBPF 官方文件：核心概念、程式與對映型別、輔助函式、KFuncs 與 Libbpf API';
  @override
  String get taglineJust => 'Just 指令執行器官方手冊：配方、參數、相依性、模組與語法參考';
  @override
  String get searchHint => '搜尋全部手冊';
  @override
  String get searchClear => '清除搜尋';
  @override
  String get searchResults => '搜尋結果';
  @override
  String get pinnedTitle => '置頂手冊';
  @override
  String get searchEmpty => '找不到相關內容';
  @override
  String get searchEmptyHint => '換個關鍵字，或點右側的叉號清除搜尋。';
  @override
  String get tocSearchHint => '在本手冊內搜尋頁面';
  @override
  String get tocEmpty => '沒有符合的頁面';
  @override
  String get tocEmptyHint => '換個關鍵字，或清除搜尋查看全部章節。';
  @override
  String get copy => '複製程式碼';
  @override
  String get copied => '已複製程式碼';
  @override
  String get previous => '上一篇';
  @override
  String get next => '下一篇';
  @override
  String get loadFailed => '手冊資料載入失敗';
  @override
  String get retry => '重試';
  @override
  String get source => 'w3schools';
}

class _En extends HandbookStrings {
  const _En();

  @override
  String get title => 'Handbook';
  @override
  String overview(int handbooks, int pages) =>
      '$handbooks handbooks · $pages articles';
  @override
  String pageCount(int count) => '$count articles';
  @override
  String sectionCount(int count) => '$count sections';
  @override
  String get taglineJava =>
      'Java syntax, OOP, collections and common API reference';
  @override
  String get taglinePhp =>
      'PHP syntax, forms, OOP, databases and function reference';
  @override
  String get taglinePython =>
      'Python basics, classes, modules, data and built-in reference';
  @override
  String get taglineCpp =>
      'C++ basics, functions, classes, STL and standard library reference';
  @override
  String get taglineC =>
      'C basics, pointers, structs, memory management and standard library';
  @override
  String get taglineCs => 'C# syntax, OOP, collections, LINQ and .NET basics';
  @override
  String get taglineGo =>
      'Go syntax, Effective Go practices and standard library reference';
  @override
  String get taglineRust =>
      'Rust syntax, ownership, borrowing, data structures and error handling';
  @override
  String get taglineReact =>
      'React components, JSX, hooks, forms and popular libraries';
  @override
  String get taglineNodejs =>
      'Node.js modules, async, core modules, Express and databases';
  @override
  String get taglineVue =>
      'Vue directives, components, forms, routing and Composition API';
  @override
  String get taglineAngular =>
      'Angular templates, components, dependency injection, routing and signals';
  @override
  String get taglineHtml =>
      'HTML elements, forms, graphics, media and Web APIs';
  @override
  String get taglineCss =>
      'CSS selectors, box model, Flexbox, Grid and responsive design';
  @override
  String get taglineJs =>
      'JavaScript syntax, DOM, events, async, Web APIs and advanced topics';
  @override
  String get taglineTypescript =>
      'TypeScript types, interfaces, generics, config and advanced usage';
  @override
  String get taglineKotlin =>
      'Kotlin syntax, collections, classes, exceptions and examples';
  @override
  String get taglineBash =>
      'Bash scripting, commands, pipes, redirection, text processing and system tools';
  @override
  String get taglineSwift =>
      'Swift syntax, functions, OOP, concurrency and SwiftUI basics';
  @override
  String get taglineMongodb =>
      'MongoDB documents, CRUD, aggregation, indexes and mongosh';
  @override
  String get taglinePostgresql =>
      'PostgreSQL databases, tables, CRUD and SQL syntax basics';
  @override
  String get taglineMysql =>
      'MySQL databases, SQL queries, tables and built-in function reference';
  @override
  String get taglineSqlite =>
      'SQLite databases, SQL queries, schema and built-in function reference';
  @override
  String get taglineDart =>
      'Dart syntax, collections, functions, OOP, async and Dart 3 features';
  @override
  String get taglineJava8 =>
      'Java 8 standard library API reference: packages, classes and interfaces';
  @override
  String get taglineJava27 =>
      'Java SE 27 standard library API reference: modules, packages and classes';
  @override
  String get taglineRuby =>
      'Ruby 4.0 core and standard library API reference: classes, modules and methods';
  @override
  String get taglineErlang =>
      'Erlang/OTP 29 module API and system reference: functions, types and OTP guides';
  @override
  String get taglineChrome =>
      'Chrome Extensions Manifest V3 reference: APIs, permissions and manifest keys';
  @override
  String get taglineVscode =>
      'VS Code extension guides and Extension API reference: contribution points, language extensions and API lookups';
  @override
  String get taglineEbpf =>
      'eBPF official docs: core concepts, program and map types, helper functions, KFuncs and Libbpf API';
  @override
  String get taglineJust =>
      'Just command runner official manual: recipes, parameters, dependencies, modules and syntax';
  @override
  String get searchHint => 'Search all handbooks';
  @override
  String get searchClear => 'Clear search';
  @override
  String get searchResults => 'Search results';
  @override
  String get pinnedTitle => 'Pinned handbooks';
  @override
  String get searchEmpty => 'No matching content';
  @override
  String get searchEmptyHint =>
      'Try another keyword, or tap the cross to clear the search.';
  @override
  String get tocSearchHint => 'Search pages in this handbook';
  @override
  String get tocEmpty => 'No matching pages';
  @override
  String get tocEmptyHint =>
      'Try another keyword, or clear the search to browse all sections.';
  @override
  String get copy => 'Copy code';
  @override
  String get copied => 'Code copied';
  @override
  String get previous => 'Previous';
  @override
  String get next => 'Next';
  @override
  String get loadFailed => 'Failed to load handbook data';
  @override
  String get retry => 'Retry';
  @override
  String get source => 'w3schools';
}

class _Ja extends HandbookStrings {
  const _Ja();

  @override
  String get title => 'ハンドブック';
  @override
  String overview(int handbooks, int pages) =>
      '$handbooks 冊のハンドブック · $pages 記事';
  @override
  String pageCount(int count) => '$count 記事';
  @override
  String sectionCount(int count) => '$count セクション';
  @override
  String get taglineJava => 'Java の基本構文、OOP、コレクション、主要 API リファレンス';
  @override
  String get taglinePhp => 'PHP の構文、フォーム、OOP、データベース、関数リファレンス';
  @override
  String get taglinePython => 'Python の基礎、クラス、モジュール、データ処理、組み込みリファレンス';
  @override
  String get taglineCpp => 'C++ の基本構文、関数、クラス、STL、標準ライブラリリファレンス';
  @override
  String get taglineC => 'C の基本構文、ポインタ、構造体、メモリ管理、標準ライブラリ';
  @override
  String get taglineCs => 'C# の構文、OOP、コレクション、LINQ、.NET の基礎';
  @override
  String get taglineGo => 'Go の構文、Effective Go の実践、標準ライブラリリファレンス';
  @override
  String get taglineRust => 'Rust の構文、所有権、借用、データ構造、エラー処理';
  @override
  String get taglineReact => 'React のコンポーネント、JSX、フック、フォーム、人気ライブラリ';
  @override
  String get taglineNodejs => 'Node.js のモジュール、非同期、コアモジュール、Express、データベース';
  @override
  String get taglineVue => 'Vue のディレクティブ、コンポーネント、フォーム、ルーティング、Composition API';
  @override
  String get taglineAngular => 'Angular のテンプレート、コンポーネント、DI、ルーティング、Signals';
  @override
  String get taglineHtml => 'HTML の基本タグ、フォーム、グラフィック、メディア、Web API';
  @override
  String get taglineCss => 'CSS セレクタ、ボックスモデル、Flexbox、Grid、レスポンシブ設計';
  @override
  String get taglineJs => 'JavaScript の構文、DOM、イベント、非同期、Web API、応用';
  @override
  String get taglineTypescript => 'TypeScript の型システム、インターフェース、ジェネリクス、設定';
  @override
  String get taglineKotlin => 'Kotlin の構文、コレクション、クラス、例外、実践例';
  @override
  String get taglineBash => 'Bash のスクリプト、基本コマンド、パイプ、リダイレクト、テキスト処理';
  @override
  String get taglineSwift => 'Swift の構文、関数、オブジェクト指向、並行処理、SwiftUI の基礎';
  @override
  String get taglineMongodb => 'MongoDB のドキュメント、CRUD、集計、インデックス、mongosh';
  @override
  String get taglinePostgresql => 'PostgreSQL のデータベース、テーブル、CRUD、SQL 構文の基礎';
  @override
  String get taglineMysql => 'MySQL のデータベース、SQL クエリ、テーブル操作、組み込み関数リファレンス';
  @override
  String get taglineSqlite => 'SQLite のデータベース、SQL クエリ、テーブル設計、組み込み関数リファレンス';
  @override
  String get taglineDart => 'Dart の構文、コレクション、関数、OOP、非同期、Dart 3 の新機能';
  @override
  String get taglineJava8 => 'Java 8 標準ライブラリ API リファレンス：パッケージ、クラス、インターフェース';
  @override
  String get taglineJava27 => 'Java SE 27 標準ライブラリ API リファレンス：モジュール、パッケージ、クラス';
  @override
  String get taglineRuby => 'Ruby 4.0 コアクラスと標準ライブラリ API リファレンス：クラス・モジュール・メソッド';
  @override
  String get taglineErlang =>
      'Erlang/OTP 29 モジュール API とシステムリファレンス：関数・型・OTP ガイド';
  @override
  String get taglineChrome => 'Chrome 拡張機能 Manifest V3 リファレンス：API・権限・マニフェスト項目';
  @override
  String get taglineVscode =>
      'VS Code 拡張機能ガイドと Extension API リファレンス：コントリビューション・言語拡張・API リファレンス';
  @override
  String get taglineEbpf =>
      'eBPF 公式ドキュメント：コア概念、プログラム・マップ型、ヘルパー関数、KFuncs、Libbpf API';
  @override
  String get taglineJust => 'Just コマンドランナー公式マニュアル：レシピ、引数、依存関係、モジュール、構文';
  @override
  String get searchHint => 'すべてのハンドブックを検索';
  @override
  String get searchClear => '検索をクリア';
  @override
  String get searchResults => '検索結果';
  @override
  String get pinnedTitle => 'ピン留めしたハンドブック';
  @override
  String get searchEmpty => '一致する内容がありません';
  @override
  String get searchEmptyHint => '別のキーワードを試すか、× で検索をクリアしてください。';
  @override
  String get tocSearchHint => 'このハンドブック内のページを検索';
  @override
  String get tocEmpty => '一致するページがありません';
  @override
  String get tocEmptyHint => '別のキーワードを試すか、検索をクリアしてすべてのセクションを表示してください。';
  @override
  String get copy => 'コードをコピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get previous => '前の記事';
  @override
  String get next => '次の記事';
  @override
  String get loadFailed => 'ハンドブックデータの読み込みに失敗しました';
  @override
  String get retry => '再試行';
  @override
  String get source => 'w3schools';
}

class _Es extends HandbookStrings {
  const _Es();

  @override
  String get title => 'Manual';
  @override
  String overview(int handbooks, int pages) =>
      '$handbooks manuales · $pages artículos';
  @override
  String pageCount(int count) => '$count artículos';
  @override
  String sectionCount(int count) => '$count secciones';
  @override
  String get taglineJava =>
      'Sintaxis, POO, colecciones y referencia de API de Java';
  @override
  String get taglinePhp =>
      'Sintaxis, formularios, POO, bases de datos y referencia de PHP';
  @override
  String get taglinePython =>
      'Conceptos básicos, clases, módulos, datos y referencia de Python';
  @override
  String get taglineCpp =>
      'Sintaxis básica, funciones, clases, STL y referencia de C++';
  @override
  String get taglineC =>
      'Sintaxis, punteros, estructuras, memoria y biblioteca estándar de C';
  @override
  String get taglineCs =>
      'Sintaxis, POO, colecciones, LINQ y fundamentos de .NET en C#';
  @override
  String get taglineGo =>
      'Sintaxis de Go, Effective Go y referencia de la biblioteca estándar';
  @override
  String get taglineRust =>
      'Sintaxis, propiedad, préstamos, estructuras y errores de Rust';
  @override
  String get taglineReact =>
      'Componentes, JSX, hooks, formularios y librerías de React';
  @override
  String get taglineNodejs =>
      'Módulos, asincronía, módulos core, Express y bases de datos de Node.js';
  @override
  String get taglineVue =>
      'Directivas, componentes, formularios, rutas y Composition API de Vue';
  @override
  String get taglineAngular =>
      'Plantillas, componentes, inyección de dependencias, rutas y signals de Angular';
  @override
  String get taglineHtml =>
      'Elementos HTML, formularios, gráficos, multimedia y Web APIs';
  @override
  String get taglineCss =>
      'Selectores CSS, modelo de caja, Flexbox, Grid y diseño responsive';
  @override
  String get taglineJs =>
      'Sintaxis de JavaScript, DOM, eventos, async, Web APIs y temas avanzados';
  @override
  String get taglineTypescript =>
      'Tipos de TypeScript, interfaces, genéricos, configuración y uso avanzado';
  @override
  String get taglineKotlin =>
      'Sintaxis de Kotlin, colecciones, clases, excepciones y ejemplos';
  @override
  String get taglineBash =>
      'Scripts de Bash, comandos, tuberías, redirección, texto y sistema';
  @override
  String get taglineSwift =>
      'Sintaxis Swift, funciones, POO, concurrencia y fundamentos de SwiftUI';
  @override
  String get taglineMongodb =>
      'Documentos MongoDB, CRUD, agregación, índices y mongosh';
  @override
  String get taglinePostgresql =>
      'Bases de datos PostgreSQL, tablas, CRUD y sintaxis SQL';
  @override
  String get taglineMysql =>
      'Bases de datos MySQL, consultas SQL, tablas y referencia de funciones';
  @override
  String get taglineSqlite =>
      'Bases de datos SQLite, consultas SQL, esquemas y referencia de funciones';
  @override
  String get taglineDart =>
      'Sintaxis Dart, colecciones, funciones, POO, asíncrono y novedades de Dart 3';
  @override
  String get taglineJava8 =>
      'Referencia de la API de Java 8: paquetes, clases e interfaces';
  @override
  String get taglineJava27 =>
      'Referencia de la API de Java SE 27: módulos, paquetes y clases';
  @override
  String get taglineRuby =>
      'Referencia de la API de Ruby 4.0: clases, módulos y métodos';
  @override
  String get taglineErlang =>
      'Referencia de módulos y sistema de Erlang/OTP 29: funciones, tipos y guías OTP';
  @override
  String get taglineChrome =>
      'Referencia de Manifest V3 para extensiones de Chrome: API, permisos y claves del manifiesto';
  @override
  String get taglineVscode =>
      'Guías de extensiones de VS Code y referencia de la Extension API: puntos de contribución, extensiones de lenguaje y API';
  @override
  String get taglineEbpf =>
      'Documentación oficial de eBPF: conceptos clave, tipos de programa y mapa, funciones auxiliares, KFuncs y API de Libbpf';
  @override
  String get taglineJust =>
      'Manual oficial de Just: recetas, parámetros, dependencias, módulos y sintaxis';
  @override
  String get searchHint => 'Buscar en todos los manuales';
  @override
  String get searchClear => 'Limpiar búsqueda';
  @override
  String get searchResults => 'Resultados';
  @override
  String get pinnedTitle => 'Manuales fijados';
  @override
  String get searchEmpty => 'No se encontró contenido';
  @override
  String get searchEmptyHint =>
      'Prueba con otra palabra o pulsa la cruz para limpiar la búsqueda.';
  @override
  String get tocSearchHint => 'Buscar páginas en este manual';
  @override
  String get tocEmpty => 'No hay páginas coincidentes';
  @override
  String get tocEmptyHint =>
      'Prueba con otra palabra o limpia la búsqueda para ver todas las secciones.';
  @override
  String get copy => 'Copiar código';
  @override
  String get copied => 'Código copiado';
  @override
  String get previous => 'Anterior';
  @override
  String get next => 'Siguiente';
  @override
  String get loadFailed => 'Error al cargar los datos del manual';
  @override
  String get retry => 'Reintentar';
  @override
  String get source => 'w3schools';
}
