// lsblk 解析器：按表头列位置解析 lsblk / lsblk -f 输出，还原树形设备并标出常见问题。
enum LsblkIssueCode { noFs, unmounted, emptyDisk, luksClosed, lvmGrow }

extension LsblkIssueCodeX on LsblkIssueCode {
  String get code => switch (this) {
    LsblkIssueCode.noFs => 'no-fs',
    LsblkIssueCode.unmounted => 'unmounted',
    LsblkIssueCode.emptyDisk => 'empty-disk',
    LsblkIssueCode.luksClosed => 'luks-closed',
    LsblkIssueCode.lvmGrow => 'lvm-grow',
  };
}

enum LsblkIssueLevel { warning, info }

class LsblkNode {
  LsblkNode({
    required this.name,
    required this.type,
    required this.size,
    required this.fstype,
    required this.fsver,
    required this.label,
    required this.uuid,
    required this.mountpoints,
    required this.depth,
    required this.parent,
    required this.rawName,
  });

  final String name;
  final String type;
  final String size;
  final String fstype;
  final String fsver;
  final String label;
  final String uuid;
  final List<String> mountpoints;
  final int depth;
  final String? parent;
  final String rawName;
}

class LsblkIssue {
  const LsblkIssue({
    required this.code,
    required this.level,
    required this.device,
    required this.message,
  });

  final LsblkIssueCode code;
  final LsblkIssueLevel level;
  final String device;
  final String message;
}

class LsblkStats {
  const LsblkStats({
    required this.total,
    required this.disks,
    required this.parts,
    required this.lvms,
    required this.mounted,
    required this.unmounted,
  });

  final int total;
  final int disks;
  final int parts;
  final int lvms;
  final int mounted;
  final int unmounted;
}

class LsblkParseResult {
  const LsblkParseResult({
    required this.nodes,
    required this.issues,
    required this.stats,
    required this.errors,
  });

  final List<LsblkNode> nodes;
  final List<LsblkIssue> issues;
  final LsblkStats stats;
  final List<String> errors;
}

const LsblkStats _emptyLsblkStats = LsblkStats(
  total: 0,
  disks: 0,
  parts: 0,
  lvms: 0,
  mounted: 0,
  unmounted: 0,
);

const String kLsblkSample = '''NAME   SIZE TYPE FSTYPE      MOUNTPOINTS
sda     50G disk                 
├─sda1   1G part ext4        /boot
├─sda2  20G part ext4             
└─sda3  29G part                  
sdb    100G disk                 ''';

const Set<String> _containerFs = <String>{
  'LVM2_member',
  'crypto_LUKS',
  'linux_raid_member',
  'zfs_member',
  'bcache',
  'Bcache',
};

const Map<String, String> _typeAliases = <String, String>{
  'disk': 'disk',
  'part': 'part',
  'lvm': 'lvm',
  'crypt': 'crypt',
  'loop': 'loop',
  'rom': 'rom',
  'zram': 'zram',
  'md': 'raid',
};

String _normalizeType(String raw) {
  final t = raw.trim().toLowerCase();
  if (t.isEmpty) return '';
  if (_typeAliases.containsKey(t)) return _typeAliases[t]!;
  if (t.startsWith('raid')) return t;
  if (t.startsWith('crypt')) return 'crypt';
  return t;
}

String _inferType(String name, String fstype, int depth, String? parentType) {
  if (fstype == 'crypto_LUKS') return 'crypt';
  if (RegExp(r'^loop\d+$').hasMatch(name)) return 'loop';
  if (RegExp(r'^(sd|hd|vd|xvd)[a-z]+\d+$').hasMatch(name) ||
      RegExp(r'^(nvme\d+n\d+p\d+|mmcblk\d+p\d+)$').hasMatch(name)) {
    return 'part';
  }
  if (RegExp(r'^(sd|hd|vd|xvd)[a-z]+$').hasMatch(name) ||
      RegExp(r'^(nvme\d+n\d+|mmcblk\d+)$').hasMatch(name)) {
    return 'disk';
  }
  if (depth == 0) return 'disk';
  if (parentType == 'disk') return 'part';
  if (name.contains('-') && !name.startsWith('dm-')) return 'lvm';
  if (parentType == 'part' || parentType == 'raid') return 'lvm';
  return 'part';
}

class _RawColumn {
  const _RawColumn(this.name, this.start);
  final String name;
  final int start;
}

class _Header {
  const _Header(this.index, this.columns);
  final int index;
  final List<_RawColumn> columns;
}

_Header? _findHeaderLine(List<String> lines) {
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (!RegExp(r'\bNAME\b', caseSensitive: false).hasMatch(line)) continue;
    if (!RegExp(
      r'\b(TYPE|FSTYPE|SIZE|MOUNTPOINTS?)\b',
      caseSensitive: false,
    ).hasMatch(line)) {
      continue;
    }
    final columns = <_RawColumn>[];
    for (final m in RegExp(r'\S+').allMatches(line)) {
      columns.add(_RawColumn(m[0]!.toUpperCase(), m.start));
    }
    if (columns.length >= 2) return _Header(i, columns);
  }
  return null;
}

String _slice(String line, int start, int? end) {
  if (start >= line.length) return '';
  final e = end == null || end > line.length ? line.length : end;
  if (e <= start) return '';
  return line.substring(start, e);
}

String _cellValue(String line, List<_RawColumn> columns, int idx) {
  if (idx < 0 || idx >= columns.length) return '';
  final start = columns[idx].start;
  final end = idx + 1 < columns.length ? columns[idx + 1].start : null;
  return _slice(line, start, end).trim();
}

class _ParsedName {
  const _ParsedName(this.name, this.depth, this.prefix);
  final String name;
  final int depth;
  final String prefix;
}

_ParsedName _parseNameCell(String raw) {
  final m = RegExp(r'^[\s│├└─|`-]*').firstMatch(raw);
  final prefix = m?.group(0) ?? '';
  final name = raw.substring(prefix.length).trim();
  final depth = prefix.length ~/ 2;
  return _ParsedName(name, depth, prefix);
}

LsblkParseResult parseLsblk(String text) {
  final lines = text
      .replaceAll(RegExp(r'\r\n?'), '\n')
      .split('\n')
      .where((l) => l.trim().isNotEmpty)
      .toList();
  final header = _findHeaderLine(lines);
  if (header == null) {
    return const LsblkParseResult(
      nodes: <LsblkNode>[],
      issues: <LsblkIssue>[],
      stats: _emptyLsblkStats,
      errors: <String>['未找到 lsblk 表头行（需包含 NAME 以及 TYPE/FSTYPE/SIZE 等列名）'],
    );
  }
  final columns = header.columns;
  int idxOf(List<String> names) {
    for (final n in names) {
      final i = columns.indexWhere((c) => c.name == n);
      if (i >= 0) return i;
    }
    return -1;
  }

  final idxName = idxOf(<String>['NAME']);
  final idxSize = idxOf(<String>['SIZE']);
  final idxType = idxOf(<String>['TYPE']);
  final idxFstype = idxOf(<String>['FSTYPE']);
  final idxFsver = idxOf(<String>['FSVER']);
  final idxLabel = idxOf(<String>['LABEL']);
  final idxUuid = idxOf(<String>['UUID']);
  final idxMount = idxOf(<String>['MOUNTPOINTS', 'MOUNTPOINT']);

  final nodes = <LsblkNode>[];
  final stack = <LsblkNode>[];

  for (var li = header.index + 1; li < lines.length; li++) {
    final line = lines[li];
    if (RegExp(r'^[\s\-─═]+$').hasMatch(line)) continue;
    final rawName = idxName < 0
        ? ''
        : _slice(
            line,
            columns[idxName].start,
            idxName + 1 < columns.length ? columns[idxName + 1].start : null,
          );
    final mountVal = _cellValue(line, columns, idxMount);
    final parsed = _parseNameCell(rawName);

    if (parsed.name.isEmpty) {
      if (mountVal.isNotEmpty && nodes.isNotEmpty) {
        final last = nodes.last;
        if (!last.mountpoints.contains(mountVal)) {
          last.mountpoints.add(mountVal);
        }
      }
      continue;
    }

    while (stack.isNotEmpty && stack.last.depth >= parsed.depth) {
      stack.removeLast();
    }
    final parent = stack.isNotEmpty ? stack.last : null;
    final fstype = _cellValue(line, columns, idxFstype);
    final typeRaw = idxType >= 0 ? _cellValue(line, columns, idxType) : '';
    final type = typeRaw.isNotEmpty
        ? _normalizeType(typeRaw)
        : _inferType(parsed.name, fstype, parsed.depth, parent?.type);

    final node = LsblkNode(
      name: parsed.name,
      type: type,
      size: _cellValue(line, columns, idxSize),
      fstype: fstype,
      fsver: _cellValue(line, columns, idxFsver),
      label: _cellValue(line, columns, idxLabel),
      uuid: _cellValue(line, columns, idxUuid),
      mountpoints: mountVal.isNotEmpty ? <String>[mountVal] : <String>[],
      depth: parsed.depth,
      parent: parent?.name,
      rawName: rawName,
    );
    nodes.add(node);
    stack.add(node);
  }

  if (nodes.isEmpty) {
    return const LsblkParseResult(
      nodes: <LsblkNode>[],
      issues: <LsblkIssue>[],
      stats: _emptyLsblkStats,
      errors: <String>['未解析到设备行，请确认粘贴了完整的 lsblk 输出'],
    );
  }

  final issues = collectLsblkIssues(nodes);
  return LsblkParseResult(
    nodes: nodes,
    issues: issues,
    stats: computeLsblkStats(nodes),
    errors: const <String>[],
  );
}

LsblkStats computeLsblkStats(List<LsblkNode> nodes) {
  var disks = 0, parts = 0, lvms = 0, mounted = 0, unmounted = 0;
  for (final n in nodes) {
    if (n.type == 'disk') disks++;
    if (n.type == 'part') parts++;
    if (n.type == 'lvm') lvms++;
    if (n.mountpoints.isNotEmpty) {
      mounted++;
    } else if (n.fstype.isNotEmpty && !_containerFs.contains(n.fstype)) {
      unmounted++;
    }
  }
  return LsblkStats(
    total: nodes.length,
    disks: disks,
    parts: parts,
    lvms: lvms,
    mounted: mounted,
    unmounted: unmounted,
  );
}

List<LsblkIssue> collectLsblkIssues(List<LsblkNode> nodes) {
  final issues = <LsblkIssue>[];
  bool hasChild(String name) => nodes.any((n) => n.parent == name);
  for (final n in nodes) {
    final children = hasChild(n.name);
    if (n.type == 'disk' && !children) {
      issues.add(
        LsblkIssue(
          code: LsblkIssueCode.emptyDisk,
          level: LsblkIssueLevel.warning,
          device: n.name,
          message: '磁盘 ${n.name} 下没有任何子设备（未分区或整盘未使用）',
        ),
      );
    }
    if (n.fstype == 'crypto_LUKS' && !children) {
      issues.add(
        LsblkIssue(
          code: LsblkIssueCode.luksClosed,
          level: LsblkIssueLevel.warning,
          device: n.name,
          message: '${n.name} 是尚未打开的 LUKS 加密卷（需 cryptsetup open）',
        ),
      );
    }
    if (n.fstype.isEmpty &&
        (n.type == 'part' || n.type == 'lvm') &&
        !children &&
        n.mountpoints.isEmpty) {
      issues.add(
        LsblkIssue(
          code: LsblkIssueCode.noFs,
          level: LsblkIssueLevel.warning,
          device: n.name,
          message: '${n.name} 没有文件系统（需 mkfs 格式化）',
        ),
      );
    }
    if (n.fstype.isNotEmpty &&
        !_containerFs.contains(n.fstype) &&
        n.mountpoints.isEmpty &&
        !children) {
      issues.add(
        LsblkIssue(
          code: LsblkIssueCode.unmounted,
          level: LsblkIssueLevel.warning,
          device: n.name,
          message: '${n.name} 已格式化为 ${n.fstype} 但未挂载（或未写入 fstab）',
        ),
      );
    }
    if (n.type == 'lvm') {
      issues.add(
        LsblkIssue(
          code: LsblkIssueCode.lvmGrow,
          level: LsblkIssueLevel.info,
          device: n.name,
          message:
              '${n.name} 是 LVM 逻辑卷：扩容顺序先 lvextend 再扩文件系统（ext4 resize2fs / xfs_growfs）',
        ),
      );
    }
  }
  return issues;
}

/// 输出带缩进的设备文本表。
String formatLsblkDeviceTable(List<LsblkNode> nodes) {
  final rows = nodes
      .map(
        (n) => <String>[
          '${'  ' * n.depth}${n.depth > 0 ? '└─ ' : ''}${n.name}',
          n.size.isEmpty ? '-' : n.size,
          n.type.isEmpty ? '-' : n.type,
          n.fstype.isEmpty ? '-' : n.fstype,
          n.mountpoints.isEmpty ? '-' : n.mountpoints.join(', '),
        ],
      )
      .toList();
  const header = <String>['NAME', 'SIZE', 'TYPE', 'FSTYPE', 'MOUNTPOINTS'];
  final widths = List<int>.generate(header.length, (c) {
    var w = header[c].length;
    for (final r in rows) {
      if (r[c].length > w) w = r[c].length;
    }
    return w;
  });
  String padRight(String v, int w) => v.padRight(w);
  String fmt(List<String> r, {bool isHeader = false}) => <String>[
    for (var c = 0; c < r.length; c++)
      isHeader
          ? padRight(r[c], widths[c])
          : (c == r.length - 1 ? r[c] : padRight(r[c], widths[c])),
  ].join('  ');
  return <String>[fmt(header, isHeader: true), ...rows.map(fmt)].join('\n');
}

/// 针对选中设备生成排查/处理命令。
String getLsblkDeviceCommands(LsblkNode node) {
  final dev = node.name.startsWith('/') ? node.name : '/dev/${node.name}';
  final lines = <String>[
    '# 查看 UUID 与文件系统信息',
    'lsblk -f $dev',
    'sudo blkid $dev',
  ];
  if (node.type == 'disk') {
    lines.addAll(<String>[
      '',
      '# 查看分区表',
      'sudo fdisk -l $dev',
      'sudo parted $dev print',
    ]);
  }
  if (node.type == 'crypt' || node.fstype == 'crypto_LUKS') {
    lines.addAll(<String>[
      '',
      '# 打开 LUKS 加密卷（需要输入密码；映射名可自定义）',
      'sudo cryptsetup open $dev cryptdata',
      'sudo cryptsetup status cryptdata',
      'sudo lsblk -f',
      '# 使用完毕后关闭：sudo cryptsetup close cryptdata',
    ]);
  }
  if (node.type == 'lvm') {
    lines.addAll(<String>[
      '',
      '# 查看 LVM 信息；扩容顺序：先扩 LV 再扩文件系统',
      'sudo pvs && sudo vgs && sudo lvs',
    ]);
    if (node.fstype == 'xfs') {
      final mp = node.mountpoints.isNotEmpty ? node.mountpoints.first : '/data';
      lines.add('sudo lvextend -l +100%FREE $dev && sudo xfs_growfs $mp');
    } else {
      lines.add('sudo lvextend -l +100%FREE $dev && sudo resize2fs $dev');
    }
  }
  if (node.fstype.isEmpty && (node.type == 'part' || node.type == 'lvm')) {
    lines.addAll(<String>[
      '',
      '# 格式化（会清空该设备数据，执行前确认设备名）',
      'sudo mkfs.ext4 $dev',
    ]);
  }
  if (node.fstype == 'ext4') {
    lines.addAll(<String>['', '# 只读检查文件系统（需先卸载）', 'sudo fsck -n $dev']);
  }
  if (node.fstype == 'xfs') {
    lines.addAll(<String>[
      '',
      '# 只读检查文件系统（需先卸载；真正修复去掉 -n）',
      'sudo xfs_repair -n $dev',
    ]);
  }
  if (node.fstype.isNotEmpty &&
      !_containerFs.contains(node.fstype) &&
      node.mountpoints.isEmpty) {
    final target = '/mnt/${node.name}';
    lines.addAll(<String>[
      '',
      '# 创建挂载点并挂载',
      'sudo mkdir -p $target',
      'sudo mount $dev $target',
      '# 写入 /etc/fstab: UUID=\$(sudo blkid -s UUID -o value $dev)  $target  ${node.fstype}  defaults  0  2',
    ]);
  }
  return lines.join('\n');
}
