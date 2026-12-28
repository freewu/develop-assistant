// dmesg 关键字过滤：按分组关键字/自定义关键字/级别筛选内核日志，支持去重并生成过滤命令。
class DmesgKeywordGroup {
  const DmesgKeywordGroup(this.key, this.label, this.desc, this.keywords);
  final String key;
  final String label;
  final String desc;
  final List<String> keywords;
}

const List<DmesgKeywordGroup> kDmesgKeywordGroups = <DmesgKeywordGroup>[
  DmesgKeywordGroup('mem', '内存与 OOM', '进程被内核杀掉、内存不足', <String>[
    'Out of memory',
    'oom-kill',
    'Killed process',
    'invoked oom-killer',
    'page allocation failure',
  ]),
  DmesgKeywordGroup('io', '磁盘与 IO 错误', '扇区错误、文件系统损坏、控制器超时', <String>[
    'I/O error',
    'blk_update_request',
    'EXT4-fs error',
    'Buffer I/O error',
  ]),
  DmesgKeywordGroup('net', '网络链路', '网卡 up/down、链路抖动、bond 切换', <String>[
    'Link is Down',
    'Link is Up',
    'bond',
  ]),
  DmesgKeywordGroup('kernel', '内核异常与调用栈', 'BUG、Oops、panic、WARNING', <String>[
    'BUG:',
    'Call Trace',
    'kernel panic',
    'general protection fault',
    'Oops',
  ]),
  DmesgKeywordGroup('hw', '硬件与温度', 'MCE、EDAC 纠错、温度告警、CPU 降频', <String>[
    'MCE',
    'EDAC',
  ]),
  DmesgKeywordGroup('driver', '驱动与固件', '固件加载失败、未知设备、模块告警', <String>[
    'firmware',
    'Unknown symbol',
  ]),
  DmesgKeywordGroup('usb', 'USB 与热插拔', 'USB 反复重连、设备识别异常', <String>[
    'usb',
    'disconnect',
  ]),
];

final int kDmesgTotalKeywords = kDmesgKeywordGroups.fold<int>(
  0,
  (n, g) => n + g.keywords.length,
);
final List<String> kDmesgAllGroupKeys = <String>[
  for (final g in kDmesgKeywordGroups) g.key,
];

enum DmesgLevelFilter { all, warn, err }

extension DmesgLevelFilterX on DmesgLevelFilter {
  String get value => name;
}

class DmesgFilterOptions {
  const DmesgFilterOptions({
    required this.enabledGroups,
    required this.customKeywords,
    required this.regexMode,
    required this.dedup,
    required this.minLevel,
  });

  final List<String> enabledGroups;
  final String customKeywords;
  final bool regexMode;
  final bool dedup;
  final DmesgLevelFilter minLevel;

  DmesgFilterOptions copyWith({
    List<String>? enabledGroups,
    String? customKeywords,
    bool? regexMode,
    bool? dedup,
    DmesgLevelFilter? minLevel,
  }) => DmesgFilterOptions(
    enabledGroups: enabledGroups ?? this.enabledGroups,
    customKeywords: customKeywords ?? this.customKeywords,
    regexMode: regexMode ?? this.regexMode,
    dedup: dedup ?? this.dedup,
    minLevel: minLevel ?? this.minLevel,
  );
}

final DmesgFilterOptions kDefaultDmesgFilterOptions = DmesgFilterOptions(
  enabledGroups: kDmesgAllGroupKeys,
  customKeywords: '',
  regexMode: false,
  dedup: true,
  minLevel: DmesgLevelFilter.all,
);

class DmesgEntry {
  DmesgEntry({
    required this.raw,
    required this.level,
    required this.groups,
    required this.matches,
    this.count = 1,
  });

  final String raw;
  final String? level;
  final List<String> groups;
  final List<String> matches;
  int count;
}

class DmesgResult {
  const DmesgResult({
    required this.entries,
    required this.totalLines,
    required this.matchedLines,
    required this.uniqueLines,
    required this.duplicateRemoved,
    required this.keywordCount,
  });

  final List<DmesgEntry> entries;
  final int totalLines;
  final int matchedLines;
  final int uniqueLines;
  final int duplicateRemoved;
  final int keywordCount;
}

class DmesgLogLevel {
  const DmesgLogLevel(this.level, this.rank);
  final String? level;
  final int? rank;
}

const List<String> kDmesgLevelNames = <String>[
  'emerg',
  'alert',
  'crit',
  'err',
  'warn',
  'notice',
  'info',
  'debug',
];

const Map<String, int> _levelRank = <String, int>{
  'emerg': 0,
  'panic': 0,
  'alert': 1,
  'crit': 2,
  'err': 3,
  'error': 3,
  'warn': 4,
  'warning': 4,
  'notice': 5,
  'info': 6,
  'debug': 7,
};

String? _normalizeLevel(String name) {
  final low = name.toLowerCase();
  if (low == 'warning') return 'warn';
  if (low == 'error') return 'err';
  if (_levelRank.containsKey(low)) return low;
  return null;
}

DmesgLogLevel parseDmesgLogLevel(String line) {
  final raw = RegExp(r'^\s*<(\d+)>').firstMatch(line);
  if (raw != null) {
    final n = int.parse(raw.group(1)!);
    if (n >= 0 && n <= 7) return DmesgLogLevel(kDmesgLevelNames[n], n);
  }
  final facility = RegExp(
    r'^\s*kern\s*:\s*([a-zA-Z]+)\s*:',
    caseSensitive: false,
  ).firstMatch(line);
  if (facility != null) {
    final level = _normalizeLevel(facility.group(1)!);
    if (level != null) return DmesgLogLevel(level, _levelRank[level]);
  }
  return const DmesgLogLevel(null, null);
}

/// 去掉级别前缀与时间戳，用于去重判断。
String dmesgDedupKey(String line) {
  var s = line.trim();
  s = s.replaceFirst(RegExp(r'^<\d+>\s*'), '');
  s = s.replaceFirst(
    RegExp(r'^kern\s*:\s*[a-zA-Z]+\s*:\s*', caseSensitive: false),
    '',
  );
  s = s.replaceFirst(RegExp(r'^\[[^\]]*\]\s*'), '');
  return s.trim();
}

List<String> parseDmesgCustomKeywords(String text) => text
    .split(RegExp(r'[\n,]+'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

String escapeDmesgRegex(String s) =>
    s.replaceAllMapped(RegExp(r'[.*+?^${}()|[\]\\]'), (m) => '\\${m[0]}');

class _CompiledTerm {
  const _CompiledTerm(this.raw, this.group, this.test);
  final String raw;
  final String? group;
  final bool Function(String line) test;
}

List<_CompiledTerm> _compileDmesgTerms(DmesgFilterOptions opts) {
  final terms = <_CompiledTerm>[];
  final enabled = opts.enabledGroups.toSet();
  for (final group in kDmesgKeywordGroups) {
    if (!enabled.contains(group.key)) continue;
    for (final kw in group.keywords) {
      final low = kw.toLowerCase();
      terms.add(
        _CompiledTerm(
          kw,
          group.key,
          (line) => line.toLowerCase().contains(low),
        ),
      );
    }
  }
  for (final kw in parseDmesgCustomKeywords(opts.customKeywords)) {
    if (opts.regexMode) {
      try {
        final re = RegExp(kw, caseSensitive: false);
        terms.add(_CompiledTerm(kw, null, (line) => re.hasMatch(line)));
      } on FormatException {
        // 非法正则静默跳过
      }
    } else {
      final low = kw.toLowerCase();
      terms.add(
        _CompiledTerm(kw, null, (line) => line.toLowerCase().contains(low)),
      );
    }
  }
  return terms;
}

int countDmesgKeywords({
  required List<String> enabledGroups,
  required String customKeywords,
}) {
  var n = 0;
  final enabled = enabledGroups.toSet();
  for (final group in kDmesgKeywordGroups) {
    if (enabled.contains(group.key)) n += group.keywords.length;
  }
  return n + parseDmesgCustomKeywords(customKeywords).length;
}

DmesgResult filterDmesg(String log, DmesgFilterOptions opts) {
  final lines = log
      .replaceAll(RegExp(r'\r\n?'), '\n')
      .split('\n')
      .where((l) => l.trim().isNotEmpty)
      .toList();
  final terms = _compileDmesgTerms(opts);
  final keywordCount = countDmesgKeywords(
    enabledGroups: opts.enabledGroups,
    customKeywords: opts.customKeywords,
  );
  final threshold = switch (opts.minLevel) {
    DmesgLevelFilter.warn => 4,
    DmesgLevelFilter.err => 3,
    DmesgLevelFilter.all => null,
  };
  final entries = <DmesgEntry>[];
  final seen = <String, DmesgEntry>{};
  var matchedLines = 0;

  for (final line in lines) {
    if (terms.isEmpty) continue;
    final parsed = parseDmesgLogLevel(line);
    if (threshold != null &&
        (parsed.rank == null || parsed.rank! > threshold)) {
      continue;
    }
    final hits = terms.where((term) => term.test(line)).toList();
    if (hits.isEmpty) continue;
    matchedLines++;
    final entry = DmesgEntry(
      raw: line,
      level: parsed.level,
      groups: <String>{
        for (final h in hits)
          if (h.group != null) h.group!,
      }.toList(),
      matches: <String>{for (final h in hits) h.raw}.toList(),
    );
    if (opts.dedup) {
      final key = dmesgDedupKey(line);
      final prev = seen[key];
      if (prev != null) {
        prev.count++;
        continue;
      }
      seen[key] = entry;
    }
    entries.add(entry);
  }

  return DmesgResult(
    entries: entries,
    totalLines: lines.length,
    matchedLines: matchedLines,
    uniqueLines: entries.length,
    duplicateRemoved: matchedLines - entries.length,
    keywordCount: keywordCount,
  );
}

/// 用于输出高亮匹配片段的模式（返回 null 表示无可用模式）。
RegExp? buildDmesgHighlightPattern(DmesgFilterOptions opts) {
  final patterns = <String>[];
  final enabled = opts.enabledGroups.toSet();
  for (final group in kDmesgKeywordGroups) {
    if (!enabled.contains(group.key)) continue;
    for (final kw in group.keywords) {
      patterns.add(escapeDmesgRegex(kw));
    }
  }
  for (final kw in parseDmesgCustomKeywords(opts.customKeywords)) {
    if (opts.regexMode) {
      try {
        RegExp(kw);
        patterns.add(kw);
      } on FormatException {
        // 非法正则忽略
      }
    } else {
      patterns.add(escapeDmesgRegex(kw));
    }
  }
  if (patterns.isEmpty) return null;
  try {
    return RegExp('(${patterns.join('|')})', caseSensitive: false);
  } on FormatException {
    return null;
  }
}

String buildDmesgCommand(DmesgFilterOptions opts) {
  final patterns = <String>[];
  final enabled = opts.enabledGroups.toSet();
  for (final group in kDmesgKeywordGroups) {
    if (!enabled.contains(group.key)) continue;
    for (final kw in group.keywords) {
      patterns.add(escapeDmesgRegex(kw));
    }
  }
  for (final kw in parseDmesgCustomKeywords(opts.customKeywords)) {
    patterns.add(opts.regexMode ? kw : escapeDmesgRegex(kw));
  }
  if (patterns.isEmpty) {
    return '# 请至少选择一个关键字分组或填写自定义关键字';
  }
  final pattern = patterns.join('|');
  final levels = switch (opts.minLevel) {
    DmesgLevelFilter.warn => 'emerg,alert,crit,err,warn',
    DmesgLevelFilter.err => 'emerg,alert,crit,err',
    DmesgLevelFilter.all => 'err,warn',
  };
  final lines = <String>[
    '# 带时间戳过滤关键词（最常用）',
    "dmesg -T | grep -Ei '$pattern'",
    '# 只看指定级别',
    'dmesg -T --level=$levels',
    '# 上一次启动的内核日志（排查已重启机器）',
    "journalctl -k -b -1 --no-pager | grep -Ei '$pattern'",
  ];
  if (opts.dedup) {
    lines.add('# 去重（相同内容只保留首次；按整行去重）');
    lines.add("dmesg -T | grep -Ei '$pattern' | awk '!seen[\$0]++'");
  }
  lines.add('# 实时跟踪');
  lines.add('dmesg -T -w');
  return lines.join('\n');
}

const String kDmesgSample = '''[    0.000000] Linux version 6.1.0-18-amd64 (debian-kernel@lists.debian.org)
[   12.345678] usb 1-1: new high-speed USB device number 2 using ehci-pci
[  101.234567] Out of memory: Killed process 1234 (java) total-vm:2048000kB
[  102.000000] EXT4-fs error (device sda1): ext4_find_entry:1455: inode #2: comm ls: reading directory
[  102.000000] EXT4-fs error (device sda1): ext4_find_entry:1455: inode #2: comm ls: reading directory
<4>[  200.100000] usb 1-1: reset high-speed USB device number 2 using ehci-pci
<3>[  201.200000] I/O error, dev sda, sector 12345 op 0x0:(READ)
kern  :warn  : [  300.000000] e1000e 0000:00:1f.6 eth0: NIC Link is Down
[Tue Sep 10 12:00:00 2024] Call Trace:
kern  :err   : [  310.000000] BUG: unable to handle page fault for address: ffffffff81000000''';
