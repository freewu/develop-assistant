// 端口规划表生成: 端口规划条目解析、校验、冲突检测、风险提醒与 Markdown/CSV/核对命令生成

enum PortProtocol { tcp, udp, both }

enum PortExpose { localhost, internal, public }

enum PortIssueLevel { error, warning }

enum ParsePortError { empty, format, range, order }

class PortRow {
  const PortRow({
    required this.id,
    required this.service,
    required this.protocol,
    required this.port,
    required this.node,
    required this.expose,
    required this.note,
  });

  final String id;
  final String service;
  final PortProtocol protocol;
  final String port;
  final String node;
  final PortExpose expose;
  final String note;

  PortRow copyWith({
    String? id,
    String? service,
    PortProtocol? protocol,
    String? port,
    String? node,
    PortExpose? expose,
    String? note,
  }) {
    return PortRow(
      id: id ?? this.id,
      service: service ?? this.service,
      protocol: protocol ?? this.protocol,
      port: port ?? this.port,
      node: node ?? this.node,
      expose: expose ?? this.expose,
      note: note ?? this.note,
    );
  }
}

class PortRowSeed {
  const PortRowSeed({
    required this.service,
    required this.protocol,
    required this.port,
    required this.node,
    required this.expose,
    required this.note,
  });

  final String service;
  final PortProtocol protocol;
  final String port;
  final String node;
  final PortExpose expose;
  final String note;
}

class PortIssue {
  const PortIssue({required this.level, required this.text, this.vars});

  final PortIssueLevel level;
  final String text;
  final Map<String, Object>? vars;
}

class ParsedPort {
  const ParsedPort(this.start, this.end);

  final int start;
  final int end;
}

class ParsePortResult {
  const ParsePortResult.ok(ParsedPort this.range) : ok = true, code = null;

  const ParsePortResult.fail(ParsePortError this.code)
    : ok = false,
      range = null;

  final bool ok;
  final ParsedPort? range;
  final ParsePortError? code;
}

class PortSummary {
  const PortSummary({
    required this.entries,
    required this.totalPorts,
    required this.publicEntries,
    required this.errorCount,
    required this.warningCount,
  });

  final int entries;
  final int totalPorts;
  final int publicEntries;
  final int errorCount;
  final int warningCount;
}

class PortPreset {
  const PortPreset({
    required this.key,
    required this.label,
    required this.desc,
    required this.rows,
  });

  final String key;
  final String label;
  final String desc;
  final List<PortRowSeed> rows;
}

const Map<PortProtocol, String> kProtocolLabel = <PortProtocol, String>{
  PortProtocol.tcp: 'TCP',
  PortProtocol.udp: 'UDP',
  PortProtocol.both: 'TCP+UDP',
};

const Map<PortExpose, String> kExposeLabel = <PortExpose, String>{
  PortExpose.localhost: '仅本机',
  PortExpose.internal: '内网',
  PortExpose.public: '公网',
};

/// Linux 默认临时端口范围与「过大端口范围」阈值。
const int kEphemeralStart = 32768;
const int kEphemeralEnd = 60999;
const int kLargeRangePorts = 1024;
const int kPublicLargeRangePorts = 100;

/// 公网暴露时需要重点提示的高危端口。
const Map<int, String> kHighRiskPorts = <int, String>{
  21: 'FTP',
  23: 'Telnet',
  445: 'SMB',
  2375: 'Docker',
  2379: 'etcd',
  2380: 'etcd',
  3306: 'MySQL',
  3389: 'RDP',
  5432: 'PostgreSQL',
  5672: 'RabbitMQ',
  5900: 'VNC',
  6379: 'Redis',
  6443: 'Kubernetes API',
  9200: 'Elasticsearch',
  9300: 'Elasticsearch',
  10250: 'Kubelet',
  15672: 'RabbitMQ',
  27017: 'MongoDB',
};

const List<PortRowSeed> _kWebRows = <PortRowSeed>[
  PortRowSeed(
    service: 'Nginx HTTP',
    protocol: PortProtocol.tcp,
    port: '80',
    node: '*',
    expose: PortExpose.public,
    note: '对外 Web 访问，可跳转 HTTPS',
  ),
  PortRowSeed(
    service: 'Nginx HTTPS',
    protocol: PortProtocol.tcp,
    port: '443',
    node: '*',
    expose: PortExpose.public,
    note: '对外 HTTPS 服务',
  ),
  PortRowSeed(
    service: 'SSH',
    protocol: PortProtocol.tcp,
    port: '22',
    node: '*',
    expose: PortExpose.internal,
    note: '运维登录，建议限制堡垒机/办公网',
  ),
  PortRowSeed(
    service: '应用服务',
    protocol: PortProtocol.tcp,
    port: '8080',
    node: 'app-*',
    expose: PortExpose.internal,
    note: '后端应用监听，由 Nginx 反向代理',
  ),
  PortRowSeed(
    service: '健康检查',
    protocol: PortProtocol.tcp,
    port: '9000',
    node: 'app-*',
    expose: PortExpose.localhost,
    note: '应用健康检查 / 指标端口',
  ),
];

const List<PortPreset> kPortPresets = <PortPreset>[
  PortPreset(
    key: 'web',
    label: 'Web 应用基础',
    desc: 'Nginx 80/443 + SSH + 应用 8080',
    rows: _kWebRows,
  ),
  PortPreset(
    key: 'database',
    label: '数据库服务器',
    desc: 'MySQL / Redis / PostgreSQL + 监控端口',
    rows: <PortRowSeed>[
      PortRowSeed(
        service: 'MySQL',
        protocol: PortProtocol.tcp,
        port: '3306',
        node: 'db-*',
        expose: PortExpose.internal,
        note: '业务数据库，仅允许应用网段访问',
      ),
      PortRowSeed(
        service: 'Redis',
        protocol: PortProtocol.tcp,
        port: '6379',
        node: 'db-*',
        expose: PortExpose.internal,
        note: '缓存服务，建议设置密码并绑定内网',
      ),
      PortRowSeed(
        service: 'PostgreSQL',
        protocol: PortProtocol.tcp,
        port: '5432',
        node: 'db-*',
        expose: PortExpose.internal,
        note: '业务数据库，按需放开给指定应用',
      ),
      PortRowSeed(
        service: '主机监控指标',
        protocol: PortProtocol.tcp,
        port: '9100',
        node: 'db-*',
        expose: PortExpose.internal,
        note: 'node_exporter 指标采集端口',
      ),
      PortRowSeed(
        service: '数据库监控指标',
        protocol: PortProtocol.tcp,
        port: '9104',
        node: 'db-*',
        expose: PortExpose.internal,
        note: 'mysqld_exporter 指标采集端口',
      ),
    ],
  ),
  PortPreset(
    key: 'kubernetes',
    label: 'Kubernetes 节点',
    desc: 'apiserver / etcd / kubelet / NodePort',
    rows: <PortRowSeed>[
      PortRowSeed(
        service: 'Kubernetes API Server',
        protocol: PortProtocol.tcp,
        port: '6443',
        node: 'cp-*',
        expose: PortExpose.internal,
        note: 'kube-apiserver，仅控制面与节点访问',
      ),
      PortRowSeed(
        service: 'etcd 客户端',
        protocol: PortProtocol.tcp,
        port: '2379',
        node: 'cp-*',
        expose: PortExpose.internal,
        note: 'etcd 客户端与健康检查端口',
      ),
      PortRowSeed(
        service: 'etcd 对等通信',
        protocol: PortProtocol.tcp,
        port: '2380',
        node: 'cp-*',
        expose: PortExpose.internal,
        note: 'etcd 节点间数据同步端口',
      ),
      PortRowSeed(
        service: 'Kubelet API',
        protocol: PortProtocol.tcp,
        port: '10250',
        node: 'node-*',
        expose: PortExpose.internal,
        note: 'kubelet API，仅控制面访问',
      ),
      PortRowSeed(
        service: 'NodePort 服务',
        protocol: PortProtocol.tcp,
        port: '30000-32767',
        node: 'node-*',
        expose: PortExpose.internal,
        note: 'Kubernetes NodePort 端口范围',
      ),
    ],
  ),
  PortPreset(
    key: 'middleware',
    label: '中间件集群',
    desc: 'RabbitMQ / Kafka / ZooKeeper / Elasticsearch',
    rows: <PortRowSeed>[
      PortRowSeed(
        service: 'RabbitMQ AMQP',
        protocol: PortProtocol.tcp,
        port: '5672',
        node: 'mq-*',
        expose: PortExpose.internal,
        note: 'AMQP 协议端口，供业务应用连接',
      ),
      PortRowSeed(
        service: 'RabbitMQ 管理台',
        protocol: PortProtocol.tcp,
        port: '15672',
        node: 'mq-*',
        expose: PortExpose.internal,
        note: '管理界面，建议限制管理网段',
      ),
      PortRowSeed(
        service: 'Kafka Broker',
        protocol: PortProtocol.tcp,
        port: '9092',
        node: 'kafka-*',
        expose: PortExpose.internal,
        note: 'Kafka 客户端接入端口',
      ),
      PortRowSeed(
        service: 'ZooKeeper 客户端',
        protocol: PortProtocol.tcp,
        port: '2181',
        node: 'zk-*',
        expose: PortExpose.internal,
        note: 'ZooKeeper 客户端端口',
      ),
      PortRowSeed(
        service: 'Elasticsearch HTTP',
        protocol: PortProtocol.tcp,
        port: '9200',
        node: 'es-*',
        expose: PortExpose.internal,
        note: 'REST 接口，禁止公网暴露',
      ),
      PortRowSeed(
        service: 'Elasticsearch 传输',
        protocol: PortProtocol.tcp,
        port: '9300',
        node: 'es-*',
        expose: PortExpose.internal,
        note: '节点间传输端口',
      ),
    ],
  ),
  PortPreset(
    key: 'monitor',
    label: '监控与运维',
    desc: 'Prometheus / Grafana / Loki / Exporters',
    rows: <PortRowSeed>[
      PortRowSeed(
        service: 'Prometheus',
        protocol: PortProtocol.tcp,
        port: '9090',
        node: 'mon-*',
        expose: PortExpose.internal,
        note: 'Prometheus 服务与 Web 界面',
      ),
      PortRowSeed(
        service: 'Grafana',
        protocol: PortProtocol.tcp,
        port: '3000',
        node: 'mon-*',
        expose: PortExpose.internal,
        note: 'Grafana 可视化面板',
      ),
      PortRowSeed(
        service: 'Loki HTTP',
        protocol: PortProtocol.tcp,
        port: '3100',
        node: 'mon-*',
        expose: PortExpose.internal,
        note: 'Loki 日志写入与查询接口',
      ),
      PortRowSeed(
        service: '节点指标采集',
        protocol: PortProtocol.tcp,
        port: '9100',
        node: 'node-*',
        expose: PortExpose.internal,
        note: 'node_exporter 主机指标',
      ),
      PortRowSeed(
        service: 'Alertmanager',
        protocol: PortProtocol.tcp,
        port: '9093',
        node: 'mon-*',
        expose: PortExpose.internal,
        note: '告警通知与去重',
      ),
    ],
  ),
];

List<PortRow> _withIds(List<PortRowSeed> rows, String prefix) {
  return <PortRow>[
    for (var i = 0; i < rows.length; i++)
      PortRow(
        id: '$prefix-${i + 1}',
        service: rows[i].service,
        protocol: rows[i].protocol,
        port: rows[i].port,
        node: rows[i].node,
        expose: rows[i].expose,
        note: rows[i].note,
      ),
  ];
}

final List<PortRow> kDefaultPortRows = _withIds(kPortPresets[0].rows, 'web');

/// 按预设 key 生成端口规划行（找不到时回退到第一个预设）。
List<PortRow> rowsFromPreset(String key) {
  final preset = kPortPresets.firstWhere(
    (p) => p.key == key,
    orElse: () => kPortPresets[0],
  );
  return _withIds(preset.rows, preset.key);
}

int _rowSeq = 0;

/// 新建一行空白端口记录。
PortRow createEmptyRow() {
  _rowSeq += 1;
  return PortRow(
    id: 'custom-$_rowSeq',
    service: '',
    protocol: PortProtocol.tcp,
    port: '',
    node: '*',
    expose: PortExpose.internal,
    note: '',
  );
}

/// 解析端口/端口范围: 支持 8080 与 30000-32767。
ParsePortResult parsePortRange(String input) {
  final raw = input.trim().replaceAll(RegExp(r'\s+'), '');
  if (raw.isEmpty) return const ParsePortResult.fail(ParsePortError.empty);
  final m = RegExp(r'^(\d+)(?:-(\d+))?$').firstMatch(raw);
  if (m == null) return const ParsePortResult.fail(ParsePortError.format);
  final start = int.tryParse(m.group(1)!);
  final end = m.group(2) == null ? start : int.tryParse(m.group(2)!);
  if (start == null ||
      end == null ||
      start < 1 ||
      start > 65535 ||
      end < 1 ||
      end > 65535) {
    return const ParsePortResult.fail(ParsePortError.range);
  }
  if (start > end) return const ParsePortResult.fail(ParsePortError.order);
  return ParsePortResult.ok(ParsedPort(start, end));
}

/// 节点归一化: 留空或 * 均视为所有节点。
String normalizeNode(String node) {
  final n = node.trim();
  return n.isEmpty || n == '*' ? '*' : n;
}

List<PortProtocol> _protocolList(PortProtocol p) {
  if (p == PortProtocol.both) {
    return const <PortProtocol>[PortProtocol.tcp, PortProtocol.udp];
  }
  return <PortProtocol>[p];
}

String? _protocolOverlapLabel(PortProtocol a, PortProtocol b) {
  final shared = _protocolList(a)
      .where((p) => _protocolList(b).contains(p))
      .toList();
  if (shared.isEmpty) return null;
  if (shared.length == 2) return 'TCP+UDP';
  return shared.first == PortProtocol.tcp ? 'TCP' : 'UDP';
}

String _escapeRegex(String s) =>
    s.replaceAllMapped(RegExp(r'[.+?^${}()|[\]\\]'), (m) => '\\${m[0]}');

bool _patternOverlap(String a, String b) {
  if (a == b) return true;
  RegExp toRe(String p) =>
      RegExp('^${p.split('*').map(_escapeRegex).join('.*')}\$');
  if (a.contains('*') && toRe(a).hasMatch(b)) return true;
  if (b.contains('*') && toRe(b).hasMatch(a)) return true;
  return false;
}

/// 判断两个节点是否可能重叠（* 与任意节点重叠）。
bool nodesConflict(String a, String b) {
  final na = normalizeNode(a);
  final nb = normalizeNode(b);
  if (na == '*' || nb == '*') return true;
  return _patternOverlap(na, nb);
}

bool _rangesOverlap(ParsedPort a, ParsedPort b) {
  return a.start <= b.end && b.start <= a.end;
}

String _displayService(PortRow row) {
  final s = row.service.trim();
  return s.isEmpty ? '未命名' : s;
}

String _conflictNodeLabel(String a, String b) {
  final na = normalizeNode(a);
  final nb = normalizeNode(b);
  if (na == nb) return na;
  if (na == '*') return nb;
  if (nb == '*') return na;
  return '$na / $nb';
}

/// 校验端口规划（错误级）: 必填、端口格式与范围、同节点同协议端口冲突。
List<PortIssue> validatePortPlan(List<PortRow> rows) {
  final issues = <PortIssue>[];
  if (rows.isEmpty) {
    issues.add(
      const PortIssue(level: PortIssueLevel.error, text: '至少需要保留一条端口规划记录'),
    );
    return issues;
  }
  final parsed = <ParsedPort?>[];
  for (var idx = 0; idx < rows.length; idx++) {
    final row = rows[idx];
    final rowNo = idx + 1;
    final svc = _displayService(row);
    if (row.service.trim().isEmpty) {
      issues.add(
        PortIssue(
          level: PortIssueLevel.error,
          text: '第 {row} 行：服务 / 组件名称不能为空',
          vars: <String, Object>{'row': rowNo},
        ),
      );
    }
    final res = parsePortRange(row.port);
    if (!res.ok) {
      parsed.add(null);
      final code = res.code;
      if (code == ParsePortError.empty) {
        issues.add(
          PortIssue(
            level: PortIssueLevel.error,
            text: '第 {row} 行（{svc}）：端口不能为空',
            vars: <String, Object>{'row': rowNo, 'svc': svc},
          ),
        );
      } else if (code == ParsePortError.format) {
        issues.add(
          PortIssue(
            level: PortIssueLevel.error,
            text: '第 {row} 行（{svc}）：端口格式无效，仅支持单端口（如 8080）或范围（如 30000-32767）',
            vars: <String, Object>{'row': rowNo, 'svc': svc},
          ),
        );
      } else if (code == ParsePortError.range) {
        issues.add(
          PortIssue(
            level: PortIssueLevel.error,
            text: '第 {row} 行（{svc}）：端口范围必须在 1–65535 之间',
            vars: <String, Object>{'row': rowNo, 'svc': svc},
          ),
        );
      } else {
        issues.add(
          PortIssue(
            level: PortIssueLevel.error,
            text: '第 {row} 行（{svc}）：起始端口不能大于结束端口',
            vars: <String, Object>{'row': rowNo, 'svc': svc},
          ),
        );
      }
      continue;
    }
    parsed.add(res.range);
  }

  for (var i = 0; i < rows.length; i++) {
    final ra = parsed[i];
    if (ra == null) continue;
    for (var j = i + 1; j < rows.length; j++) {
      final rb = parsed[j];
      if (rb == null) continue;
      final a = rows[i];
      final b = rows[j];
      final proto = _protocolOverlapLabel(a.protocol, b.protocol);
      if (proto == null) continue;
      if (!_rangesOverlap(ra, rb)) continue;
      if (!nodesConflict(a.node, b.node)) continue;
      issues.add(
        PortIssue(
          level: PortIssueLevel.error,
          text: '端口冲突：节点 {node} 上的 {proto} 端口 {portA} 与 {portB} 重叠（{svcA} 与 {svcB}）',
          vars: <String, Object>{
            'node': _conflictNodeLabel(a.node, b.node),
            'proto': proto,
            'portA': a.port.trim(),
            'portB': b.port.trim(),
            'svcA': _displayService(a),
            'svcB': _displayService(b),
          },
        ),
      );
    }
  }
  return issues;
}

bool _rangeCovers(ParsedPort range, int start, int end) {
  return range.start <= end && range.start != 0 && range.end >= start;
}

/// 检查规划风险（警告级）: 特权端口、临时端口重叠、过大范围、公网高危端口与公网 SSH 等。
List<PortIssue> checkPortWarnings(List<PortRow> rows) {
  final issues = <PortIssue>[];
  final valid = <({PortRow row, ParsedPort range})>[];
  for (final row in rows) {
    final res = parsePortRange(row.port);
    if (res.ok) {
      valid.add((row: row, range: res.range!));
    }
  }

  final privileged = valid.where((x) => x.range.start <= 1023).toList();
  if (privileged.isNotEmpty) {
    final list = privileged
        .map((x) => '${_displayService(x.row)}（${x.row.port.trim()}）')
        .join('、');
    issues.add(
      PortIssue(
        level: PortIssueLevel.warning,
        text: '包含 1–1023 特权端口：{list}；非 root 或未授予 CAP_NET_BIND_SERVICE 的进程无法监听。',
        vars: <String, Object>{'list': list},
      ),
    );
  }

  final ephemeral = valid
      .where((x) => _rangeCovers(x.range, kEphemeralStart, kEphemeralEnd))
      .toList();
  if (ephemeral.isNotEmpty) {
    final list = ephemeral
        .map((x) => '${_displayService(x.row)}（${x.row.port.trim()}）')
        .join('、');
    issues.add(
      PortIssue(
        level: PortIssueLevel.warning,
        text: '端口范围与 Linux 默认临时端口范围 32768–60999 重叠：{list}；服务监听端口尽量避开该区间，或调整 net.ipv4.ip_local_port_range。',
        vars: <String, Object>{'list': list},
      ),
    );
  }

  for (final x in valid) {
    final count = x.range.end - x.range.start + 1;
    if (count > kLargeRangePorts) {
      issues.add(
        PortIssue(
          level: PortIssueLevel.warning,
          text: '{svc}（{port}）覆盖 {count} 个端口，端口范围过大，建议按实际需要缩小范围。',
          vars: <String, Object>{
            'svc': _displayService(x.row),
            'port': x.row.port.trim(),
            'count': count,
          },
        ),
      );
    }
  }

  final publicRows = valid
      .where((x) => x.row.expose == PortExpose.public)
      .toList();
  if (publicRows.isNotEmpty) {
    final risky = <String>[];
    for (final x in publicRows) {
      final hit = <String>[];
      for (final entry in kHighRiskPorts.entries) {
        final port = entry.key;
        if (x.range.start <= port && x.range.end >= port) {
          hit.add('${entry.value}（$port）');
        }
      }
      if (hit.isNotEmpty) {
        risky.add('${_displayService(x.row)}（${hit.join('、')}）');
      }
    }
    if (risky.isNotEmpty) {
      issues.add(
        PortIssue(
          level: PortIssueLevel.warning,
          text: '公网暴露高危端口：{list}；生产建议仅暴露必要的 80/443 等入口，数据面与管理端口收敛到内网或通过 VPN/跳板机访问。',
          vars: <String, Object>{'list': risky.join('；')},
        ),
      );
    }

    final ssh = publicRows
        .where((x) => x.range.start <= 22 && x.range.end >= 22)
        .toList();
    if (ssh.isNotEmpty) {
      final list = ssh
          .map((x) => '${_displayService(x.row)}（${x.row.port.trim()}）')
          .join('、');
      issues.add(
        PortIssue(
          level: PortIssueLevel.warning,
          text: '公网暴露 SSH（22）：{list}；建议限制来源 IP 或改用堡垒机登录。',
          vars: <String, Object>{'list': list},
        ),
      );
    }

    for (final x in publicRows) {
      final count = x.range.end - x.range.start + 1;
      if (count > kPublicLargeRangePorts) {
        issues.add(
          PortIssue(
            level: PortIssueLevel.warning,
            text: '公网暴露大范围端口：{svc}（{port}，共 {count} 个端口），建议仅放行必要端口。',
            vars: <String, Object>{
              'svc': _displayService(x.row),
              'port': x.row.port.trim(),
              'count': count,
            },
          ),
        );
      }
    }
  }

  return issues;
}

/// 规划概览统计。
PortSummary summarizePortPlan(List<PortRow> rows) {
  var totalPorts = 0;
  for (final row in rows) {
    final res = parsePortRange(row.port);
    if (res.ok) totalPorts += res.range!.end - res.range!.start + 1;
  }
  final errors = validatePortPlan(rows);
  final warnings = checkPortWarnings(rows);
  return PortSummary(
    entries: rows.length,
    totalPorts: totalPorts,
    publicEntries: rows.where((r) => r.expose == PortExpose.public).length,
    errorCount: errors.length,
    warningCount: warnings.length,
  );
}

String _escapeMdCell(String value) {
  return value.replaceAll(RegExp(r'\r?\n'), ' ').replaceAll('|', '\\|').trim();
}

/// 生成 Markdown 表格。
String buildMarkdownTable(List<PortRow> rows) {
  final lines = <String>[];
  lines.add('# 端口规划表');
  lines.add('| 服务 / 组件 | 协议 | 端口 / 范围 | 节点 / 主机 | 暴露范围 | 用途说明 |');
  lines.add('| --- | --- | --- | --- | --- | --- |');
  for (final row in rows) {
    final cells = <String>[
      _escapeMdCell(row.service),
      kProtocolLabel[row.protocol]!,
      _escapeMdCell(row.port),
      normalizeNode(row.node),
      kExposeLabel[row.expose]!,
      _escapeMdCell(row.note),
    ];
    lines.add('| ${cells.join(' | ')} |');
  }
  return lines.join('\n');
}

String _escapeCsvCell(String value) {
  final v = value.replaceAll(RegExp(r'\r?\n'), ' ');
  return RegExp(r'[",]').hasMatch(v) ? '"${v.replaceAll('"', '""')}"' : v;
}

/// 生成 CSV（逗号与引号已转义，可直接导入 Excel）。
String buildCsv(List<PortRow> rows) {
  final lines = <String>[];
  lines.add('服务 / 组件,协议,端口 / 范围,节点 / 主机,暴露范围,用途说明');
  for (final row in rows) {
    final cells = <String>[
      row.service.trim(),
      kProtocolLabel[row.protocol]!,
      row.port.trim(),
      normalizeNode(row.node),
      kExposeLabel[row.expose]!,
      row.note.trim(),
    ];
    lines.add(cells.map(_escapeCsvCell).join(','));
  }
  return lines.join('\n');
}

/// 生成端口核对命令（ss / lsof / fuser / 防火墙 / nc / nmap）。
String buildCheckCommands(List<PortRow> rows) {
  final lines = <String>[];
  lines.add('# 端口核对命令（请在目标主机或可访问目标主机的环境中按最小权限执行）');
  lines.add('# 1. 查看实际监听端口（ss）');
  lines.add('ss -tulnp');

  final valid = <({PortRow row, ParsedPort range})>[];
  for (final row in rows) {
    final res = parsePortRange(row.port);
    if (res.ok) {
      valid.add((row: row, range: res.range!));
    }
  }

  final singlePorts = <String>{};
  for (final x in valid) {
    if (x.range.start == x.range.end) {
      singlePorts.add('${x.range.start}');
    }
  }
  final singleList = singlePorts.toList();
  if (singleList.isNotEmpty) {
    lines.add('# 仅过滤规划中涉及的端口');
    lines.add("ss -tulnp | grep -E ':(${singleList.join('|')})\\b'");
  }

  lines.add('# 2. 查看指定端口占用进程（lsof / fuser）');
  final seen = <String>{};
  for (final x in valid) {
    final port = x.row.port.trim();
    final protos = _protocolList(x.row.protocol);
    for (final proto in protos) {
      final cmd = proto == PortProtocol.tcp
          ? 'lsof -nP -iTCP:$port -sTCP:LISTEN'
          : 'lsof -nP -iUDP:$port';
      if (!seen.contains(cmd)) {
        seen.add(cmd);
        lines.add(cmd);
      }
    }
  }
  final tcpSingles = singleList;
  if (tcpSingles.isNotEmpty) {
    lines.add('fuser -vn tcp ${tcpSingles.join(' ')}');
  }

  lines.add('# 3. 核对防火墙与安全组放行规则');
  lines.add('firewall-cmd --list-all');
  lines.add('ufw status verbose');
  lines.add('nft list ruleset');
  lines.add('iptables -S');
  lines.add(
    '# 云服务器需同时核对安全组 / 网络 ACL；Kubernetes 需核对 Service、NodePort、NetworkPolicy 与负载均衡监听',
  );

  lines.add('# 4. 外部连通性验证（将 <目标主机> 替换为实际地址）');
  for (final p in singleList) {
    lines.add('nc -zv <目标主机> $p');
  }
  final nmapPorts = <String>{};
  for (final r in rows) {
    final p = r.port.trim();
    if (p.isNotEmpty) nmapPorts.add(p);
  }
  if (nmapPorts.isNotEmpty) {
    lines.add('nmap -Pn -p ${nmapPorts.join(',')} <目标主机>');
  }
  return lines.join('\n');
}
