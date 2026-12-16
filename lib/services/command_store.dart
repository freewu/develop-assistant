import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:sqlite3/sqlite3.dart';

import '../models/command_models.dart';

/// 命令速查数据源：读取内置的 SQLite 数据库。
///
/// 数据库 `assets/db/commands.db` 是构建期生成的只读数据（见
/// `tool/fetch_commands.py`），运行时先把它从资产里复制到临时目录，
/// 再以只读方式打开 —— SQLite 需要一个真实文件路径，而资产本身是只读的。
///
/// 查询都在主线程同步执行：数据量只有一万多条命令、单次查询走索引，
/// 实测毫秒级，不值得为它引入 isolate 与异步状态管理。
class CommandStore {
  CommandStore._(this._db);

  final Database _db;

  static CommandStore? _instance;
  static Future<CommandStore>? _opening;

  /// 资产里的数据库路径。
  static const String assetPath = 'assets/db/commands.db';

  /// 缓存文件名带上版本：资产管理里的数据换了版本号，旧缓存自动失效。
  static const String _cacheName = 'commands-v1.db';

  /// 打开（或复用）全局唯一的数据源。
  static Future<CommandStore> instance() {
    final opened = _instance;
    if (opened != null) return Future<CommandStore>.value(opened);
    return _opening ??= _open();
  }

  static Future<CommandStore> _open() async {
    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final store = CommandStore._(_openDatabase(bytes));
      return _instance = store;
    } finally {
      _opening = null;
    }
  }

  static Database _openDatabase(Uint8List bytes) {
    final dir = Directory('${Directory.systemTemp.path}/develop_assistant');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final file = File('${dir.path}/$_cacheName');
    // 资产与缓存长度不一致（换了新数据）时重新写一份。
    if (!file.existsSync() || file.lengthSync() != bytes.length) {
      file.writeAsBytesSync(bytes, flush: true);
    }
    return sqlite3.open(file.path, mode: OpenMode.readOnly);
  }

  /// 数据来源与生成日期，设置页展示用。
  ({String source, String generatedAt, int totalCommands, int totalSheets})
  get meta {
    final rows = _db.select('SELECT key, value FROM meta');
    final values = <String, String>{
      for (final row in rows) '${row['key']}': '${row['value']}',
    };
    return (
      source: values['source'] ?? '',
      generatedAt: values['generated_at'] ?? '',
      totalCommands:
          int.tryParse(values['command_total'] ?? '') ?? totalCommands,
      totalSheets: totalSheets,
    );
  }

  /// 全部速查手册数量。
  int get totalSheets =>
      (_db.select('SELECT COUNT(*) AS c FROM cheatsheet').first['c'] as int);

  /// 全部命令条数。
  int get totalCommands =>
      (_db.select('SELECT COUNT(*) AS c FROM command').first['c'] as int);

  /// 13 个领域（按页面顺序）。
  List<CommandCategory> categories() {
    final rows = _db.select('''
      SELECT c.key, c.name, c.description,
             (SELECT COUNT(*) FROM cheatsheet s WHERE s.category_id = c.id) AS sheets
      FROM category c
      ORDER BY c.position
    ''');
    return [
      for (final row in rows)
        CommandCategory(
          key: row['key'] as String,
          name: row['name'] as String,
          description: row['description'] as String? ?? '',
          sheetCount: row['sheets'] as int,
        ),
    ];
  }

  /// 速查手册列表；[categoryKey] 为空表示全部领域。
  List<CheatSheet> cheatSheets({String? categoryKey}) {
    final rows = _db.select('''
      SELECT s.id, s.slug, s.url, s.name, s.tagline, s.summary, s.icon,
             s.command_count, s.group_count, c.key AS category_key, c.name AS category_name
      FROM cheatsheet s
      JOIN category c ON c.id = s.category_id
      ${categoryKey == null ? '' : 'WHERE c.key = ?'}
      ORDER BY s.position
      ''', categoryKey == null ? const <Object?>[] : <Object?>[categoryKey]);
    return [for (final row in rows) _sheetOf(row)];
  }

  /// 按名称搜索命令集（速查手册）：匹配关键词的手册排在名称以关键词开头的后面。
  ///
  /// 结果与 [cheatSheets] 使用同一套字段，页面可以直接复用卡片展示。
  List<CheatSheet> searchSheets(String query, {int limit = 24}) {
    final keyword = query.trim();
    if (keyword.isEmpty) return const <CheatSheet>[];
    final rows = _db.select(
      '''
      SELECT s.id, s.slug, s.url, s.name, s.tagline, s.summary, s.icon,
             s.command_count, s.group_count, c.key AS category_key, c.name AS category_name
      FROM cheatsheet s
      JOIN category c ON c.id = s.category_id
      WHERE s.name LIKE ? ESCAPE '\\'
      ORDER BY (s.name LIKE ? ESCAPE '\\') DESC, s.position
      LIMIT ?
      ''',
      <Object?>[_like(keyword), _prefix(keyword), limit],
    );
    return [for (final row in rows) _sheetOf(row)];
  }

  /// 按 slug 查一部手册（深链用）。
  CheatSheet? cheatSheetBySlug(String slug) =>
      _sheetWhere('s.slug = ?', [slug]);

  /// 按 id 查一部手册（搜索结果跳转用）。
  CheatSheet? cheatSheetById(int id) => _sheetWhere('s.id = ?', [id]);

  CheatSheet? _sheetWhere(String where, List<Object?> args) {
    final rows = _db.select('''
      SELECT s.id, s.slug, s.url, s.name, s.tagline, s.summary, s.icon,
             s.command_count, s.group_count, c.key AS category_key, c.name AS category_name
      FROM cheatsheet s
      JOIN category c ON c.id = s.category_id
      WHERE $where
    ''', args);
    return rows.isEmpty ? null : _sheetOf(rows.first);
  }

  /// 详情：分组命令、常用组合、常见问题与「关于」。
  ///
  /// [query] 非空时只返回命中的命令，命中的分组保持原有顺序，
  /// 没有命中的分组会被丢掉。
  CheatSheetDetail? detail(int sheetId, {String? query}) {
    final sheetRows = _db.select(
      '''
      SELECT s.id, s.slug, s.url, s.name, s.tagline, s.summary, s.icon,
             s.command_count, s.group_count, s.about, s.updated,
             c.key AS category_key, c.name AS category_name
      FROM cheatsheet s
      JOIN category c ON c.id = s.category_id
      WHERE s.id = ?
    ''',
      [sheetId],
    );
    if (sheetRows.isEmpty) return null;
    final sheet = _sheetOf(sheetRows.first);
    final keyword = (query ?? '').trim();

    final groupRows = _db.select(
      'SELECT id, name, emoji FROM command_group WHERE cheatsheet_id = ? ORDER BY position',
      [sheetId],
    );
    final groups = <CommandGroup>[];
    for (final group in groupRows) {
      final commandRows = _db.select(
        keyword.isEmpty
            ? 'SELECT id, command, description FROM command '
                  'WHERE group_id = ? ORDER BY position'
            : 'SELECT id, command, description FROM command '
                  'WHERE group_id = ? AND (command LIKE ? ESCAPE \'\\\' '
                  'OR description LIKE ? ESCAPE \'\\\') ORDER BY position',
        keyword.isEmpty
            ? <Object?>[group['id']]
            : <Object?>[group['id'], _like(keyword), _like(keyword)],
      );
      if (keyword.isNotEmpty && commandRows.isEmpty) continue;
      groups.add(
        CommandGroup(
          id: group['id'] as int,
          name: group['name'] as String,
          emoji: group['emoji'] as String? ?? '',
          commands: [
            for (final row in commandRows)
              CommandEntry(
                id: row['id'] as int,
                command: row['command'] as String,
                description: row['description'] as String? ?? '',
              ),
          ],
        ),
      );
    }

    final recipes = _db
        .select(
          'SELECT name, command FROM recipe WHERE cheatsheet_id = ? ORDER BY position',
          [sheetId],
        )
        .map(
          (row) => CommandRecipe(
            name: row['name'] as String,
            command: row['command'] as String,
          ),
        )
        .toList();

    final faqs = _db
        .select(
          'SELECT question, answer FROM faq WHERE cheatsheet_id = ? ORDER BY position',
          [sheetId],
        )
        .map(
          (row) => CommandFaq(
            question: row['question'] as String,
            answer: row['answer'] as String? ?? '',
          ),
        )
        .toList();

    final highlights = _db
        .select(
          'SELECT text FROM highlight WHERE cheatsheet_id = ? ORDER BY position',
          [sheetId],
        )
        .map((row) => row['text'] as String)
        .toList();

    return CheatSheetDetail(
      sheet: sheet,
      about: sheetRows.first['about'] as String? ?? '',
      updated: sheetRows.first['updated'] as String? ?? '',
      highlights: highlights,
      groups: groups,
      recipes: recipes,
      faqs: faqs,
    );
  }

  /// 全局搜索：在全部手册的命令与说明里查找。
  ///
  /// 排序规则：以关键词开头的命令优先，其次是短命令（通常更通用），
  /// 最后按手册与命令的原始顺序，保证结果稳定。
  List<CommandEntry> search(String query, {int limit = 200}) {
    final keyword = query.trim();
    if (keyword.isEmpty) return const <CommandEntry>[];
    final rows = _db.select(
      '''
      SELECT cmd.id, cmd.command, cmd.description,
             s.id AS sheet_id, s.name AS sheet_name, g.name AS group_name
      FROM command cmd
      JOIN cheatsheet s ON s.id = cmd.cheatsheet_id
      JOIN command_group g ON g.id = cmd.group_id
      WHERE cmd.command LIKE ? ESCAPE '\\' OR cmd.description LIKE ? ESCAPE '\\'
      ORDER BY (cmd.command LIKE ? ESCAPE '\\') DESC,
               length(cmd.command), s.position, cmd.position
      LIMIT ?
      ''',
      <Object?>[_like(keyword), _like(keyword), _prefix(keyword), limit],
    );
    return [
      for (final row in rows)
        CommandEntry(
          id: row['id'] as int,
          command: row['command'] as String,
          description: row['description'] as String? ?? '',
          sheetId: row['sheet_id'] as int,
          sheetName: row['sheet_name'] as String,
          groupName: row['group_name'] as String? ?? '',
        ),
    ];
  }

  /// 关掉数据库（测试与热重启用）。
  void dispose() {
    _db.close();
    _instance = null;
  }

  static CheatSheet _sheetOf(Row row) => CheatSheet(
    id: row['id'] as int,
    slug: row['slug'] as String,
    url: row['url'] as String,
    name: row['name'] as String,
    tagline: row['tagline'] as String? ?? '',
    summary: row['summary'] as String? ?? '',
    icon: row['icon'] as String? ?? '',
    categoryKey: row['category_key'] as String,
    categoryName: row['category_name'] as String,
    commandCount: row['command_count'] as int? ?? 0,
    groupCount: row['group_count'] as int? ?? 0,
  );

  /// 把用户输入转成 LIKE 模式，转义 LIKE 的通配符。
  static String _like(String keyword) => '%${_escape(keyword)}%';

  static String _prefix(String keyword) => '${_escape(keyword)}%';

  static String _escape(String keyword) => keyword
      .replaceAll('\\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');
}
