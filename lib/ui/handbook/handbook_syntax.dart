/// 手册代码块的轻量语法高亮。
///
/// 不引入第三方高亮依赖：按语言维护关键字表，用一个逐字符扫描器拆出
/// 注释 / 字符串 / 数字 / 关键字 / 类型标识符五类 token，其余原样保留。
/// 纯 Dart 实现，不依赖 Flutter，方便直接单测。
library;

enum HandbookTokenKind { plain, keyword, type, string, comment, number }

class HandbookToken {
  const HandbookToken(this.text, this.kind);

  final String text;
  final HandbookTokenKind kind;
}

/// 把抓取数据里的各种语言别名归一成扫描器认识的名字。
String normalizeHandbookLanguage(String lang) {
  final value = lang.trim().toLowerCase();
  return switch (value) {
    'c++' || 'cc' || 'cxx' => 'cpp',
    'c#' || 'cs' => 'csharp',
    'golang' => 'go',
    'rs' => 'rust',
    'py' => 'python',
    'js' ||
    'javascript' ||
    'jsx' ||
    'react' ||
    'node' ||
    'nodejs' ||
    'mongodb' ||
    'mongosh' ||
    'json' => 'javascript',
    'postgresql' || 'pgsql' || 'mysql' || 'sqlite' || 'sql' => 'sql',
    'ts' || 'typescript' => 'javascript',
    'scss' || 'sass' => 'css',
    'htm' || 'xhtml' || 'xml' || 'vue' => 'html',
    'shell' || 'sh' || 'zsh' || 'bash' || 'console' => 'bash',
    'kt' || 'kotlin' => 'kotlin',
    'erl' => 'erlang',
    'justfile' => 'just',
    '' => 'plain',
    _ => value,
  };
}

/// 把一段代码拆成带类型的 token 列表，拼接后与原文完全一致。
List<HandbookToken> highlightHandbookCode(String code, String lang) {
  if (code.isEmpty) return const <HandbookToken>[];
  final language = normalizeHandbookLanguage(lang);
  if (language == 'html') return _highlightMarkup(code);
  final rules = _rulesFor(language);
  return _scan(code, rules, language);
}

class _LangRules {
  const _LangRules({
    this.keywords = const <String>{},
    this.types = const <String>{},
    this.hashComments = false,
    this.slashComments = true,
    this.dashComments = false,
    this.percentComments = false,
    this.dollarVariables = false,
    this.preprocessor = false,
    this.caseInsensitive = false,
  });

  final Set<String> keywords;
  final Set<String> types;
  final bool hashComments;
  final bool slashComments;
  final bool dashComments;
  final bool percentComments;
  final bool dollarVariables;
  final bool preprocessor;
  final bool caseInsensitive;
}

const Set<String> _javaKeywords = <String>{
  'abstract',
  'assert',
  'boolean',
  'break',
  'byte',
  'case',
  'catch',
  'char',
  'class',
  'const',
  'continue',
  'default',
  'do',
  'double',
  'else',
  'enum',
  'extends',
  'final',
  'finally',
  'float',
  'for',
  'goto',
  'if',
  'implements',
  'import',
  'instanceof',
  'int',
  'interface',
  'long',
  'native',
  'new',
  'package',
  'private',
  'protected',
  'public',
  'record',
  'return',
  'sealed',
  'short',
  'static',
  'strictfp',
  'super',
  'switch',
  'synchronized',
  'this',
  'throw',
  'throws',
  'transient',
  'try',
  'var',
  'void',
  'volatile',
  'while',
  'yield',
  'true',
  'false',
  'null',
  'permits',
  'non-sealed',
};

const Set<String> _pythonKeywords = <String>{
  'False',
  'None',
  'True',
  'and',
  'as',
  'assert',
  'async',
  'await',
  'break',
  'class',
  'continue',
  'def',
  'del',
  'elif',
  'else',
  'except',
  'finally',
  'for',
  'from',
  'global',
  'if',
  'import',
  'in',
  'is',
  'lambda',
  'match',
  'nonlocal',
  'not',
  'or',
  'pass',
  'raise',
  'return',
  'try',
  'while',
  'with',
  'yield',
  'case',
  'self',
  'cls',
};

const Set<String> _phpKeywords = <String>{
  'abstract',
  'and',
  'array',
  'as',
  'break',
  'callable',
  'case',
  'catch',
  'class',
  'clone',
  'const',
  'continue',
  'declare',
  'default',
  'die',
  'do',
  'echo',
  'else',
  'elseif',
  'empty',
  'enddeclare',
  'endfor',
  'endforeach',
  'endif',
  'endswitch',
  'endwhile',
  'enum',
  'eval',
  'exit',
  'extends',
  'final',
  'finally',
  'fn',
  'for',
  'foreach',
  'function',
  'global',
  'goto',
  'if',
  'implements',
  'include',
  'include_once',
  'instanceof',
  'insteadof',
  'interface',
  'isset',
  'list',
  'match',
  'namespace',
  'new',
  'or',
  'print',
  'private',
  'protected',
  'public',
  'readonly',
  'require',
  'require_once',
  'return',
  'static',
  'switch',
  'throw',
  'trait',
  'try',
  'unset',
  'use',
  'var',
  'while',
  'xor',
  'yield',
  'true',
  'false',
  'null',
  'self',
  'parent',
};

const Set<String> _cppKeywords = <String>{
  'alignas',
  'alignof',
  'and',
  'and_eq',
  'asm',
  'auto',
  'bitand',
  'bitor',
  'bool',
  'break',
  'case',
  'catch',
  'char',
  'char8_t',
  'char16_t',
  'char32_t',
  'class',
  'compl',
  'concept',
  'const',
  'consteval',
  'constexpr',
  'constinit',
  'const_cast',
  'continue',
  'co_await',
  'co_return',
  'co_yield',
  'decltype',
  'default',
  'delete',
  'do',
  'double',
  'dynamic_cast',
  'else',
  'enum',
  'explicit',
  'export',
  'extern',
  'false',
  'float',
  'for',
  'friend',
  'goto',
  'if',
  'inline',
  'int',
  'long',
  'mutable',
  'namespace',
  'new',
  'noexcept',
  'not',
  'not_eq',
  'nullptr',
  'operator',
  'or',
  'or_eq',
  'private',
  'protected',
  'public',
  'register',
  'reinterpret_cast',
  'requires',
  'return',
  'short',
  'signed',
  'sizeof',
  'static',
  'static_assert',
  'static_cast',
  'struct',
  'switch',
  'template',
  'this',
  'thread_local',
  'throw',
  'true',
  'try',
  'typedef',
  'typeid',
  'typename',
  'union',
  'unsigned',
  'using',
  'virtual',
  'void',
  'volatile',
  'wchar_t',
  'while',
  'xor',
  'xor_eq',
  'include',
  'define',
  'ifdef',
  'ifndef',
  'endif',
  'pragma',
  'undef',
  'std',
  'string',
  'vector',
  'map',
  'set',
  'cout',
  'cin',
  'cerr',
  'endl',
};

const Set<String> _csharpKeywords = <String>{
  'abstract',
  'as',
  'base',
  'bool',
  'break',
  'byte',
  'case',
  'catch',
  'char',
  'checked',
  'class',
  'const',
  'continue',
  'decimal',
  'default',
  'delegate',
  'do',
  'double',
  'else',
  'enum',
  'event',
  'explicit',
  'extern',
  'false',
  'finally',
  'fixed',
  'float',
  'for',
  'foreach',
  'get',
  'goto',
  'if',
  'implicit',
  'in',
  'init',
  'int',
  'interface',
  'internal',
  'is',
  'lock',
  'long',
  'namespace',
  'new',
  'null',
  'object',
  'operator',
  'out',
  'override',
  'params',
  'private',
  'protected',
  'public',
  'readonly',
  'record',
  'ref',
  'return',
  'sbyte',
  'sealed',
  'set',
  'short',
  'sizeof',
  'stackalloc',
  'static',
  'string',
  'struct',
  'switch',
  'this',
  'throw',
  'true',
  'try',
  'typeof',
  'uint',
  'ulong',
  'unchecked',
  'unsafe',
  'ushort',
  'using',
  'var',
  'virtual',
  'void',
  'volatile',
  'while',
  'async',
  'await',
};

const Set<String> _jsKeywords = <String>{
  'async',
  'await',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'debugger',
  'default',
  'delete',
  'do',
  'else',
  'export',
  'extends',
  'false',
  'finally',
  'for',
  'function',
  'if',
  'import',
  'in',
  'instanceof',
  'let',
  'new',
  'null',
  'of',
  'return',
  'static',
  'super',
  'switch',
  'this',
  'throw',
  'true',
  'try',
  'typeof',
  'undefined',
  'var',
  'void',
  'while',
  'with',
  'yield',
};

const Set<String> _dartKeywords = <String>{
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'covariant',
  'default',
  'deferred',
  'do',
  'dynamic',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'external',
  'factory',
  'false',
  'final',
  'finally',
  'for',
  'get',
  'hide',
  'if',
  'implements',
  'import',
  'in',
  'interface',
  'is',
  'late',
  'library',
  'mixin',
  'new',
  'null',
  'on',
  'operator',
  'part',
  'required',
  'rethrow',
  'return',
  'sealed',
  'set',
  'show',
  'static',
  'super',
  'switch',
  'sync',
  'this',
  'throw',
  'true',
  'try',
  'typedef',
  'var',
  'void',
  'when',
  'while',
  'with',
  'yield',
};

const Set<String> _dartTypes = <String>{
  'BigInt',
  'DateTime',
  'Duration',
  'Error',
  'Exception',
  'Future',
  'Function',
  'Iterable',
  'List',
  'Map',
  'Never',
  'Null',
  'Object',
  'Record',
  'RegExp',
  'Runes',
  'Set',
  'Stopwatch',
  'Stream',
  'String',
  'StringBuffer',
  'Symbol',
  'Type',
  'Uri',
  'bool',
  'double',
  'int',
  'num',
  'print',
};

const Set<String> _sqlKeywords = <String>{
  'add',
  'all',
  'alter',
  'and',
  'any',
  'as',
  'asc',
  'between',
  'by',
  'case',
  'check',
  'column',
  'constraint',
  'create',
  'cross',
  'database',
  'default',
  'delete',
  'desc',
  'distinct',
  'drop',
  'else',
  'end',
  'exists',
  'foreign',
  'from',
  'full',
  'group',
  'having',
  'ilike',
  'in',
  'index',
  'inner',
  'insert',
  'into',
  'is',
  'join',
  'key',
  'left',
  'like',
  'limit',
  'not',
  'null',
  'offset',
  'on',
  'or',
  'order',
  'outer',
  'primary',
  'references',
  'returning',
  'right',
  'select',
  'set',
  'table',
  'then',
  'top',
  'truncate',
  'union',
  'unique',
  'update',
  'values',
  'view',
  'when',
  'where',
  'with',
};

const Set<String> _sqlTypes = <String>{
  'array',
  'bigint',
  'bigserial',
  'bool',
  'boolean',
  'bytea',
  'char',
  'character',
  'date',
  'decimal',
  'double',
  'float',
  'int',
  'integer',
  'interval',
  'json',
  'jsonb',
  'money',
  'numeric',
  'real',
  'serial',
  'smallint',
  'text',
  'time',
  'timestamp',
  'uuid',
  'varchar',
};

const Set<String> _swiftKeywords = <String>{
  'actor',
  'any',
  'as',
  'associatedtype',
  'async',
  'await',
  'break',
  'case',
  'catch',
  'class',
  'continue',
  'convenience',
  'default',
  'defer',
  'deinit',
  'do',
  'dynamic',
  'else',
  'enum',
  'extension',
  'fallthrough',
  'false',
  'fileprivate',
  'final',
  'for',
  'func',
  'get',
  'guard',
  'if',
  'import',
  'in',
  'indirect',
  'infix',
  'init',
  'inout',
  'internal',
  'is',
  'isolated',
  'lazy',
  'let',
  'macro',
  'mutating',
  'nil',
  'nonisolated',
  'nonmutating',
  'open',
  'operator',
  'optional',
  'override',
  'package',
  'postfix',
  'precedencegroup',
  'prefix',
  'private',
  'protocol',
  'public',
  'repeat',
  'required',
  'rethrows',
  'return',
  'self',
  'set',
  'some',
  'static',
  'struct',
  'subscript',
  'super',
  'switch',
  'throw',
  'throws',
  'true',
  'try',
  'typealias',
  'unowned',
  'var',
  'weak',
  'where',
  'while',
};

const Set<String> _swiftTypes = <String>{
  'Any',
  'AnyObject',
  'Array',
  'Bool',
  'Character',
  'CGFloat',
  'Data',
  'Date',
  'Dictionary',
  'Double',
  'Error',
  'Float',
  'Int',
  'Int8',
  'Int16',
  'Int32',
  'Int64',
  'Never',
  'Optional',
  'Result',
  'Set',
  'String',
  'UInt',
  'UInt8',
  'UInt16',
  'UInt32',
  'UInt64',
  'URL',
  'Void',
  'print',
};

const Set<String> _kotlinKeywords = <String>{
  'as',
  'break',
  'class',
  'continue',
  'do',
  'else',
  'false',
  'for',
  'fun',
  'if',
  'in',
  'interface',
  'is',
  'null',
  'object',
  'package',
  'return',
  'super',
  'this',
  'throw',
  'true',
  'try',
  'typealias',
  'typeof',
  'val',
  'var',
  'when',
  'while',
  'by',
  'catch',
  'constructor',
  'delegate',
  'dynamic',
  'field',
  'file',
  'finally',
  'get',
  'import',
  'init',
  'param',
  'property',
  'receiver',
  'set',
  'setparam',
  'where',
  'actual',
  'abstract',
  'annotation',
  'companion',
  'const',
  'crossinline',
  'data',
  'enum',
  'expect',
  'external',
  'final',
  'infix',
  'inline',
  'inner',
  'internal',
  'lateinit',
  'noinline',
  'open',
  'operator',
  'out',
  'override',
  'private',
  'protected',
  'public',
  'reified',
  'sealed',
  'suspend',
  'tailrec',
  'vararg',
};

const Set<String> _kotlinTypes = <String>{
  'Int',
  'Long',
  'Short',
  'Byte',
  'Float',
  'Double',
  'Boolean',
  'Char',
  'String',
  'Any',
  'Unit',
  'Nothing',
  'Array',
  'List',
  'MutableList',
  'Set',
  'MutableSet',
  'Map',
  'MutableMap',
  'Pair',
  'Triple',
  'Sequence',
  'Iterable',
  'Collection',
  'Exception',
  'Throwable',
  'println',
  'print',
  'readLine',
};

const Set<String> _bashKeywords = <String>{
  'if',
  'then',
  'else',
  'elif',
  'fi',
  'case',
  'esac',
  'for',
  'select',
  'while',
  'until',
  'do',
  'done',
  'function',
  'in',
  'time',
  'coproc',
  'return',
  'break',
  'continue',
  'exit',
  'export',
  'local',
  'readonly',
  'declare',
  'typeset',
  'unset',
  'shift',
  'source',
  'alias',
  'unalias',
  'eval',
  'exec',
  'trap',
  'wait',
  'read',
  'echo',
  'printf',
  'test',
  'true',
  'false',
  'cd',
  'pwd',
  'ls',
  'cat',
  'grep',
  'sed',
  'awk',
  'find',
  'sort',
  'uniq',
  'head',
  'tail',
  'cut',
  'tr',
  'wc',
  'xargs',
  'curl',
  'wget',
  'ps',
  'kill',
  'top',
  'df',
  'du',
  'free',
  'ping',
  'ssh',
  'scp',
  'rsync',
  'zip',
  'unzip',
  'tar',
  'chmod',
  'chown',
  'mkdir',
  'rmdir',
  'rm',
  'cp',
  'mv',
  'touch',
  'ln',
  'sudo',
  'bash',
  'sh',
};

const Set<String> _cssKeywords = <String>{
  'color',
  'background',
  'border',
  'margin',
  'padding',
  'font',
  'text',
  'align',
  'display',
  'position',
  'width',
  'height',
  'top',
  'right',
  'bottom',
  'left',
  'flex',
  'grid',
  'gap',
  'content',
  'overflow',
  'opacity',
  'transition',
  'transform',
  'animation',
  'cursor',
  'outline',
  'radius',
  'shadow',
  'size',
  'family',
  'weight',
  'style',
  'decoration',
  'direction',
  'spacing',
  'wrap',
  'items',
  'self',
  'center',
  'none',
  'block',
  'inline',
  'absolute',
  'relative',
  'fixed',
  'sticky',
  'hidden',
  'visible',
  'solid',
  'dashed',
  'dotted',
  'red',
  'white',
  'black',
  'blue',
  'green',
  'yellow',
  'gray',
  'transparent',
  'auto',
  'important',
  'media',
  'import',
  'keyframes',
  'root',
  'hover',
  'focus',
  'active',
  'before',
  'after',
};

const Set<String> _cKeywords = <String>{
  'auto',
  'break',
  'case',
  'char',
  'const',
  'continue',
  'default',
  'do',
  'double',
  'else',
  'enum',
  'extern',
  'float',
  'for',
  'goto',
  'if',
  'inline',
  'int',
  'long',
  'register',
  'restrict',
  'return',
  'short',
  'signed',
  'sizeof',
  'static',
  'struct',
  'switch',
  'typedef',
  'union',
  'unsigned',
  'void',
  'volatile',
  'while',
  '_Bool',
  '_Complex',
  '_Imaginary',
  'bool',
  'true',
  'false',
  'NULL',
};

const Set<String> _goKeywords = <String>{
  'break',
  'default',
  'func',
  'interface',
  'select',
  'case',
  'defer',
  'go',
  'map',
  'struct',
  'chan',
  'else',
  'goto',
  'package',
  'switch',
  'const',
  'fallthrough',
  'if',
  'range',
  'type',
  'continue',
  'for',
  'import',
  'return',
  'var',
  'true',
  'false',
  'nil',
  'iota',
};

const Set<String> _goTypes = <String>{
  'bool',
  'byte',
  'complex64',
  'complex128',
  'error',
  'float32',
  'float64',
  'int',
  'int8',
  'int16',
  'int32',
  'int64',
  'rune',
  'string',
  'uint',
  'uint8',
  'uint16',
  'uint32',
  'uint64',
  'uintptr',
  'any',
  'comparable',
  'append',
  'cap',
  'close',
  'complex',
  'copy',
  'delete',
  'imag',
  'len',
  'make',
  'new',
  'panic',
  'print',
  'println',
  'real',
  'recover',
};

const Set<String> _rustKeywords = <String>{
  'as',
  'async',
  'await',
  'break',
  'const',
  'continue',
  'crate',
  'dyn',
  'else',
  'enum',
  'extern',
  'false',
  'fn',
  'for',
  'if',
  'impl',
  'in',
  'let',
  'loop',
  'match',
  'mod',
  'move',
  'mut',
  'pub',
  'ref',
  'return',
  'self',
  'Self',
  'static',
  'struct',
  'super',
  'trait',
  'true',
  'type',
  'unsafe',
  'use',
  'where',
  'while',
  'abstract',
  'become',
  'box',
  'do',
  'final',
  'macro',
  'override',
  'priv',
  'typeof',
  'unsized',
  'virtual',
  'yield',
  'try',
  'union',
};

const Set<String> _rustTypes = <String>{
  'bool',
  'char',
  'str',
  'String',
  'i8',
  'i16',
  'i32',
  'i64',
  'i128',
  'isize',
  'u8',
  'u16',
  'u32',
  'u64',
  'u128',
  'usize',
  'f32',
  'f64',
  'Vec',
  'Option',
  'Result',
  'Box',
  'Rc',
  'Arc',
  'HashMap',
  'HashSet',
  'BTreeMap',
  'VecDeque',
  'Some',
  'None',
  'Ok',
  'Err',
};

const Set<String> _builtinTypes = <String>{
  'String',
  'Integer',
  'Long',
  'Double',
  'Float',
  'Boolean',
  'Character',
  'Object',
  'Arrays',
  'Math',
  'System',
  'List',
  'ArrayList',
  'HashMap',
  'Map',
  'Set',
  'HashSet',
  'Exception',
  'RuntimeException',
  'Thread',
  'StringBuilder',
  'Optional',
  'Stream',
  'Iterator',
  'Override',
  'print',
  'len',
  'range',
  'str',
  'int',
  'float',
  'bool',
  'dict',
  'tuple',
  'list',
  'set',
  'input',
  'open',
  'type',
  'None',
  'True',
  'False',
};

const Set<String> _erlangKeywords = <String>{
  'after',
  'and',
  'andalso',
  'band',
  'begin',
  'bnot',
  'bor',
  'bsl',
  'bsr',
  'bxor',
  'case',
  'catch',
  'div',
  'else',
  'end',
  'fun',
  'if',
  'let',
  'maybe',
  'not',
  'of',
  'or',
  'orelse',
  'receive',
  'rem',
  'try',
  'when',
  'xor',
  'true',
  'false',
  'spec',
  'type',
  'callback',
  'opaque',
  'module',
  'export',
  'import',
  'record',
  'define',
  'include',
  'include_lib',
  'ifdef',
  'ifndef',
  'endif',
  'undef',
  'behaviour',
};
const Set<String> _erlangTypes = <String>{
  'any',
  'atom',
  'binary',
  'bitstring',
  'boolean',
  'byte',
  'char',
  'float',
  'fun',
  'iodata',
  'iolist',
  'integer',
  'list',
  'map',
  'maybe_improper_list',
  'mfa',
  'module',
  'neg_integer',
  'nil',
  'no_return',
  'node',
  'non_neg_integer',
  'none',
  'nonempty_binary',
  'nonempty_list',
  'nonempty_maybe_improper_list',
  'nonempty_string',
  'number',
  'pid',
  'port',
  'pos_integer',
  'reference',
  'string',
  'term',
  'timeout',
  'tuple',
};

const Set<String> _rubyKeywords = <String>{
  'BEGIN',
  'END',
  '__ENCODING__',
  '__FILE__',
  '__LINE__',
  'alias',
  'and',
  'begin',
  'break',
  'case',
  'class',
  'def',
  'do',
  'else',
  'elsif',
  'end',
  'ensure',
  'false',
  'for',
  'if',
  'in',
  'module',
  'next',
  'nil',
  'not',
  'or',
  'redo',
  'rescue',
  'retry',
  'return',
  'self',
  'super',
  'then',
  'true',
  'undef',
  'unless',
  'until',
  'when',
  'while',
  'yield',
  'require',
  'require_relative',
  'include',
  'extend',
  'prepend',
  'attr_accessor',
  'attr_reader',
  'attr_writer',
  'raise',
  'puts',
  'print',
};

const Set<String> _rubyTypes = <String>{
  'Array',
  'BasicObject',
  'Class',
  'Comparable',
  'Complex',
  'Data',
  'Dir',
  'ENV',
  'Encoding',
  'Enumerable',
  'Enumerator',
  'Exception',
  'Fiber',
  'File',
  'Float',
  'Hash',
  'Integer',
  'IO',
  'Kernel',
  'Marshal',
  'Math',
  'Method',
  'Module',
  'Numeric',
  'Object',
  'ObjectSpace',
  'Proc',
  'Process',
  'Ractor',
  'Random',
  'Range',
  'Rational',
  'Regexp',
  'String',
  'Struct',
  'Symbol',
  'Thread',
  'Time',
  'TracePoint',
  'JSON',
  'YAML',
  'URI',
  'Net',
  'OpenSSL',
  'Pathname',
  'Set',
};

const Set<String> _justKeywords = <String>{
  'alias',
  'assert',
  'break',
  'continue',
  'else',
  'export',
  'false',
  'for',
  'if',
  'import',
  'include',
  'mod',
  'return',
  'set',
  'shell',
  'true',
  'unexport',
  'unset',
};

_LangRules _rulesFor(String language) => switch (language) {
  'java' => const _LangRules(keywords: _javaKeywords, types: _builtinTypes),
  'python' => const _LangRules(
    keywords: _pythonKeywords,
    types: _builtinTypes,
    hashComments: true,
    slashComments: false,
  ),
  'php' => const _LangRules(
    keywords: _phpKeywords,
    types: _builtinTypes,
    hashComments: true,
    dollarVariables: true,
    caseInsensitive: true,
  ),
  'cpp' => const _LangRules(
    keywords: _cppKeywords,
    types: _builtinTypes,
    preprocessor: true,
  ),
  'c' => const _LangRules(
    keywords: _cKeywords,
    types: _builtinTypes,
    preprocessor: true,
  ),
  'go' => const _LangRules(keywords: _goKeywords, types: _goTypes),
  'rust' => const _LangRules(keywords: _rustKeywords, types: _rustTypes),
  'csharp' => const _LangRules(keywords: _csharpKeywords, types: _builtinTypes),
  'javascript' => const _LangRules(keywords: _jsKeywords, types: _builtinTypes),
  'css' => const _LangRules(keywords: _cssKeywords, types: _builtinTypes),
  'kotlin' => const _LangRules(keywords: _kotlinKeywords, types: _kotlinTypes),
  'swift' => const _LangRules(keywords: _swiftKeywords, types: _swiftTypes),
  'dart' => const _LangRules(keywords: _dartKeywords, types: _dartTypes),
  'ruby' => const _LangRules(
    keywords: _rubyKeywords,
    types: _rubyTypes,
    hashComments: true,
    slashComments: false,
    dollarVariables: true,
  ),
  'erlang' => const _LangRules(
    keywords: _erlangKeywords,
    types: _erlangTypes,
    slashComments: false,
    percentComments: true,
  ),
  'just' => const _LangRules(
    keywords: _justKeywords,
    hashComments: true,
    slashComments: false,
  ),
  'sql' => const _LangRules(
    keywords: _sqlKeywords,
    types: _sqlTypes,
    dashComments: true,
    caseInsensitive: true,
  ),
  'bash' => const _LangRules(
    keywords: _bashKeywords,
    hashComments: true,
    slashComments: false,
    dollarVariables: true,
  ),
  _ => const _LangRules(),
};

final RegExp _decimalNumber = RegExp(
  r'^(?:0[xX][0-9a-fA-F_]+|0[bB][01_]+|0[oO][0-7_]+|[0-9][0-9_]*(?:\.[0-9_]+)?(?:[eE][+-]?[0-9_]+)?)[uUlLfFdD]*',
);
final RegExp _identifier = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*');

List<HandbookToken> _scan(String code, _LangRules rules, String language) {
  final tokens = <HandbookToken>[];
  final plain = StringBuffer();

  void flushPlain() {
    if (plain.isEmpty) return;
    _append(tokens, plain.toString(), HandbookTokenKind.plain);
    plain.clear();
  }

  void add(String text, HandbookTokenKind kind) {
    flushPlain();
    _append(tokens, text, kind);
  }

  var i = 0;
  final length = code.length;
  while (i < length) {
    final char = code[i];

    // 行注释 / 块注释。
    if (rules.slashComments && char == '/' && i + 1 < length) {
      final next = code[i + 1];
      if (next == '/') {
        final end = _lineEnd(code, i);
        add(code.substring(i, end), HandbookTokenKind.comment);
        i = end;
        continue;
      }
      if (next == '*') {
        final close = code.indexOf('*/', i + 2);
        final end = close < 0 ? length : close + 2;
        add(code.substring(i, end), HandbookTokenKind.comment);
        i = end;
        continue;
      }
    }
    if (rules.dashComments &&
        char == '-' &&
        i + 1 < length &&
        code[i + 1] == '-') {
      final end = _lineEnd(code, i);
      add(code.substring(i, end), HandbookTokenKind.comment);
      i = end;
      continue;
    }
    if (rules.hashComments && char == '#') {
      final end = _lineEnd(code, i);
      add(code.substring(i, end), HandbookTokenKind.comment);
      i = end;
      continue;
    }
    if (rules.percentComments && char == '%') {
      final end = _lineEnd(code, i);
      add(code.substring(i, end), HandbookTokenKind.comment);
      i = end;
      continue;
    }
    if (rules.preprocessor && char == '#') {
      final end = _lineEnd(code, i);
      add(code.substring(i, end), HandbookTokenKind.keyword);
      i = end;
      continue;
    }

    // PHP 开始 / 结束标记（只吃标记本身，不要把整段代码都吞掉）。
    if (language == 'php') {
      final lower = code
          .substring(i, i + 5 < length ? i + 5 : length)
          .toLowerCase();
      if (lower.startsWith('<?php')) {
        add(code.substring(i, i + 5), HandbookTokenKind.keyword);
        i += 5;
        continue;
      }
      if (code.startsWith('<?=', i)) {
        add('<?=', HandbookTokenKind.keyword);
        i += 3;
        continue;
      }
      if (code.startsWith('?>', i)) {
        add('?>', HandbookTokenKind.keyword);
        i += 2;
        continue;
      }
    }

    // Rust 生命周期标记（如 'a、'static），与字符字面量区分开。
    if (language == 'rust' &&
        char == "'" &&
        i + 1 < length &&
        _isIdentifierStart(code[i + 1]) &&
        !(i + 2 < length && code[i + 2] == "'")) {
      final match = _identifier.firstMatch(code.substring(i + 1));
      if (match != null) {
        final end = i + 1 + match.end;
        add(code.substring(i, end), HandbookTokenKind.type);
        i = end;
        continue;
      }
    }

    // 字符串（支持三引号与反斜杠转义）。
    if (char == '"' || char == "'" || char == '`') {
      final triple = '$char$char$char';
      final isTriple = code.startsWith(triple, i);
      final delimiter = isTriple ? triple : char;
      var j = i + delimiter.length;
      while (j < length) {
        if (!isTriple && code[j] == '\n') break;
        if (code[j] == '\\' && j + 1 < length) {
          j += 2;
          continue;
        }
        if (code.startsWith(delimiter, j)) {
          j += delimiter.length;
          break;
        }
        j++;
      }
      add(code.substring(i, j), HandbookTokenKind.string);
      i = j;
      continue;
    }

    // 注解 / 装饰器：@Override、@staticmethod。
    if (char == '@' && i + 1 < length) {
      final match = _identifier.firstMatch(code.substring(i + 1));
      if (match != null) {
        final end = i + 1 + match.end;
        add(code.substring(i, end), HandbookTokenKind.type);
        i = end;
        continue;
      }
    }

    // PHP 变量：$name。
    if (rules.dollarVariables && char == r'$' && i + 1 < length) {
      final match = _identifier.firstMatch(code.substring(i + 1));
      if (match != null) {
        final end = i + 1 + match.end;
        add(code.substring(i, end), HandbookTokenKind.type);
        i = end;
        continue;
      }
    }

    // 数字：0x1F、3.14f、1_000 等。
    if (_isDigit(char)) {
      final match = _decimalNumber.firstMatch(code.substring(i));
      if (match != null) {
        final text = match.group(0)!;
        add(text, HandbookTokenKind.number);
        i += text.length;
        continue;
      }
    }

    // 标识符 / 关键字 / 类型。
    if (_isIdentifierStart(char)) {
      final match = _identifier.firstMatch(code.substring(i));
      if (match == null) {
        // 单独的 $（如 Ruby 的 $1、$/ 或 Bash 里非变量名的 $）不构成标识符。
        plain.write(char);
        i++;
        continue;
      }
      final text = match.group(0)!;
      final probe = rules.caseInsensitive ? text.toLowerCase() : text;
      if (_containsKeyword(rules.keywords, probe, rules.caseInsensitive)) {
        add(text, HandbookTokenKind.keyword);
      } else if (rules.types.contains(text) || _looksLikeTypeName(text)) {
        add(text, HandbookTokenKind.type);
      } else {
        plain.write(text);
      }
      i += text.length;
      continue;
    }

    plain.write(char);
    i++;
  }
  flushPlain();
  return tokens;
}

bool _containsKeyword(Set<String> set, String probe, bool caseInsensitive) {
  if (!caseInsensitive) return set.contains(probe);
  for (final keyword in set) {
    if (keyword.toLowerCase() == probe) return true;
  }
  return false;
}

bool _looksLikeTypeName(String text) {
  if (text.isEmpty) return false;
  final first = text.codeUnitAt(0);
  if (first < 65 || first > 90) return false;
  // 全大写常量（如 MAX_SIZE）不当作类型。
  return text.length > 1 &&
      text.substring(1) != text.substring(1).toUpperCase();
}

bool _isDigit(String char) {
  final code = char.codeUnitAt(0);
  return code >= 48 && code <= 57;
}

bool _isIdentifierStart(String char) {
  final code = char.codeUnitAt(0);
  return (code >= 65 && code <= 90) ||
      (code >= 97 && code <= 122) ||
      code == 95 ||
      code == 36;
}

int _lineEnd(String code, int start) {
  final index = code.indexOf('\n', start);
  return index < 0 ? code.length : index;
}

void _append(List<HandbookToken> tokens, String text, HandbookTokenKind kind) {
  if (text.isEmpty) return;
  if (tokens.isNotEmpty && tokens.last.kind == kind) {
    final previous = tokens.removeLast();
    tokens.add(HandbookToken(previous.text + text, kind));
  } else {
    tokens.add(HandbookToken(text, kind));
  }
}

List<HandbookToken> _highlightMarkup(String code) {
  final tokens = <HandbookToken>[];
  final plain = StringBuffer();

  void flushPlain() {
    if (plain.isEmpty) return;
    _append(tokens, plain.toString(), HandbookTokenKind.plain);
    plain.clear();
  }

  void add(String text, HandbookTokenKind kind) {
    flushPlain();
    _append(tokens, text, kind);
  }

  var i = 0;
  final length = code.length;
  while (i < length) {
    if (code.startsWith('<!--', i)) {
      final close = code.indexOf('-->', i + 4);
      final end = close < 0 ? length : close + 3;
      add(code.substring(i, end), HandbookTokenKind.comment);
      i = end;
      continue;
    }
    if (code[i] == '<') {
      var j = i + 1;
      if (j < length && (code[j] == '/' || code[j] == '!' || code[j] == '?')) {
        j++;
      }
      final nameMatch = _identifier.firstMatch(code.substring(j));
      if (nameMatch == null) {
        plain.write('<');
        i++;
        continue;
      }
      final name = nameMatch.group(0)!;
      add('<${code.substring(i + 1, j)}$name', HandbookTokenKind.keyword);
      j += name.length;
      // 标签属性直到 '>'。
      while (j < length && code[j] != '>') {
        final char = code[j];
        if (char == '"' || char == "'") {
          final quote = char;
          var k = j + 1;
          while (k < length && code[k] != quote) {
            k++;
          }
          if (k < length) k++;
          add(code.substring(j, k), HandbookTokenKind.string);
          j = k;
          continue;
        }
        if (_isIdentifierStart(char) && char != r'$') {
          final attr = _identifier.firstMatch(code.substring(j))!;
          final text = attr.group(0)!;
          add(text, HandbookTokenKind.type);
          j += text.length;
          continue;
        }
        plain.write(char);
        j++;
      }
      if (j < length) {
        add('>', HandbookTokenKind.keyword);
        j++;
      }
      i = j;
      continue;
    }
    plain.write(code[i]);
    i++;
  }
  flushPlain();
  return tokens;
}
