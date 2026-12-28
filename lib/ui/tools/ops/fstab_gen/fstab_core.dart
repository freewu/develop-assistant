// Fstab 生成与校验：编辑 /etc/fstab 条目，校验常见组合并生成可粘贴的 fstab 与验证命令。
enum FstabFsType { ext4, xfs, btrfs, swap, nfs4, nfs, cifs, tmpfs, vfat, none }

extension FstabFsTypeName on FstabFsType {
  String get value => name;
}

FstabFsType _fsTypeFrom(String v) => FstabFsType.values.firstWhere(
  (e) => e.name == v,
  orElse: () => FstabFsType.ext4,
);

class FstabEntry {
  FstabEntry({
    required this.spec,
    required this.mountPoint,
    required this.fsType,
    required this.options,
    this.dump = 0,
    this.pass = 2,
  });

  String spec;
  String mountPoint;
  FstabFsType fsType;
  String options;
  int dump;
  int pass;

  FstabEntry copy() => FstabEntry(
    spec: spec,
    mountPoint: mountPoint,
    fsType: fsType,
    options: options,
    dump: dump,
    pass: pass,
  );
}

enum FstabIssueLevel { error, warning }

class FstabIssue {
  const FstabIssue(this.level, this.index, this.message);
  final FstabIssueLevel level;
  final int index;
  final String message;
}

class FstabPreset {
  const FstabPreset(this.key, this.label, this.entries);
  final String key;
  final String label;
  final List<FstabEntry> entries;
}

const List<FstabFsType> kFstabFsTypes = FstabFsType.values;

final FstabEntry kDefaultFstabEntry = FstabEntry(
  spec: '',
  mountPoint: '',
  fsType: FstabFsType.ext4,
  options: 'defaults',
  dump: 0,
  pass: 2,
);

final List<FstabPreset> kFstabPresets = <FstabPreset>[
  FstabPreset('system', '系统盘（ext4）', <FstabEntry>[
    FstabEntry(
      spec: 'UUID=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx',
      mountPoint: '/',
      fsType: FstabFsType.ext4,
      options: 'defaults',
      dump: 0,
      pass: 1,
    ),
    FstabEntry(
      spec: 'UUID=yyyyyyyy-yyyy-yyyy-yyyy-yyyyyyyyyyyy',
      mountPoint: '/boot',
      fsType: FstabFsType.ext4,
      options: 'defaults',
      dump: 0,
      pass: 2,
    ),
    FstabEntry(
      spec: 'UUID=zzzzzzzz-zzzz-zzzz-zzzz-zzzzzzzzzzzz',
      mountPoint: 'none',
      fsType: FstabFsType.swap,
      options: 'sw',
      dump: 0,
      pass: 0,
    ),
  ]),
  FstabPreset('data', '数据盘（ext4）', <FstabEntry>[
    FstabEntry(
      spec: 'UUID=11111111-1111-1111-1111-111111111111',
      mountPoint: '/data',
      fsType: FstabFsType.ext4,
      options: 'defaults,noatime',
      dump: 0,
      pass: 2,
    ),
  ]),
  FstabPreset('nfs', 'NFS 挂载', <FstabEntry>[
    FstabEntry(
      spec: '192.168.1.10:/export/data',
      mountPoint: '/mnt/data',
      fsType: FstabFsType.nfs4,
      options: 'defaults,_netdev',
      dump: 0,
      pass: 0,
    ),
  ]),
  FstabPreset('tmpfs', 'tmpfs', <FstabEntry>[
    FstabEntry(
      spec: 'tmpfs',
      mountPoint: '/tmp',
      fsType: FstabFsType.tmpfs,
      options: 'defaults,size=4G',
      dump: 0,
      pass: 0,
    ),
  ]),
  FstabPreset('bind', 'bind 挂载', <FstabEntry>[
    FstabEntry(
      spec: '/data/app',
      mountPoint: '/var/www/app',
      fsType: FstabFsType.none,
      options: 'bind,ro',
      dump: 0,
      pass: 0,
    ),
  ]),
];

List<FstabEntry> fstabPresetEntries(String key) {
  for (final p in kFstabPresets) {
    if (p.key == key) return p.entries.map((e) => e.copy()).toList();
  }
  return <FstabEntry>[];
}

List<String> _optionTokens(String options) =>
    options.split(',').map((x) => x.trim()).where((x) => x.isNotEmpty).toList();

List<FstabIssue> validateFstab(List<FstabEntry> entries) {
  final issues = <FstabIssue>[];
  final seen = <String, int>{};
  for (var index = 0; index < entries.length; index++) {
    final e = entries[index];
    final spec = e.spec.trim();
    final mp = e.mountPoint.trim();
    final options = e.options.trim();
    void add(FstabIssueLevel level, String message) =>
        issues.add(FstabIssue(level, index, message));
    final n = index + 1;

    if (spec.isEmpty) add(FstabIssueLevel.error, '第 $n 行: 设备标识不能为空');
    if (RegExp(r'\s').hasMatch(spec)) {
      add(FstabIssueLevel.error, '第 $n 行: 设备标识不能包含空格');
    }

    if (e.fsType == FstabFsType.swap) {
      if (mp.isNotEmpty && mp != 'none' && mp != 'swap') {
        add(FstabIssueLevel.warning, '第 $n 行: swap 条目的挂载点通常为 none');
      }
      if (options.isNotEmpty && !_optionTokens(options).contains('sw')) {
        add(FstabIssueLevel.warning, '第 $n 行: swap 条目选项通常为 sw');
      }
      if (e.pass != 0) {
        add(FstabIssueLevel.warning, '第 $n 行: swap 条目的 pass 应为 0');
      }
    } else {
      if (mp.isEmpty) {
        add(FstabIssueLevel.error, '第 $n 行: 挂载点不能为空');
      } else if (!mp.startsWith('/')) {
        add(FstabIssueLevel.error, '第 $n 行: 挂载点必须是绝对路径');
      }
      if (RegExp(r'\s').hasMatch(mp)) {
        add(FstabIssueLevel.error, '第 $n 行: 挂载点不能包含空格');
      }
      if (mp.isNotEmpty) {
        final prev = seen[mp];
        if (prev != null) {
          add(FstabIssueLevel.error, '第 $n 行: 挂载点 $mp 与第 ${prev + 1} 行重复');
        } else {
          seen[mp] = index;
        }
      }
    }

    if (options.isEmpty) add(FstabIssueLevel.error, '第 $n 行: 挂载选项不能为空');
    if (RegExp(r'\s').hasMatch(options)) {
      add(FstabIssueLevel.error, '第 $n 行: 挂载选项之间用逗号分隔，不能含空格');
    }
    if (!<int>[0, 1, 2].contains(e.dump)) {
      add(FstabIssueLevel.error, '第 $n 行: dump 只能是 0/1/2');
    }
    if (!<int>[0, 1, 2].contains(e.pass)) {
      add(FstabIssueLevel.error, '第 $n 行: pass 只能是 0/1/2');
    }

    final tokens = _optionTokens(options);
    if ((e.fsType == FstabFsType.nfs ||
            e.fsType == FstabFsType.nfs4 ||
            e.fsType == FstabFsType.cifs) &&
        !tokens.contains('_netdev')) {
      add(FstabIssueLevel.warning, '第 $n 行: 远程文件系统建议加 _netdev，避免网络未就绪时卡住启动');
    }
    if (e.fsType == FstabFsType.tmpfs &&
        !tokens.any((t2) => t2.startsWith('size='))) {
      add(FstabIssueLevel.warning, '第 $n 行: tmpfs 建议指定 size= 限制内存占用');
    }
    if (e.fsType == FstabFsType.none && !tokens.contains('bind')) {
      add(FstabIssueLevel.warning, '第 $n 行: 文件系统为 none 时通常需要 bind 选项');
    }
    if (mp == '/' && e.fsType != FstabFsType.swap && e.pass != 1) {
      add(FstabIssueLevel.warning, '第 $n 行: 根分区 pass 建议为 1');
    }
    if (e.fsType != FstabFsType.swap &&
        mp.isNotEmpty &&
        e.pass == 1 &&
        mp != '/') {
      add(FstabIssueLevel.warning, '第 $n 行: 非根分区 pass 一般为 2');
    }
  }
  return issues;
}

String _padRight(String s, int width) =>
    s.length >= width ? s : s.padRight(width);

String buildFstab(List<FstabEntry> entries) {
  final rows = entries
      .map(
        (e) => <String>[
          e.spec.trim(),
          e.mountPoint.trim(),
          e.fsType.name,
          e.options.trim(),
          '${e.dump}',
          '${e.pass}',
        ],
      )
      .toList();
  final widths = List<int>.generate(4, (c) {
    var max = 1;
    for (final r in rows) {
      if (r[c].length > max) max = r[c].length;
    }
    return max;
  });
  final lines = <String>[
    '# /etc/fstab',
    '# 修改前请先备份：cp /etc/fstab /etc/fstab.bak',
    '# <file system>  <mount point>  <type>  <options>  <dump>  <pass>',
  ];
  for (final r in rows) {
    lines.add(
      '${_padRight(r[0], widths[0])}  ${_padRight(r[1], widths[1])}  '
      '${_padRight(r[2], widths[2])}  ${_padRight(r[3], widths[3])}  '
      '${r[4]}  ${r[5]}',
    );
  }
  return lines.join('\n');
}

String buildApplyCommands(List<FstabEntry> entries) {
  final mountPoints = <String>{
    for (final e in entries)
      if (e.fsType != FstabFsType.swap &&
          e.mountPoint.startsWith('/') &&
          e.mountPoint.trim() != '/')
        e.mountPoint.trim(),
  }.toList();
  final lines = <String>[
    '# 1. 先创建挂载点（已存在会自动忽略）',
    mountPoints.isNotEmpty
        ? 'sudo mkdir -p ${mountPoints.join(' ')}'
        : '# 无需要创建的挂载点',
    '# 2. 逐条测试挂载, 只影响当前会话',
  ];
  for (final e in entries) {
    if (e.fsType != FstabFsType.swap && e.mountPoint.startsWith('/')) {
      lines.add('sudo mount ${e.mountPoint.trim()}');
    } else if (e.fsType == FstabFsType.swap) {
      lines.add('sudo swapon ${e.spec.trim()}');
    }
  }
  lines.addAll(<String>[
    '# 3. 确认无误再写入 /etc/fstab 并整体校验',
    'sudo cp /etc/fstab /etc/fstab.bak',
    'sudo mount -a',
    'findmnt --verify --verbose',
  ]);
  return lines.join('\n');
}

/// 从粘贴的 fstab 文本解析条目（忽略注释与空行），供「粘贴校验」使用。
List<FstabEntry> parseFstab(String text) {
  final out = <FstabEntry>[];
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final parts = line.split(RegExp(r'\s+'));
    if (parts.length < 4) continue;
    out.add(
      FstabEntry(
        spec: parts[0],
        mountPoint: parts[1],
        fsType: _fsTypeFrom(parts[2]),
        options: parts[3],
        dump: parts.length > 4 ? int.tryParse(parts[4]) ?? 0 : 0,
        pass: parts.length > 5 ? int.tryParse(parts[5]) ?? 0 : 0,
      ),
    );
  }
  return out;
}
