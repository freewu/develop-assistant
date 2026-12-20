import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:sqlite3/sqlite3.dart';

import '../models/handbook_models.dart';

/// 「手册」数据源：读取内置的 SQLite 数据库。
///
/// 数据库 `assets/db/handbook.db` 是构建期生成的只读数据（见
/// `tool/fetch_handbook.py`），运行时先复制到临时目录再以只读方式打开，
/// 做法与 `CommandStore` 一致。
class HandbookStore {
  HandbookStore._(this._db);

  final Database _db;

  static HandbookStore? _instance;
  static Future<HandbookStore>? _opening;

  /// 资产里的数据库路径。
  static const String assetPath = 'assets/db/handbook.db';

  /// 缓存文件名带版本：数据换版本时旧缓存自动失效。
  static const String _cacheName = 'handbook-v18.db';

  static Future<HandbookStore> instance() {
    final opened = _instance;
    if (opened != null) return Future<HandbookStore>.value(opened);
    return _opening ??= _open();
  }

  static Future<HandbookStore> _open() async {
    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final store = HandbookStore._(_openDatabase(bytes));
      return _instance = store;
    } finally {
      _opening = null;
    }
  }

  static Database _openDatabase(Uint8List bytes) {
    final dir = Directory('${Directory.systemTemp.path}/develop_assistant');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final file = File('${dir.path}/$_cacheName');
    if (!file.existsSync() || file.lengthSync() != bytes.length) {
      file.writeAsBytesSync(bytes, flush: true);
    }
    return sqlite3.open(file.path, mode: OpenMode.readOnly);
  }

  /// 数据来源与生成日期。
  ({String source, String generatedAt, int totalHandbooks, int totalPages})
  get meta {
    final rows = _db.select('SELECT key, value FROM meta');
    final values = <String, String>{
      for (final row in rows) '${row['key']}': '${row['value']}',
    };
    return (
      source: values['source'] ?? '',
      generatedAt: values['generated_at'] ?? '',
      totalHandbooks:
          int.tryParse(values['handbook_total'] ?? '') ?? handbooks().length,
      totalPages: int.tryParse(values['page_total'] ?? '') ?? totalPages,
    );
  }

  /// 全部文章数。
  int get totalPages =>
      (_db.select('SELECT COUNT(*) AS c FROM page').first['c'] as int);

  /// 全部手册（Java / PHP / Python / C++ / C / C# / Go / Rust / React / Node.js / Vue / Angular /
  /// HTML / CSS / JavaScript / TypeScript / Kotlin / Bash / Swift / MongoDB / PostgreSQL / MySQL / SQLite / Dart / Java 27 / Ruby / Erlang / Chrome Extensions / VS Code Extensions），按展示顺序。
  List<Handbook> handbooks() {
    final rows = _db.select('''
      SELECT h.id, h.slug, h.name, h.home_url,
             (SELECT COUNT(*) FROM page p WHERE p.handbook_id = h.id) AS pages,
             (SELECT COUNT(*) FROM section s WHERE s.handbook_id = h.id) AS sections
      FROM handbook h
      ORDER BY h.position
    ''');
    return [
      for (final row in rows)
        Handbook(
          id: row['id'] as int,
          slug: row['slug'] as String,
          name: row['name'] as String,
          homeUrl: row['home_url'] as String? ?? '',
          pageCount: row['pages'] as int? ?? 0,
          sectionCount: row['sections'] as int? ?? 0,
        ),
    ];
  }

  /// 按 slug 查一部手册。
  Handbook? handbookBySlug(String slug) {
    for (final book in handbooks()) {
      if (book.slug == slug) return book;
    }
    return null;
  }

  /// 按 id 查一部手册。
  Handbook? handbookById(int id) {
    for (final book in handbooks()) {
      if (book.id == id) return book;
    }
    return null;
  }

  /// 一部手册的目录：分区 → 页面。
  List<HandbookSection> sections(int handbookId) {
    final sectionRows = _db.select(
      'SELECT id, title FROM section WHERE handbook_id = ? ORDER BY position',
      [handbookId],
    );
    final pageRows = _db.select(
      '''
      SELECT p.id, p.handbook_id, p.section_id, p.slug, p.title, p.url,
             s.title AS section_title, h.slug AS handbook_slug, h.name AS handbook_name
      FROM page p
      JOIN section s ON s.id = p.section_id
      JOIN handbook h ON h.id = p.handbook_id
      WHERE p.handbook_id = ?
      ORDER BY s.position, p.position
    ''',
      [handbookId],
    );
    final bySection = <int, List<HandbookPageSummary>>{};
    for (final row in pageRows) {
      final page = _pageOf(row);
      bySection
          .putIfAbsent(page.sectionId, () => <HandbookPageSummary>[])
          .add(page);
    }
    return [
      for (final row in sectionRows)
        HandbookSection(
          id: row['id'] as int,
          title: row['title'] as String,
          pages: bySection[row['id'] as int] ?? const <HandbookPageSummary>[],
        ),
    ];
  }

  /// 按 id 查一篇文章的正文。
  HandbookPageDetail? pageById(int id) {
    final rows = _db.select(
      '''
      SELECT p.id, p.handbook_id, p.section_id, p.slug, p.title, p.url,
             p.description, p.blocks,
             s.title AS section_title, h.slug AS handbook_slug, h.name AS handbook_name
      FROM page p
      JOIN section s ON s.id = p.section_id
      JOIN handbook h ON h.id = p.handbook_id
      WHERE p.id = ?
    ''',
      [id],
    );
    if (rows.isEmpty) return null;
    return _detailOf(rows.first);
  }

  /// 按手册 slug + 页面 slug 查一篇文章（测试与深链用）。
  HandbookPageDetail? pageBySlug(String handbookSlug, String pageSlug) {
    final rows = _db.select(
      '''
      SELECT p.id, p.handbook_id, p.section_id, p.slug, p.title, p.url,
             p.description, p.blocks,
             s.title AS section_title, h.slug AS handbook_slug, h.name AS handbook_name
      FROM page p
      JOIN section s ON s.id = p.section_id
      JOIN handbook h ON h.id = p.handbook_id
      WHERE h.slug = ? AND p.slug = ?
    ''',
      [handbookSlug, pageSlug],
    );
    if (rows.isEmpty) return null;
    return _detailOf(rows.first);
  }

  /// 同一部手册里的上一篇 / 下一篇。
  ({HandbookPageSummary? previous, HandbookPageSummary? next}) neighbors(
    int pageId,
  ) {
    final rows = _db.select(
      '''
      SELECT p.id, p.handbook_id, p.section_id, p.slug, p.title, p.url,
             s.title AS section_title, h.slug AS handbook_slug, h.name AS handbook_name
      FROM page p
      JOIN section s ON s.id = p.section_id
      JOIN handbook h ON h.id = p.handbook_id
      WHERE p.handbook_id = (SELECT handbook_id FROM page WHERE id = ?)
      ORDER BY s.position, p.position
    ''',
      [pageId],
    );
    final all = [for (final row in rows) _pageOf(row)];
    final index = all.indexWhere((page) => page.id == pageId);
    if (index < 0) {
      return (previous: null, next: null);
    }
    return (
      previous: index > 0 ? all[index - 1] : null,
      next: index + 1 < all.length ? all[index + 1] : null,
    );
  }

  /// 全局搜索：匹配页面标题与正文，可按手册过滤。
  List<HandbookSearchHit> search(
    String query, {
    String? handbookSlug,
    int limit = 120,
  }) {
    final keyword = query.trim();
    if (keyword.isEmpty) return const <HandbookSearchHit>[];
    final where = StringBuffer(
      "(p.title LIKE ? ESCAPE '\\' OR p.search_text LIKE ? ESCAPE '\\')",
    );
    final args = <Object?>[_like(keyword), _like(keyword)];
    if (handbookSlug != null && handbookSlug.isNotEmpty) {
      where.write(" AND h.slug = ?");
      args.add(handbookSlug);
    }
    args.add(_prefix(keyword));
    args.add(limit);
    final rows = _db.select('''
      SELECT p.id, p.handbook_id, p.section_id, p.slug, p.title, p.url,
             p.search_text,
             s.title AS section_title, h.slug AS handbook_slug, h.name AS handbook_name
      FROM page p
      JOIN section s ON s.id = p.section_id
      JOIN handbook h ON h.id = p.handbook_id
      WHERE $where
      ORDER BY (p.title LIKE ? ESCAPE '\\') DESC, h.position, s.position, p.position
      LIMIT ?
    ''', args);
    return [
      for (final row in rows)
        HandbookSearchHit(
          page: _pageOf(row),
          snippet: _snippet(row['search_text'] as String? ?? '', keyword),
        ),
    ];
  }

  void dispose() {
    _db.close();
    _instance = null;
  }

  static HandbookPageSummary _pageOf(Row row) => HandbookPageSummary(
    id: row['id'] as int,
    handbookId: row['handbook_id'] as int,
    handbookSlug: row['handbook_slug'] as String,
    handbookName: row['handbook_name'] as String,
    sectionId: row['section_id'] as int,
    sectionTitle: row['section_title'] as String,
    slug: row['slug'] as String,
    title: row['title'] as String,
    url: row['url'] as String? ?? '',
  );

  static HandbookPageDetail _detailOf(Row row) {
    final rawBlocks = row['blocks'] as String? ?? '[]';
    List<HandbookBlock> blocks = const <HandbookBlock>[];
    try {
      final decoded = jsonDecode(rawBlocks);
      if (decoded is List) {
        blocks = [
          for (final item in decoded)
            if (item is Map<String, dynamic>)
              HandbookBlock.fromJson(item)
            else if (item is Map)
              HandbookBlock.fromJson(Map<String, dynamic>.from(item)),
        ];
      }
    } on FormatException {
      blocks = const <HandbookBlock>[];
    }
    return HandbookPageDetail(
      summary: _pageOf(row),
      description: row['description'] as String? ?? '',
      blocks: blocks,
    );
  }

  static String _snippet(String text, String keyword) {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return '';
    final index = clean.toLowerCase().indexOf(keyword.toLowerCase());
    if (index < 0) {
      return clean.length <= 160 ? clean : '${clean.substring(0, 160)}…';
    }
    final start = math.max(0, index - 48);
    final end = math.min(clean.length, index + keyword.length + 110);
    final prefix = start > 0 ? '…' : '';
    final suffix = end < clean.length ? '…' : '';
    return '$prefix${clean.substring(start, end)}$suffix';
  }

  static String _like(String keyword) => '%${_escape(keyword)}%';

  static String _prefix(String keyword) => '${_escape(keyword)}%';

  static String _escape(String keyword) => keyword
      .replaceAll('\\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');
}
