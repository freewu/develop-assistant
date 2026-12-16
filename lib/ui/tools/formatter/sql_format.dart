/// SQL 格式化（纯 Dart，不依赖 sql-formatter）。
///
/// 支持常用方言选择、关键字大小写（保留 / 大写 / 小写）与三种对齐风格
/// （standard / tabularLeft / tabularRight）。输出与 sql-formatter 的常见
/// 快照保持一致：SELECT/FROM/WHERE 等子句独占一行，列表按顶层逗号换行，
/// WHERE 中顶层 AND/OR 换行，tabular 风格把关键字对齐到第 10 列。

library;

enum SqlLanguage {
  mysql,
  mariadb,
  postgresql,
  spark,
  sqlite,
  hive,
  sql,
  db2,
  bigquery,
  n1ql,
  plsql,
  redshift,
  trino,
  transactsql,
  singlestoredb,
  snowflake,
}

enum SqlKeywordCase { preserve, upper, lower }

enum SqlIndentStyle { standard, tabularLeft, tabularRight }

class SqlFormatOptions {
  const SqlFormatOptions({
    this.language = SqlLanguage.mysql,
    this.keywordCase = SqlKeywordCase.upper,
    this.indentStyle = SqlIndentStyle.standard,
    this.indentSize = 2,
  });

  final SqlLanguage language;
  final SqlKeywordCase keywordCase;
  final SqlIndentStyle indentStyle;
  final int indentSize;
}

/// 格式化 SQL 文本；空输入返回空串。
String formatSql(
  String source, {
  SqlFormatOptions options = const SqlFormatOptions(),
}) {
  final tokens = _tokenizeSql(source);
  if (tokens.isEmpty) return '';
  return _SqlFormatter(tokens, options).run();
}

// ---------------------------------------------------------------------------
// 词法
// ---------------------------------------------------------------------------

enum _TokType { word, number, string, quoted, comment, punct }

class _Tok {
  _Tok(this.type, this.text) : lower = text.toLowerCase();
  final _TokType type;
  final String text;
  final String lower;
}

const List<String> _multiPuncts = [
  '<=',
  '>=',
  '<>',
  '!=',
  '||',
  '::',
  '->>',
  '->',
  ':=',
  '<<',
  '>>',
];

List<_Tok> _tokenizeSql(String src) {
  final n = src.length;
  final tokens = <_Tok>[];
  var i = 0;
  bool isWordStart(int c) =>
      (c >= 0x41 && c <= 0x5a) ||
      (c >= 0x61 && c <= 0x7a) ||
      c == 0x5f ||
      c == 0x24 ||
      c >= 0x80;
  bool isWordPart(int c) => isWordStart(c) || (c >= 0x30 && c <= 0x39);
  bool isDigit(int c) => c >= 0x30 && c <= 0x39;
  bool isWs(int c) => c == 0x20 || c == 0x09 || c == 0x0a || c == 0x0d;

  String scanQuoted(String quote, bool allowDoubleEscape) {
    final start = i;
    i += quote.length;
    while (i < n) {
      if (src.startsWith('\\', i) && i + 1 < n) {
        i += 2;
        continue;
      }
      if (src.startsWith(quote, i)) {
        if (allowDoubleEscape && src.startsWith(quote + quote, i)) {
          i += quote.length * 2;
          continue;
        }
        i += quote.length;
        return src.substring(start, i);
      }
      i += 1;
    }
    return src.substring(start);
  }

  while (i < n) {
    final c = src.codeUnitAt(i);
    if (isWs(c)) {
      i += 1;
      continue;
    }
    if (src.startsWith('--', i) || (c == 0x23 /* # */ )) {
      final start = i;
      while (i < n && src.codeUnitAt(i) != 0x0a) {
        i += 1;
      }
      tokens.add(_Tok(_TokType.comment, src.substring(start, i).trimRight()));
      continue;
    }
    if (src.startsWith('/*', i)) {
      final start = i;
      final end = src.indexOf('*/', i + 2);
      i = end < 0 ? n : end + 2;
      tokens.add(_Tok(_TokType.comment, src.substring(start, i)));
      continue;
    }
    if (src[i] == "'") {
      tokens.add(_Tok(_TokType.string, scanQuoted("'", true)));
      continue;
    }
    if (src[i] == '"' || src[i] == '`') {
      tokens.add(_Tok(_TokType.quoted, scanQuoted(src[i], true)));
      continue;
    }
    if (src[i] == '[' && i + 1 < n && isWordStart(src.codeUnitAt(i + 1))) {
      final start = i;
      final end = src.indexOf(']', i + 1);
      i = end < 0 ? n : end + 1;
      tokens.add(_Tok(_TokType.quoted, src.substring(start, i)));
      continue;
    }
    if (isDigit(c) ||
        (src[i] == '.' && i + 1 < n && isDigit(src.codeUnitAt(i + 1)))) {
      final start = i;
      if (src.startsWith('0x', i) || src.startsWith('0X', i)) {
        i += 2;
        while (i < n && RegExp(r'[0-9a-fA-F]').hasMatch(src[i])) {
          i += 1;
        }
      } else {
        while (i < n && (isDigit(src.codeUnitAt(i)) || src[i] == '.')) {
          i += 1;
        }
        if (i < n && (src[i] == 'e' || src[i] == 'E')) {
          i += 1;
          if (i < n && (src[i] == '+' || src[i] == '-')) i += 1;
          while (i < n && isDigit(src.codeUnitAt(i))) {
            i += 1;
          }
        }
      }
      tokens.add(_Tok(_TokType.number, src.substring(start, i)));
      continue;
    }
    if (isWordStart(c)) {
      final start = i;
      i += 1;
      while (i < n && isWordPart(src.codeUnitAt(i))) {
        i += 1;
      }
      tokens.add(_Tok(_TokType.word, src.substring(start, i)));
      continue;
    }
    var matched = '';
    for (final p in _multiPuncts) {
      if (src.startsWith(p, i)) {
        matched = p;
        break;
      }
    }
    if (matched.isNotEmpty) {
      tokens.add(_Tok(_TokType.punct, matched));
      i += matched.length;
      continue;
    }
    tokens.add(_Tok(_TokType.punct, src[i]));
    i += 1;
  }
  return tokens;
}

// ---------------------------------------------------------------------------
// 关键字表
// ---------------------------------------------------------------------------

const Set<String> _sqlKeywords = {
  'select',
  'distinct',
  'all',
  'from',
  'where',
  'and',
  'or',
  'not',
  'null',
  'is',
  'in',
  'like',
  'ilike',
  'between',
  'exists',
  'true',
  'false',
  'unknown',
  'group',
  'by',
  'order',
  'having',
  'limit',
  'offset',
  'fetch',
  'first',
  'next',
  'rows',
  'only',
  'asc',
  'desc',
  'insert',
  'into',
  'values',
  'update',
  'set',
  'delete',
  'create',
  'table',
  'alter',
  'drop',
  'truncate',
  'primary',
  'key',
  'foreign',
  'references',
  'default',
  'constraint',
  'unique',
  'index',
  'view',
  'add',
  'column',
  'join',
  'left',
  'right',
  'inner',
  'outer',
  'full',
  'cross',
  'natural',
  'on',
  'using',
  'union',
  'intersect',
  'except',
  'case',
  'when',
  'then',
  'else',
  'end',
  'as',
  'with',
  'returning',
  'replace',
  'if',
  'temporary',
  'database',
  'schema',
  'check',
  'auto_increment',
  'unsigned',
  'int',
  'integer',
  'bigint',
  'smallint',
  'tinyint',
  'varchar',
  'char',
  'text',
  'date',
  'time',
  'timestamp',
  'datetime',
  'boolean',
  'bool',
  'decimal',
  'numeric',
  'float',
  'double',
  'real',
  'json',
  'jsonb',
  'uuid',
  'serial',
  'blob',
  'count',
  'sum',
  'avg',
  'min',
  'max',
  'coalesce',
  'ifnull',
  'concat',
  'substr',
  'substring',
  'length',
  'lower',
  'upper',
  'now',
  'cast',
  'round',
  'abs',
};

const Set<String> _sqlFunctions = {
  'count',
  'sum',
  'avg',
  'min',
  'max',
  'coalesce',
  'ifnull',
  'concat',
  'substr',
  'substring',
  'length',
  'lower',
  'upper',
  'now',
  'cast',
  'round',
  'abs',
  'date',
  'time',
  'year',
  'month',
  'day',
  'replace',
  'trim',
  'ltrim',
  'rtrim',
  'format',
  'group_concat',
  'json_object',
  'json_array',
  'greatest',
  'least',
};

const Set<String> _sqlDataTypes = {
  'int',
  'integer',
  'bigint',
  'smallint',
  'tinyint',
  'mediumint',
  'varchar',
  'nvarchar',
  'char',
  'nchar',
  'character',
  'varying',
  'text',
  'tinytext',
  'mediumtext',
  'longtext',
  'blob',
  'tinyblob',
  'mediumblob',
  'longblob',
  'binary',
  'varbinary',
  'decimal',
  'numeric',
  'number',
  'float',
  'double',
  'real',
  'bit',
  'boolean',
  'bool',
  'date',
  'time',
  'timestamp',
  'datetime',
  'year',
  'json',
  'jsonb',
  'uuid',
  'serial',
  'bigserial',
  'enum',
  'set',
  'money',
  'smallmoney',
  'interval',
};

const Set<String> _operators = {
  '=',
  '<',
  '>',
  '<=',
  '>=',
  '<>',
  '!=',
  '+',
  '-',
  '*',
  '/',
  '%',
  '||',
  '&',
  '|',
  '^',
  '~',
  '!',
  ':=',
  '<<',
  '>>',
};

const List<List<String>> _joinPhrases = [
  ['left', 'outer', 'join'],
  ['right', 'outer', 'join'],
  ['full', 'outer', 'join'],
  ['left', 'join'],
  ['right', 'join'],
  ['inner', 'join'],
  ['outer', 'join'],
  ['full', 'join'],
  ['cross', 'join'],
  ['natural', 'join'],
  ['straight_join'],
  ['join'],
];

const int _tabularWidth = 9; // 关键字对齐列（再补 1 个空格 = 第 10 列）

enum _State {
  none,
  tableTail,
  target,
  targetCreate,
  selectList,
  fromList,
  list,
  whereCond,
  limitValue,
}

// ---------------------------------------------------------------------------
// 排版
// ---------------------------------------------------------------------------

class _SqlFormatter {
  _SqlFormatter(this.tokens, this.options)
    : _tabular = options.indentStyle != SqlIndentStyle.standard,
      _stdIndent = options.indentSize.clamp(1, 8).toInt();

  final List<_Tok> tokens;
  final SqlFormatOptions options;
  final bool _tabular;
  final int _stdIndent;

  final List<String> _lines = [];
  final StringBuffer _buf = StringBuffer();
  bool _hasContent = false;
  int _pendingIndent = 0;
  int _bodyIndent = 2;

  String? _prevText;
  _TokType? _prevType;
  bool _unaryPending = false;
  bool _afterLineComment = false;

  _State _state = _State.none;
  int _globalParen = 0;
  int _clauseParen = 0;
  final List<bool> _parenBlocks = [];

  String run() {
    var i = 0;
    while (i < tokens.length) {
      final tok = tokens[i];
      if (_afterLineComment) {
        _startLine(_resumeIndent());
        _afterLineComment = false;
      }
      if (tok.type == _TokType.comment) {
        _appendToken(tok);
        if (tok.text.startsWith('--') || tok.text.startsWith('#')) {
          _afterLineComment = true;
        }
        i += 1;
        continue;
      }
      if (tok.type == _TokType.punct && tok.text == ';') {
        _appendToken(tok);
        _flushLine();
        _state = _State.none;
        _globalParen = 0;
        _clauseParen = 0;
        _parenBlocks.clear();
        _prevText = null;
        _prevType = null;
        i += 1;
        continue;
      }
      final low = tok.type == _TokType.word ? tok.lower : '';
      if (tok.type == _TokType.word && _globalParen == 0) {
        final consumed = _handleKeyword(i, low);
        if (consumed > 0) {
          i += consumed;
          continue;
        }
      }
      if (tok.type == _TokType.punct && tok.text == '(') {
        final block = _state == _State.whereCond && _parenHasLogical(i);
        _appendToken(tok);
        _globalParen += 1;
        _clauseParen += 1;
        _parenBlocks.add(block);
        if (block) {
          _startLine(_bodyIndent + _clauseParen * _stdIndent);
        }
        i += 1;
        continue;
      }
      if (tok.type == _TokType.punct && tok.text == ')') {
        final block = _parenBlocks.isNotEmpty && _parenBlocks.removeLast();
        if (_clauseParen > 0) _clauseParen -= 1;
        if (block && _state == _State.whereCond) {
          _startLine(_bodyIndent + _clauseParen * _stdIndent);
          _appendToken(tok);
        } else {
          _appendToken(tok);
        }
        if (_globalParen > 0) _globalParen -= 1;
        i += 1;
        continue;
      }
      if (tok.type == _TokType.punct && tok.text == ',' && _globalParen == 0) {
        if (_state == _State.selectList ||
            _state == _State.fromList ||
            _state == _State.list) {
          _appendToken(tok);
          _startLine(_bodyIndent);
          i += 1;
          continue;
        }
      }
      if (_state == _State.whereCond &&
          tok.type == _TokType.word &&
          (low == 'and' || low == 'or')) {
        _emitLogical(low);
        i += 1;
        continue;
      }
      _appendToken(_caseTok(tok));
      i += 1;
    }
    _flushLine();
    return _lines.join('\n');
  }

  int _resumeIndent() {
    switch (_state) {
      case _State.selectList:
      case _State.fromList:
      case _State.list:
      case _State.whereCond:
      case _State.limitValue:
        return _bodyIndent;
      default:
        return 0;
    }
  }

  // 返回消耗的 token 数量，0 表示不处理。
  int _handleKeyword(int i, String low) {
    final state = _state;
    if (state == _State.targetCreate) return 0;

    // 表名尾部（UPDATE t / DELETE FROM t）：只关心 SET / WHERE。
    if (state == _State.tableTail) {
      if (low == 'set') {
        _emitClause(['set'], _State.list);
        return 1;
      }
      if (low == 'where') {
        _emitClause(['where'], _State.whereCond);
        return 1;
      }
      return 0;
    }

    // INSERT INTO 目标：只关心 VALUES / SELECT。
    if (state == _State.target) {
      if (low == 'values') {
        _emitClause(['values'], _State.list);
        return 1;
      }
      if (low == 'select') {
        return _emitSelect(i);
      }
      return 0;
    }

    switch (low) {
      case 'delete':
        _emitInlineHeader(['delete']);
        _state = _State.tableTail;
        return 1;
      case 'update':
        _emitInlineHeader(['update']);
        _state = _State.tableTail;
        return 1;
      case 'insert':
        if (_matchWords(i, ['insert', 'into']) == 2) {
          _emitClause(['insert', 'into'], _State.target);
          return 2;
        }
        _emitClause(['insert'], _State.target);
        return 1;
      case 'create':
        if (_matchWords(i, ['create', 'table']) == 2) {
          _emitClause(['create', 'table'], _State.targetCreate);
          return 2;
        }
        return 0;
      case 'select':
        return _emitSelect(i);
      case 'from':
        _emitClause(['from'], _State.fromList);
        return 1;
      case 'where':
        _emitClause(['where'], _State.whereCond);
        return 1;
      case 'having':
        _emitClause(['having'], _State.whereCond);
        return 1;
      case 'group':
        if (_matchWords(i, ['group', 'by']) == 2) {
          _emitClause(['group', 'by'], _State.list);
          return 2;
        }
        return 0;
      case 'order':
        if (_matchWords(i, ['order', 'by']) == 2) {
          _emitClause(['order', 'by'], _State.list);
          return 2;
        }
        return 0;
      case 'limit':
        _emitClause(['limit'], _State.limitValue);
        return 1;
      case 'offset':
        _emitClause(['offset'], _State.limitValue);
        return 1;
      case 'values':
        _emitClause(['values'], _State.list);
        return 1;
      case 'set':
        _emitClause(['set'], _State.list);
        return 1;
      case 'union':
        if (_matchWords(i, ['union', 'all']) == 2) {
          _emitStandalone(['union', 'all']);
          return 2;
        }
        _emitStandalone(['union']);
        return 1;
      case 'intersect':
      case 'except':
        _emitStandalone([low]);
        return 1;
      case 'join':
      case 'left':
      case 'right':
      case 'inner':
      case 'outer':
      case 'full':
      case 'cross':
      case 'natural':
        if (_state == _State.fromList) {
          final phrase = _matchJoinPhrase(i);
          if (phrase != null) {
            _emitJoin(phrase);
            return phrase.length;
          }
        }
        return 0;
    }
    return 0;
  }

  int _emitSelect(int i) {
    if (_matchWords(i, ['select', 'distinct']) == 2) {
      _emitClause(['select', 'distinct'], _State.selectList);
      return 2;
    }
    _emitClause(['select'], _State.selectList);
    return 1;
  }

  int _matchWords(int i, List<String> words) {
    if (i + words.length > tokens.length) return 0;
    for (var k = 0; k < words.length; k++) {
      final t = tokens[i + k];
      if (t.type != _TokType.word || t.lower != words[k]) return 0;
    }
    return words.length;
  }

  List<String>? _matchJoinPhrase(int i) {
    for (final phrase in _joinPhrases) {
      if (_matchWords(i, phrase) == phrase.length) return phrase;
    }
    return null;
  }

  bool _parenHasLogical(int openIndex) {
    var depth = 0;
    for (var j = openIndex + 1; j < tokens.length; j++) {
      final t = tokens[j];
      if (t.type == _TokType.punct) {
        if (t.text == '(') depth += 1;
        if (t.text == ')') {
          if (depth == 0) return false;
          depth -= 1;
        }
      } else if (t.type == _TokType.word && depth == 0) {
        if (t.lower == 'and' || t.lower == 'or') return true;
      }
    }
    return false;
  }

  // -------------------------------------------------------------------------
  // 子句输出
  // -------------------------------------------------------------------------

  void _emitClause(List<String> words, _State nextState) {
    final text = _phraseText(words, forceKeyword: true);
    if (_tabular) {
      _startLine(0);
      _writeTabularHeader(text);
      _bodyIndent = _tabularWidth + 1;
      _state = nextState;
      _resetClauseParens();
      return;
    }
    _startLine(0);
    _writePlain(text);
    _bodyIndent = _stdIndent;
    _state = nextState;
    _resetClauseParens();
    _startLine(_bodyIndent);
  }

  void _emitStandalone(List<String> words) {
    final text = _phraseText(words, forceKeyword: true);
    if (_tabular) {
      _startLine(0);
      _writeTabularHeader(text);
      // 无正文，下一子句会另起一行；暂存缩进不会产生尾随空格。
      _writePlain(''); // no-op
      _hasContent = true;
      _state = _State.none;
      _resetClauseParens();
      return;
    }
    _startLine(0);
    _writePlain(text);
    _state = _State.none;
    _resetClauseParens();
  }

  void _emitInlineHeader(List<String> words) {
    final text = _phraseText(words, forceKeyword: true);
    if (_tabular) {
      _startLine(0);
      _writeTabularHeader(text);
      _bodyIndent = _tabularWidth + 1;
    } else {
      _startLine(0);
      _writePlain(text);
      _bodyIndent = _stdIndent;
      _prevText = words.last;
      _prevType = _TokType.word;
    }
    _resetClauseParens();
  }

  void _emitJoin(List<String> words) {
    final text = _phraseText(words, forceKeyword: true);
    if (_tabular) {
      _startLine(0);
      _writeTabularHeader(text);
      _bodyIndent = _tabularWidth + 1;
    } else {
      _startLine(_stdIndent);
      _writePlain(text);
      _prevText = words.last;
      _prevType = _TokType.word;
    }
    _state = _State.fromList;
    _resetClauseParens();
  }

  void _emitLogical(String low) {
    final word = _caseWord(low, forceKeyword: true);
    if (_tabular) {
      _startLine(_clauseParen > 0 ? _clauseParen * _stdIndent : 0);
      _writeTabularHeader(word);
    } else {
      _startLine(_bodyIndent + _clauseParen * _stdIndent);
      _writePlain(word);
      _prevText = word;
      _prevType = _TokType.word;
    }
  }

  void _resetClauseParens() {
    _clauseParen = 0;
    _parenBlocks.clear();
  }

  // -------------------------------------------------------------------------
  // 行与追加
  // -------------------------------------------------------------------------

  void _startLine(int indent) {
    if (_hasContent) {
      _lines.add(_buf.toString().trimRight());
      _buf.clear();
      _hasContent = false;
    }
    _pendingIndent = indent < 0 ? 0 : indent;
    _prevText = null;
    _prevType = null;
    _unaryPending = false;
  }

  void _flushLine() {
    if (_hasContent) {
      _lines.add(_buf.toString().trimRight());
      _buf.clear();
      _hasContent = false;
    }
  }

  void _writePlain(String text) {
    if (text.isEmpty) return;
    if (!_hasContent) {
      _buf.write(' ' * _pendingIndent);
      _hasContent = true;
    }
    _buf.write(text);
  }

  void _writeTabularHeader(String keyword) {
    final left = options.indentStyle == SqlIndentStyle.tabularLeft;
    final padded = left
        ? '${keyword.padRight(_tabularWidth)} '
        : '${keyword.padLeft(_tabularWidth)} ';
    _writePlain(padded);
    _prevText = null;
    _prevType = null;
  }

  String _phraseText(List<String> words, {required bool forceKeyword}) {
    final arr = <String>[];
    for (var k = 0; k < words.length; k++) {
      arr.add(k == 0 ? words[k] : words[k]);
    }
    // words 保留原始大小写（join 短语来自关键字表小写；delete/select 等也是小写），
    // case 转换在 _caseWord 内完成。
    return arr.map((w) => _caseWord(w, forceKeyword: forceKeyword)).join(' ');
  }

  String _caseWord(String word, {bool forceKeyword = false}) {
    final lower = word.toLowerCase();
    if (!forceKeyword && !_sqlKeywords.contains(lower)) return word;
    switch (options.keywordCase) {
      case SqlKeywordCase.preserve:
        return word;
      case SqlKeywordCase.upper:
        return word.toUpperCase();
      case SqlKeywordCase.lower:
        return word.toLowerCase();
    }
  }

  _Tok _caseTok(_Tok tok) {
    if (tok.type != _TokType.word) return tok;
    final text = _caseWord(tok.text);
    if (text == tok.text) return tok;
    return _Tok(tok.type, text);
  }

  void _appendToken(_Tok tok) {
    final text = tok.text;
    final prev = _prevText;
    var space = false;
    if (_hasContent && prev != null) {
      final noSpaceBefore =
          text == ',' ||
          text == ';' ||
          text == ')' ||
          text == ']' ||
          text == '.' ||
          text == '::' ||
          text == '->' ||
          text == '->>';
      final prevIsOpen =
          prev == '(' ||
          prev == '[' ||
          prev == '.' ||
          prev == '::' ||
          prev == '->' ||
          prev == '->>';
      if (noSpaceBefore) {
        space = false;
      } else if (prevIsOpen) {
        space = false;
      } else if (_unaryPending) {
        space = false;
      } else if (prev == ',') {
        space = true;
      } else if (text == '(') {
        final prevWord = prev.toLowerCase();
        space =
            !(_prevType == _TokType.word &&
                (_sqlFunctions.contains(prevWord) ||
                    _sqlDataTypes.contains(prevWord)));
      } else if (_operators.contains(text) || _operators.contains(prev)) {
        space = true;
      } else if (_prevType == _TokType.punct && prev == ')') {
        space = true;
      } else {
        space = true;
      }
    }
    // 一元运算符判定
    final isUnary =
        _operators.contains(text) &&
        (text == '-' || text == '+' || text == '~') &&
        (prev == null ||
            (_prevType == _TokType.punct &&
                (prev == '(' ||
                    prev == '[' ||
                    prev == ',' ||
                    _operators.contains(prev))) ||
            (_prevType == _TokType.word &&
                const {
                  'and',
                  'or',
                  'not',
                  'select',
                  'where',
                  'when',
                  'then',
                  'else',
                  'by',
                  'set',
                  'values',
                  'on',
                  'having',
                  'limit',
                  'offset',
                  'between',
                  'in',
                  'like',
                  'return',
                  'distinct',
                }.contains(prev.toLowerCase())));
    if (!_hasContent) {
      _buf.write(' ' * _pendingIndent);
      _hasContent = true;
      space = false;
    }
    if (space) _buf.write(' ');
    _buf.write(text);
    _prevText = text;
    _prevType = tok.type;
    _unaryPending = isUnary;
  }
}
