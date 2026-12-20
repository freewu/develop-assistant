/// Umask 与文件权限计算：umask ↔ 默认权限换算、八进制 ↔ rwx 符号互转。
class UmaskPerms {
  const UmaskPerms({
    required this.umask,
    required this.fileMode,
    required this.dirMode,
    required this.removed,
  });

  final int umask;
  final int fileMode;
  final int dirMode;
  final int removed;
}

/// 解析 umask 文本（022 / 27 / 0777），非法返回 null。
int? parseUmask(String text) {
  final s = text.trim();
  if (!RegExp(r'^0?[0-7]{2,3}$').hasMatch(s)) return null;
  final v = int.tryParse(s, radix: 8);
  if (v == null || v < 0 || v > 0x1ff) return null;
  return v;
}

/// 八进制权限串（含特殊位，如 4755 / 644）。
String octalOf(int mode) =>
    (mode & 0xfff).toRadixString(8).padLeft(3, '0');

/// rwx 符号权限（9 位，含 setuid/setgid/sticky 的 s/S/t/T）。
String symbolicOf(int mode) {
  final special = (mode >> 9) & 7;
  String one(int bits, bool specialBit, String setCh) {
    var out = bits & 4 != 0 ? 'r' : '-';
    out += bits & 2 != 0 ? 'w' : '-';
    if (specialBit) {
      out += bits & 1 != 0 ? setCh : setCh.toUpperCase();
    } else {
      out += bits & 1 != 0 ? 'x' : '-';
    }
    return out;
  }

  return one((mode >> 6) & 7, special & 4 != 0, 's') +
      one((mode >> 3) & 7, special & 2 != 0, 's') +
      one(mode & 7, special & 1 != 0, 't');
}

/// umask → 新建文件（666 − umask）与新建目录（777 − umask）默认权限。
UmaskPerms umaskPerms(int umask) {
  final u = umask & 0x1ff;
  return UmaskPerms(
    umask: u,
    fileMode: 0x1b6 & ~u,
    dirMode: 0x1ff & ~u,
    removed: u,
  );
}

/// chmod 符号写法（如 u=rw,g=r,o=r,u+s）。
String symbolicSpec(int mode) {
  final special = (mode >> 9) & 7;
  final targets = <(String, int, bool, String)>[
    ('u', (mode >> 6) & 7, special & 4 != 0, 'u+s'),
    ('g', (mode >> 3) & 7, special & 2 != 0, 'g+s'),
    ('o', mode & 7, special & 1 != 0, '+t'),
  ];
  final parts = <String>[];
  for (final (name, bits, set, ch) in targets) {
    final chars =
        '${bits & 4 != 0 ? 'r' : ''}${bits & 2 != 0 ? 'w' : ''}${bits & 1 != 0 ? 'x' : ''}';
    parts.add('$name=$chars');
    if (set) parts.add(ch);
  }
  return parts.join(',');
}

/// 生成两条 chmod 命令（数字 / 符号）。
({String octal, String symbolic}) chmodCommands(
  int mode, [
  String target = '<文件或目录>',
]) => (
  octal: 'chmod ${octalOf(mode)} $target',
  symbolic: 'chmod ${symbolicSpec(mode)} $target',
);

class UmaskPermRow {
  const UmaskPermRow(this.octal, this.symbolic, this.usage, this.note);
  final String octal;
  final String symbolic;
  final String usage;
  final String note;
}

/// 常见权限对照表。
const List<UmaskPermRow> kUmaskPermTable = <UmaskPermRow>[
  UmaskPermRow('600', 'rw-------', '私钥、密码文件', '仅所有者可读写'),
  UmaskPermRow('640', 'rw-r-----', '应用配置文件', '组内可读，其他用户无权限'),
  UmaskPermRow('644', 'rw-r--r--', '普通文件、网页资源', '所有用户可读，仅所有者可写'),
  UmaskPermRow('660', 'rw-rw----', '组内共享文件', '所有者与同组可读写，其他用户无权限'),
  UmaskPermRow('664', 'rw-rw-r--', '协作目录内的文件', '同组可写，其他用户只读'),
  UmaskPermRow('666', 'rw-rw-rw-', '共享可写文件', '所有用户可读写 (慎用)'),
  UmaskPermRow('700', 'rwx------', '私有目录、~/.ssh', '仅所有者可访问'),
  UmaskPermRow('750', 'rwxr-x---', '网站根目录、应用目录', '组内可进入，其他用户无权限'),
  UmaskPermRow('755', 'rwxr-xr-x', '公共目录、可执行文件', '所有用户可读可执行，仅所有者可写'),
  UmaskPermRow('775', 'rwxrwxr-x', '协作目录', '同组可读写执行，其他用户只读执行'),
  UmaskPermRow('777', 'rwxrwxrwx', '临时目录、完全开放', '所有用户完全权限 (生产环境禁用)'),
  UmaskPermRow('1777', 'rwxrwxrwt', '共享临时目录 (如 /tmp)', '含 sticky 位，仅所有者可删除自己的文件'),
];
