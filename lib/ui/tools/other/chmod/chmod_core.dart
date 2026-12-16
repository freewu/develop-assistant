// chmod 权限位工具纯逻辑层。
// 位值: 读 4 / 写 2 / 执行 1；特殊位: setuid 4 / setgid 2 / sticky 1。

class ChmodPerm {
  const ChmodPerm({
    this.special = 0,
    this.user = 7,
    this.group = 5,
    this.other = 5,
  });

  final int special;
  final int user;
  final int group;
  final int other;

  ChmodPerm copyWith({int? special, int? user, int? group, int? other}) =>
      ChmodPerm(
        special: special ?? this.special,
        user: user ?? this.user,
        group: group ?? this.group,
        other: other ?? this.other,
      );
}

const _octToChars = <int, String>{
  0: '---',
  1: '--x',
  2: '-w-',
  3: '-wx',
  4: 'r--',
  5: 'r-x',
  6: 'rw-',
  7: 'rwx',
};

String bitsToChars(int bits) => _octToChars[bits & 7] ?? '---';

int _digit(int bits) => bits & 7;

/// 按 special 渲染 9 位 ls 符号（-rwsr-xr-x 之类）。
String lsSymbol(ChmodPerm p) {
  final arr =
      (bitsToChars(_digit(p.user)) +
              bitsToChars(_digit(p.group)) +
              bitsToChars(_digit(p.other)))
          .split('');
  if (p.special & 4 != 0) arr[2] = p.user & 1 != 0 ? 's' : 'S';
  if (p.special & 2 != 0) arr[5] = p.group & 1 != 0 ? 's' : 'S';
  if (p.special & 1 != 0) arr[8] = p.other & 1 != 0 ? 't' : 'T';
  return arr.join();
}

/// 数字 chmod 值：3 位（如 755）/ 有特殊位则 4 位（如 4755）。
String modeDigits(ChmodPerm p) {
  final base = '${_digit(p.user)}${_digit(p.group)}${_digit(p.other)}';
  return p.special == 0 ? base : '${_digit(p.special)}$base';
}

/// 符号写法命令参数：u=rwx,g=rx,o=rx[,u+s][,g+s][,o+t]。
String symbolicMode(ChmodPerm p) {
  final parts = <String>[
    'u=${bitsToChars(_digit(p.user)).replaceAll('-', '')}',
    'g=${bitsToChars(_digit(p.group)).replaceAll('-', '')}',
    'o=${bitsToChars(_digit(p.other)).replaceAll('-', '')}',
  ];
  if (p.special & 4 != 0) parts.add('u+s');
  if (p.special & 2 != 0) parts.add('g+s');
  if (p.special & 1 != 0) parts.add('o+t');
  return parts.join(',');
}

String chmodCommand(ChmodPerm p, String filename) =>
    'chmod ${modeDigits(p)} ${filename.trim().isEmpty ? 'file' : filename}';

String symbolicCommand(ChmodPerm p, String filename) =>
    'chmod ${symbolicMode(p)} ${filename.trim().isEmpty ? 'file' : filename}';

class ChmodMeaning {
  const ChmodMeaning({
    required this.target,
    required this.bits,
    required this.chars,
    required this.read,
    required this.write,
    required this.exec,
    required this.special,
  });

  /// user / group / other
  final String target;
  final int bits;
  final String chars;
  final bool read;
  final bool write;
  final bool exec;

  /// '' / setuid / setgid / sticky
  final String special;
}

List<ChmodMeaning> describeChmod(ChmodPerm p) {
  final rows = <(String, int)>[
    ('user', _digit(p.user)),
    ('group', _digit(p.group)),
    ('other', _digit(p.other)),
  ];
  return [
    for (var i = 0; i < rows.length; i++)
      ChmodMeaning(
        target: rows[i].$1,
        bits: rows[i].$2,
        chars: bitsToChars(rows[i].$2),
        read: rows[i].$2 & 4 != 0,
        write: rows[i].$2 & 2 != 0,
        exec: rows[i].$2 & 1 != 0,
        special: i == 0 && p.special & 4 != 0
            ? 'setuid'
            : i == 1 && p.special & 2 != 0
            ? 'setgid'
            : i == 2 && p.special & 1 != 0
            ? 'sticky'
            : '',
      ),
  ];
}

class ParsedChmod {
  const ParsedChmod(this.perm, this.typeChar);
  final ChmodPerm perm;
  final String typeChar;
}

class ChmodParseException implements Exception {
  const ChmodParseException(this.code, [this.token = '']);
  final String code;
  final String token;
}

/// 数字（755/4755/0777）或 ls 符号（-rwxr-xr-x）或 chmod 命令均可解读。
ParsedChmod parseChmod(String input) {
  var s = input.trim();
  if (s.isEmpty) throw const ChmodParseException('empty');
  s = s.replaceFirst(RegExp(r'^chmod\s+', caseSensitive: false), '');
  final token = s.split(RegExp(r'\s+')).first;
  final lsMatch = RegExp(r'^([-dlbcps])?([rwxXsStT-]{9})$').firstMatch(token);
  if (lsMatch != null) {
    final bits9 = lsMatch.group(2)!;
    String groupCh(int i) => bits9.substring(3 * i, 3 * i + 3);
    final userStr = groupCh(0);
    final groupStr = groupCh(1);
    final otherStr = groupCh(2);
    int calc(String str, String specialChar) =>
        (str[0] == 'r' ? 4 : 0) |
        (str[1] == 'w' ? 2 : 0) |
        (str[2] == 'x' || str[2] == specialChar ? 1 : 0);
    final u = calc(userStr, 's');
    final g = calc(groupStr, 's');
    final o = calc(otherStr, 't');
    var special = 0;
    if (userStr[2] == 's' || userStr[2] == 'S') special |= 4;
    if (groupStr[2] == 's' || groupStr[2] == 'S') special |= 2;
    if (otherStr[2] == 't' || otherStr[2] == 'T') special |= 1;
    return ParsedChmod(
      ChmodPerm(special: special, user: u, group: g, other: o),
      lsMatch.group(1) ?? '-',
    );
  }
  if (RegExp(r'^[0-7]{3,4}$').hasMatch(token)) {
    final digits = token.padLeft(4, '0');
    return ParsedChmod(
      ChmodPerm(
        special: int.parse(digits[0]),
        user: int.parse(digits[1]),
        group: int.parse(digits[2]),
        other: int.parse(digits[3]),
      ),
      '-',
    );
  }
  throw ChmodParseException('invalid', token);
}
