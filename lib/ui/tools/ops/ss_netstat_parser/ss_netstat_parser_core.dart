// ss / netstat 输出解析：识别多种输出格式，统计监听端口/状态/进程，标记暴露风险并生成排查命令。

enum OutputFormat { empty, ss, netstat, windows, unknown }

extension OutputFormatWire on OutputFormat {
  String get wire => switch (this) {
    OutputFormat.empty => 'empty',
    OutputFormat.ss => 'ss',
    OutputFormat.netstat => 'netstat',
    OutputFormat.windows => 'windows',
    OutputFormat.unknown => 'unknown',
  };
}

enum RiskLevel { high, medium, low }

class SsProcess {
  const SsProcess({required this.name, required this.pid, required this.fd});

  final String name;
  final int? pid;
  final int? fd;
}

class SsConnection {
  const SsConnection({
    required this.line,
    required this.format,
    required this.proto,
    required this.state,
    required this.recvQ,
    required this.sendQ,
    required this.localAddress,
    required this.localPort,
    required this.localRaw,
    required this.remoteAddress,
    required this.remotePort,
    required this.remoteRaw,
    required this.process,
    required this.pid,
    required this.pidList,
    required this.processes,
    required this.raw,
  });

  final int line;
  final OutputFormat format;
  final String proto;
  final String state;
  final int recvQ;
  final int sendQ;
  final String localAddress;
  final int? localPort;
  final String localRaw;
  final String remoteAddress;
  final int? remotePort;
  final String remoteRaw;
  final String process;
  final int? pid;
  final List<int> pidList;
  final List<SsProcess> processes;
  final String raw;
}

class ParseResult {
  const ParseResult({
    required this.format,
    required this.connections,
    required this.totalLines,
    required this.skippedLines,
  });

  final OutputFormat format;
  final List<SsConnection> connections;
  final int totalLines;
  final int skippedLines;
}

class SsStats {
  const SsStats({
    required this.total,
    required this.listenPorts,
    required this.established,
    required this.uniqueProcesses,
    required this.udpCount,
    required this.missingProcess,
    required this.stateCounts,
  });

  final int total;
  final int listenPorts;
  final int established;
  final int uniqueProcesses;
  final int udpCount;
  final int missingProcess;
  final Map<String, int> stateCounts;
}

class SsRisk {
  const SsRisk({required this.level, required this.text, this.vars});

  final RiskLevel level;
  final String text;
  final Map<String, Object?>? vars;
}

class SsPreset {
  const SsPreset({required this.key, required this.label, required this.input});

  final String key;
  final String label;
  final String input;
}

class ParsedAddress {
  const ParsedAddress({
    required this.address,
    required this.port,
    required this.raw,
  });

  final String address;
  final int? port;
  final String raw;
}

class LineParse {
  const LineParse({required this.format, required this.conn});

  final OutputFormat format;
  final SsConnection conn;
}

const String kSsSample =
    'Netid State      Recv-Q Send-Q Local Address:Port Peer Address:Port Process\n'
    'tcp   LISTEN     0      128    0.0.0.0:22         0.0.0.0:*         users:(("sshd",pid=1234,fd=3))\n'
    'tcp   LISTEN     0      511    0.0.0.0:80         0.0.0.0:*         users:(("nginx",pid=2045,fd=6),("nginx",pid=2046,fd=6))\n'
    'tcp   LISTEN     0      511    0.0.0.0:443        0.0.0.0:*         users:(("nginx",pid=2045,fd=7),("nginx",pid=2046,fd=7))\n'
    'tcp   LISTEN     0      128    127.0.0.1:3306     0.0.0.0:*         users:(("mysqld",pid=3100,fd=20))\n'
    'tcp   LISTEN     1      511    0.0.0.0:6379       0.0.0.0:*         users:(("redis-server",pid=3300,fd=6))\n'
    'tcp   LISTEN     0      4096   0.0.0.0:2375       0.0.0.0:*         users:(("dockerd",pid=2900,fd=8))\n'
    'tcp   ESTAB      0      0      10.0.0.5:22        10.0.0.9:52344    users:(("sshd",pid=4100,fd=4))\n'
    'tcp   ESTAB      131072 0      10.0.0.5:80        10.0.0.9:53120    users:(("nginx",pid=2045,fd=10))\n'
    'tcp   CLOSE-WAIT 1      0      10.0.0.5:80        10.0.0.7:51002    users:(("nginx",pid=2046,fd=11))\n'
    'tcp   CLOSE-WAIT 1      0      10.0.0.5:443       10.0.0.7:51003    users:(("nginx",pid=2046,fd=12))\n'
    'tcp   TIME-WAIT  0      0      10.0.0.5:80        10.0.0.8:49876    users:(("nginx",pid=2045,fd=13))\n'
    'udp   UNCONN     0      0      0.0.0.0:53         0.0.0.0:*         users:(("systemd-resolve",pid=901,fd=14))';

const String kNetstatSample =
    'Active Internet connections (only servers)\n'
    'Proto Recv-Q Send-Q Local Address           Foreign Address         State       PID/Program name\n'
    'tcp        0      0 0.0.0.0:22              0.0.0.0:*               LISTEN      1234/sshd\n'
    'tcp        0      0 127.0.0.1:3306          0.0.0.0:*               LISTEN      3100/mysqld\n'
    'tcp        0      0 0.0.0.0:6379            0.0.0.0:*               LISTEN      3300/redis-server\n'
    'tcp        0      0 0.0.0.0:80              0.0.0.0:*               LISTEN      2045/nginx\n'
    'tcp        0      0 10.0.0.5:22             10.0.0.9:52344          ESTABLISHED 4100/sshd\n'
    'tcp        0      0 10.0.0.5:80             10.0.0.7:51002          CLOSE_WAIT  2046/nginx: worker process\n'
    'udp        0      0 0.0.0.0:53              0.0.0.0:*                           901/systemd-resolve\n'
    'udp        0      0 0.0.0.0:5353            0.0.0.0:*                           700/avahi-daemon: running [web01.local]';

const String kWindowsSample =
    'Active Connections\n'
    '\n'
    '  Proto  Local Address          Foreign Address        State           PID\n'
    '  TCP    0.0.0.0:135            0.0.0.0:0              LISTENING       1024\n'
    '  TCP    0.0.0.0:445            0.0.0.0:0              LISTENING       4\n'
    '  TCP    0.0.0.0:3389           0.0.0.0:0              LISTENING       1200\n'
    '  TCP    10.0.0.5:139           0.0.0.0:0              LISTENING       4\n'
    '  TCP    10.0.0.5:22            10.0.0.9:52344         ESTABLISHED     2200\n'
    '  TCP    10.0.0.5:22            10.0.0.8:49780         TIME_WAIT       0\n'
    '  UDP    0.0.0.0:53             *:*                                    2040\n'
    '  UDP    0.0.0.0:123            *:*                                    880';

const String kDefaultInput = kSsSample;

const List<SsPreset> kPresets = <SsPreset>[
  SsPreset(key: 'ss', label: 'ss 示例', input: kSsSample),
  SsPreset(key: 'netstat', label: 'netstat 示例', input: kNetstatSample),
];

/// 敏感服务端口 -> 服务名（仅当监听在通配地址时提示暴露风险）。
const Map<int, String> kSensitivePorts = <int, String>{
  1433: 'SQL Server',
  1521: 'Oracle',
  2181: 'ZooKeeper',
  2375: 'Docker API',
  2376: 'Docker API (TLS)',
  2379: 'etcd',
  3306: 'MySQL',
  5432: 'PostgreSQL',
  5672: 'RabbitMQ',
  6379: 'Redis',
  6443: 'Kubernetes API',
  9042: 'Cassandra',
  9200: 'Elasticsearch',
  9300: 'Elasticsearch',
  11211: 'Memcached',
  27017: 'MongoDB',
  27018: 'MongoDB',
};

const int kTimeWaitWarn = 10;
const int kQueueBacklogWarn = 65536;

const Map<String, String> _stateMap = <String, String>{
  'LISTEN': 'LISTEN',
  'LISTENING': 'LISTEN',
  'ESTAB': 'ESTABLISHED',
  'ESTABLISHED': 'ESTABLISHED',
  'TIME-WAIT': 'TIME-WAIT',
  'TIME_WAIT': 'TIME-WAIT',
  'CLOSE-WAIT': 'CLOSE-WAIT',
  'CLOSE_WAIT': 'CLOSE-WAIT',
  'FIN-WAIT-1': 'FIN-WAIT-1',
  'FIN_WAIT1': 'FIN-WAIT-1',
  'FIN-WAIT-2': 'FIN-WAIT-2',
  'FIN_WAIT2': 'FIN-WAIT-2',
  'SYN-SENT': 'SYN-SENT',
  'SYN_SENT': 'SYN-SENT',
  'SYN-RECV': 'SYN-RECV',
  'SYN_RECV': 'SYN-RECV',
  'LAST-ACK': 'LAST-ACK',
  'LAST_ACK': 'LAST-ACK',
  'CLOSING': 'CLOSING',
  'UNCONN': 'UNCONN',
};

const Set<String> _protoSet = <String>{
  'tcp',
  'udp',
  'tcp6',
  'udp6',
  'raw',
  'raw6',
  'sctp',
};

const Set<String> _netstatStates = <String>{
  'LISTEN',
  'ESTABLISHED',
  'TIME_WAIT',
  'TIME-WAIT',
  'CLOSE_WAIT',
  'CLOSE-WAIT',
  'FIN_WAIT1',
  'FIN_WAIT2',
  'SYN_SENT',
  'SYN_RECV',
  'LAST_ACK',
  'CLOSING',
  'UNCONN',
};

final RegExp _digitsRe = RegExp(r'^\d+$');

String normalizeState(String raw) {
  final key = raw.trim().toUpperCase();
  return _stateMap[key] ?? key;
}

ParsedAddress parseAddress(String raw) {
  final s = raw.trim();
  final idx = s.lastIndexOf(':');
  if (idx < 0) {
    return ParsedAddress(
      address: s.replaceAll(RegExp(r'^\[|\]$'), ''),
      port: null,
      raw: s,
    );
  }
  var address = s.substring(0, idx);
  final portStr = s.substring(idx + 1);
  if (address.startsWith('[') && address.endsWith(']')) {
    address = address.substring(1, address.length - 1);
  }
  // 去掉 ss 可能带上的网卡作用域后缀, 例如 127.0.0.1%lo
  address = address.replaceAll(RegExp(r'%.*$'), '');
  final port = _digitsRe.hasMatch(portStr) ? int.parse(portStr) : null;
  return ParsedAddress(address: address, port: port, raw: s);
}

bool isWildcardAddress(String addr) =>
    addr == '0.0.0.0' || addr == '::' || addr == '*' || addr == '';

List<SsProcess> _parseSsProcesses(String seg) {
  final out = <SsProcess>[];
  final re = RegExp(r'"([^"]+)",pid=(\d+)(?:,fd=(\d+))?');
  for (final m in re.allMatches(seg)) {
    out.add(
      SsProcess(
        name: m[1]!,
        pid: m[2] != null && m[2]!.isNotEmpty ? int.parse(m[2]!) : null,
        fd: m[3] != null && m[3]!.isNotEmpty ? int.parse(m[3]!) : null,
      ),
    );
  }
  return out;
}

List<SsProcess> _parsePidProgram(String text) {
  final t = text.trim();
  if (t.isEmpty) return <SsProcess>[];
  final m = RegExp(r'^(\d+|-)\/(.*)$').firstMatch(t);
  if (m == null) {
    if (_digitsRe.hasMatch(t)) {
      return <SsProcess>[SsProcess(name: '', pid: int.parse(t), fd: null)];
    }
    return <SsProcess>[];
  }
  return <SsProcess>[
    SsProcess(
      name: m[2]!.trim(),
      pid: m[1] == '-' ? null : int.parse(m[1]!),
      fd: null,
    ),
  ];
}

bool _isHeaderLine(String trimmed) {
  if (trimmed.startsWith('#')) return true;
  if (RegExp(
    r'^(Netid|Proto|Active\s|Socket\b|State\s+Recv-Q)',
    caseSensitive: false,
  ).hasMatch(trimmed)) {
    return true;
  }
  if (RegExp(
    r'^Proto\s+Local Address',
    caseSensitive: false,
  ).hasMatch(trimmed)) {
    return true;
  }
  return false;
}

SsConnection _makeConn({
  required OutputFormat format,
  required int line,
  required String raw,
  required String proto,
  required String state,
  required int recvQ,
  required int sendQ,
  required String local,
  required String remote,
  required List<SsProcess> processes,
}) {
  final localAddr = parseAddress(local);
  final remoteAddr = parseAddress(remote);
  final pidList = <int>[
    for (final p in processes)
      if (p.pid != null) p.pid!,
  ];
  return SsConnection(
    line: line,
    format: format,
    proto: proto,
    state: state,
    recvQ: recvQ,
    sendQ: sendQ,
    localAddress: localAddr.address,
    localPort: localAddr.port,
    localRaw: localAddr.raw,
    remoteAddress: remoteAddr.address,
    remotePort: remoteAddr.port,
    remoteRaw: remoteAddr.raw,
    process: processes.isNotEmpty ? processes[0].name : '',
    pid: processes.isNotEmpty ? processes[0].pid : null,
    pidList: pidList,
    processes: processes,
    raw: raw,
  );
}

/// 解析单行, 无法识别时返回 null。
LineParse? parseLine(String raw, [int lineNo = 0]) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final tokens = trimmed.split(RegExp(r'\s+'));
  if (tokens.length < 4) return null;

  // Windows netstat -ano: 协议大写, 第二列即 Local Address(含冒号)
  if (RegExp(r'^(TCP|UDP|TCPV6|UDPV6)$').hasMatch(tokens[0]) &&
      tokens[1].contains(':')) {
    final proto = tokens[0].toLowerCase().startsWith('udp') ? 'udp' : 'tcp';
    final local = tokens[1];
    final remote = tokens[2];
    var state = '';
    String? pidToken;
    if (tokens.length >= 5) {
      state = normalizeState(tokens[3]);
      pidToken = tokens[4];
    } else if (tokens.length == 4) {
      pidToken = tokens[3];
      state = proto == 'udp' ? 'UNCONN' : '';
    }
    final process = _digitsRe.hasMatch(pidToken ?? '')
        ? SsProcess(name: '', pid: int.parse(pidToken!), fd: null)
        : null;
    final conn = _makeConn(
      format: OutputFormat.windows,
      line: lineNo,
      raw: raw,
      proto: proto,
      state: state.isNotEmpty ? state : (proto == 'udp' ? 'UNCONN' : ''),
      recvQ: 0,
      sendQ: 0,
      local: local,
      remote: remote,
      processes: process != null ? <SsProcess>[process] : <SsProcess>[],
    );
    return LineParse(format: OutputFormat.windows, conn: conn);
  }

  final first = tokens[0].toLowerCase();
  if (_protoSet.contains(first)) {
    // Linux netstat: 第二列是 Recv-Q 数字; ss: 第二列是 State
    if (_digitsRe.hasMatch(tokens[1])) return _parseNetstatLine(raw, lineNo);
    return _parseSsLine(raw, trimmed, lineNo);
  }

  // ss 不带 Netid 的输出: 首列即 State
  if (RegExp(r'^[A-Z][A-Z0-9-]*$').hasMatch(tokens[0]) &&
      _digitsRe.hasMatch(tokens[1])) {
    return _parseSsLine(raw, trimmed, lineNo);
  }
  return null;
}

LineParse? _parseSsLine(String raw, String trimmed, int lineNo) {
  var segment = '';
  var prefix = trimmed;
  final usersIdx = trimmed.indexOf('users:(');
  if (usersIdx >= 0) {
    prefix = trimmed.substring(0, usersIdx).trim();
    segment = trimmed.substring(usersIdx);
  }
  final parts = prefix.split(RegExp(r'\s+'));
  var proto = '';
  var offset = 0;
  if (_protoSet.contains(parts[0].toLowerCase())) {
    proto = parts[0].toLowerCase();
    offset = 1;
  }
  if (parts.length < offset + 5) return null;
  final stateRaw = parts[offset];
  final recv = parts[offset + 1];
  final send = parts[offset + 2];
  final local = parts[offset + 3];
  final remote = parts[offset + 4];
  if (!_digitsRe.hasMatch(recv) || !_digitsRe.hasMatch(send)) return null;
  final state = normalizeState(stateRaw);
  if (state.isEmpty) return null;
  if (proto.isEmpty) proto = state == 'UNCONN' ? 'udp' : 'tcp';
  final processes = _parseSsProcesses(segment);
  final conn = _makeConn(
    format: OutputFormat.ss,
    line: lineNo,
    raw: raw,
    proto: proto,
    state: state,
    recvQ: int.parse(recv),
    sendQ: int.parse(send),
    local: local,
    remote: remote,
    processes: processes,
  );
  return LineParse(format: OutputFormat.ss, conn: conn);
}

LineParse? _parseNetstatLine(String raw, int lineNo) {
  final tokens = raw.trim().split(RegExp(r'\s+'));
  if (tokens.length < 6) return null;
  final proto = tokens[0].toLowerCase();
  final recv = tokens[1];
  final send = tokens[2];
  final local = tokens[3];
  final remote = tokens[4];
  if (!_digitsRe.hasMatch(recv) || !_digitsRe.hasMatch(send)) return null;
  var state = '';
  var tail = tokens.sublist(5).join(' ');
  final maybeState = tokens[5].toUpperCase();
  if (_netstatStates.contains(maybeState)) {
    state = normalizeState(maybeState);
    tail = tokens.sublist(6).join(' ');
  } else if (proto.startsWith('udp')) {
    state = 'UNCONN';
  }
  final processes = _parsePidProgram(tail);
  final conn = _makeConn(
    format: OutputFormat.netstat,
    line: lineNo,
    raw: raw,
    proto: proto,
    state: state,
    recvQ: int.parse(recv),
    sendQ: int.parse(send),
    local: local,
    remote: remote,
    processes: processes,
  );
  return LineParse(format: OutputFormat.netstat, conn: conn);
}

/// 解析整段 ss / netstat 输出。
ParseResult parseOutput(String text) {
  final lines = text.replaceAll(RegExp(r'\r\n?'), '\n').split('\n');
  final connections = <SsConnection>[];
  var totalLines = 0;
  var skippedLines = 0;
  final counts = <String, int>{'ss': 0, 'netstat': 0, 'windows': 0};
  for (var i = 0; i < lines.length; i++) {
    final raw = lines[i];
    final trimmed = raw.trim();
    if (trimmed.isEmpty) continue;
    totalLines++;
    if (_isHeaderLine(trimmed)) continue;
    final parsed = parseLine(raw, i + 1);
    if (parsed == null) {
      skippedLines++;
      continue;
    }
    connections.add(parsed.conn);
    final key = parsed.format.wire;
    counts[key] = (counts[key] ?? 0) + 1;
  }
  var format = OutputFormat.empty;
  if (totalLines > 0) {
    if (connections.isEmpty) {
      format = OutputFormat.unknown;
    } else if (counts['windows']! >= counts['ss']! &&
        counts['windows']! >= counts['netstat']! &&
        counts['windows']! > 0) {
      format = OutputFormat.windows;
    } else if (counts['ss']! >= counts['netstat']!) {
      format = OutputFormat.ss;
    } else {
      format = OutputFormat.netstat;
    }
  }
  return ParseResult(
    format: format,
    connections: connections,
    totalLines: totalLines,
    skippedLines: skippedLines,
  );
}

/// 统计总连接数、监听端口数、已建立连接数、独立进程数与状态分布。
SsStats computeStats(List<SsConnection> connections) {
  final stateCounts = <String, int>{};
  final listenPorts = <String>{};
  final processes = <String>{};
  var established = 0;
  var udpCount = 0;
  var missingProcess = 0;
  for (final c in connections) {
    final state = c.state.isEmpty ? 'UNKNOWN' : c.state;
    stateCounts[state] = (stateCounts[state] ?? 0) + 1;
    if (c.state == 'LISTEN') {
      listenPorts.add(c.localPort != null ? '${c.localPort}' : c.localRaw);
    }
    if (c.state == 'ESTABLISHED') established++;
    if (c.proto.startsWith('udp')) udpCount++;
    if (c.pid == null) missingProcess++;
    if (c.pid != null) {
      processes.add('pid:${c.pid}');
    } else if (c.process.isNotEmpty) {
      processes.add('name:${c.process}');
    }
  }
  return SsStats(
    total: connections.length,
    listenPorts: listenPorts.length,
    established: established,
    uniqueProcesses: processes.length,
    udpCount: udpCount,
    missingProcess: missingProcess,
    stateCounts: stateCounts,
  );
}

/// 监听在通配地址且端口属于敏感服务的连接。
List<SsConnection> findExposed(List<SsConnection> connections) {
  return connections.where((c) {
    if (c.localPort == null) return false;
    if (!kSensitivePorts.containsKey(c.localPort)) return false;
    if (!isWildcardAddress(c.localAddress)) return false;
    return c.state == 'LISTEN' || c.proto.startsWith('udp');
  }).toList();
}

/// 分析常见问题与暴露风险。
List<SsRisk> analyzeRisks(List<SsConnection> connections, [SsStats? stats]) {
  final st = stats ?? computeStats(connections);
  final risks = <SsRisk>[];

  final seenExposed = <String>{};
  for (final c in findExposed(connections)) {
    final key = '${c.localAddress}:${c.localPort}';
    if (seenExposed.contains(key)) continue;
    seenExposed.add(key);
    final service = kSensitivePorts[c.localPort]!;
    risks.add(
      SsRisk(
        level: RiskLevel.high,
        text: '端口 {port}（{service}）监听在通配地址 {addr}，对全网暴露；建议只绑定 127.0.0.1 或通过防火墙、安全组限制来源',
        vars: <String, Object?>{
          'port': c.localPort,
          'service': service,
          'addr': c.localAddress,
        },
      ),
    );
  }

  final listenBacklog = connections
      .where((c) => c.state == 'LISTEN' && c.recvQ > 0)
      .toList();
  if (listenBacklog.isNotEmpty) {
    final ports = <int>{
      for (final c in listenBacklog)
        if (c.localPort != null) c.localPort!,
    }.toList();
    risks.add(
      SsRisk(
        level: RiskLevel.medium,
        text: '检测到 {n} 个 LISTEN 连接 Recv-Q 非空（端口 {ports}）：accept 队列有积压，请检查对应服务是否阻塞或 worker 不足',
        vars: <String, Object?>{
          'n': listenBacklog.length,
          'ports': ports.isNotEmpty ? ports.join(', ') : '-',
        },
      ),
    );
  }

  final closeWait = connections.where((c) => c.state == 'CLOSE-WAIT').toList();
  if (closeWait.isNotEmpty) {
    risks.add(
      SsRisk(
        level: RiskLevel.medium,
        text: '检测到 {n} 个 CLOSE-WAIT 连接：本端未调用 close()，持续堆积会耗尽文件描述符，请定位进程并修复代码',
        vars: <String, Object?>{'n': closeWait.length},
      ),
    );
  }

  final timeWait = connections.where((c) => c.state == 'TIME-WAIT').toList();
  if (timeWait.length >= kTimeWaitWarn) {
    risks.add(
      SsRisk(
        level: RiskLevel.medium,
        text: '检测到 {n} 个 TIME-WAIT 连接：短连接过多可能耗尽本地端口，建议启用长连接复用或调整 tcp_tw_reuse',
        vars: <String, Object?>{'n': timeWait.length},
      ),
    );
  }

  final backlog = connections
      .where(
        (c) =>
            c.state != 'LISTEN' &&
            (c.recvQ >= kQueueBacklogWarn || c.sendQ >= kQueueBacklogWarn),
      )
      .toList();
  if (backlog.isNotEmpty) {
    risks.add(
      SsRisk(
        level: RiskLevel.medium,
        text: '检测到 {n} 个连接队列积压（Recv-Q 或 Send-Q ≥ {threshold} 字节）：应用读取慢或网络拥塞，请结合 ss -ti 排查',
        vars: <String, Object?>{
          'n': backlog.length,
          'threshold': kQueueBacklogWarn,
        },
      ),
    );
  }

  if (st.missingProcess > 0) {
    risks.add(
      SsRisk(
        level: RiskLevel.low,
        text: '有 {n} 条连接缺少进程信息：输出进程名与 PID 需要 root 或 CAP_NET_ADMIN 权限，请用 sudo ss -tulnp 或 sudo netstat -tunlp 重新采集',
        vars: <String, Object?>{'n': st.missingProcess},
      ),
    );
  }

  return risks;
}

RiskLevel overallRiskLevel(List<SsRisk> risks) {
  if (risks.any((r) => r.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((r) => r.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}

const Map<RiskLevel, String> kRiskLabel = <RiskLevel, String>{
  RiskLevel.high: '高',
  RiskLevel.medium: '中',
  RiskLevel.low: '低',
};

/// 校验输入文本, 返回中文错误列表。
List<String> validateInput(String text) {
  if (text.trim().isEmpty) return <String>['请粘贴 ss 或 netstat 输出'];
  final parsed = parseOutput(text);
  if (parsed.format == OutputFormat.empty) {
    return <String>['请粘贴 ss 或 netstat 输出'];
  }
  if (parsed.connections.isEmpty) {
    return <String>['未识别到有效的连接记录，请确认粘贴的是 ss 或 netstat 输出'];
  }
  return <String>[];
}

/// 按状态与关键字过滤连接。
List<SsConnection> filterConnections(
  List<SsConnection> connections,
  String stateFilter,
  String query,
) {
  final q = query.trim().toLowerCase();
  return connections.where((c) {
    if (stateFilter == 'UDP') {
      if (!c.proto.startsWith('udp')) return false;
    } else if (stateFilter != 'ALL' && c.state != stateFilter) {
      return false;
    }
    if (q.isEmpty) return true;
    final hay = <String>[
      c.localAddress,
      c.localPort != null ? '${c.localPort}' : '',
      c.remoteAddress,
      c.remotePort != null ? '${c.remotePort}' : '',
      c.process,
      c.pid != null ? '${c.pid}' : '',
      ...c.pidList.map((p) => '$p'),
    ].join(' ').toLowerCase();
    return hay.contains(q);
  }).toList();
}

/// 生成连接明细 TSV（表头 + 每行一条）。
String buildTsv(List<SsConnection> connections) {
  const header = <String>[
    '协议',
    '状态',
    '本地地址',
    '本地端口',
    '远端地址',
    '远端端口',
    'Recv-Q',
    'Send-Q',
    '进程',
    'PID',
  ];
  final rows = connections.map((c) {
    return <String>[
      c.proto,
      c.state,
      c.localAddress,
      c.localPort != null ? '${c.localPort}' : '*',
      c.remoteAddress,
      c.remotePort != null ? '${c.remotePort}' : '*',
      '${c.recvQ}',
      '${c.sendQ}',
      c.process.isNotEmpty ? c.process : '-',
      c.pidList.isNotEmpty ? c.pidList.join(',') : '-',
    ].join('\t');
  });
  return <String>[header.join('\t'), ...rows].join('\n');
}

/// 针对选中连接生成排查命令。
String buildTroubleshootCommands(SsConnection conn) {
  final port = conn.localPort != null ? '${conn.localPort}' : '<端口>';
  final lines = <String>[];
  lines.add('# 1. 按端口与状态过滤（ss）');
  if (conn.state == 'LISTEN') {
    lines.add("ss -lntp 'sport = :$port'");
  } else if (conn.state.isNotEmpty && conn.state != 'UNCONN') {
    lines.add(
      "ss -tanp state ${conn.state.toLowerCase()} '( sport = :$port or dport = :$port )'",
    );
  } else {
    lines.add("ss -tanp '( sport = :$port or dport = :$port )'");
  }
  if (conn.state == 'CLOSE-WAIT') {
    lines.add(
      "ss -tanp state close-wait '( sport = :$port or dport = :$port )'",
    );
  }
  lines.add('# 2. 查哪个进程占用端口（lsof）');
  lines.add('lsof -i :$port -nP');
  if (conn.pid != null) {
    lines.add('# 3. 定位进程与可执行文件（ps 与 /proc）');
    lines.add('ps -fp ${conn.pid}');
    lines.add('ls -l /proc/${conn.pid}/exe');
  } else {
    lines.add('# 3. 输出缺少 PID：请用 sudo 重新采集，或按进程名查找');
  }
  if (conn.process.isNotEmpty) {
    lines.add('# 4. 按进程名查找（pgrep）');
    lines.add("pgrep -a '${conn.process}'");
  }
  lines.add('# 5. 确认异常后再停止进程（先确认业务影响）');
  if (conn.pid != null) {
    lines.add('sudo kill -15 ${conn.pid}');
  } else if (conn.process.isNotEmpty) {
    lines.add("pkill -15 -x '${conn.process}'");
  } else {
    lines.add('# 缺少 PID 与进程名，无法自动生成停止命令');
  }
  return lines.join('\n');
}
