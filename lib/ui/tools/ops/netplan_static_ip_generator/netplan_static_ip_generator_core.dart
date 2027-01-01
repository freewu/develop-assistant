// netplan 静态 IP 配置生成: 表单化生成 Ubuntu / Debian Netplan YAML,
// 附校验、风险提示与部署命令。纯 Dart 逻辑，不依赖 Flutter。

enum NetplanRenderer {
  unspecified(''),
  networkd('networkd'),
  networkManager('NetworkManager');

  const NetplanRenderer(this.wire);

  final String wire;

  static NetplanRenderer fromWire(String v) =>
      NetplanRenderer.values.firstWhere(
        (e) => e.wire == v,
        orElse: () => NetplanRenderer.unspecified,
      );
}

enum IpFamily {
  v4(4),
  v6(6);

  const IpFamily(this.bits);

  final int bits;

  String get wire => '$bits';
}

enum RiskLevel { high, medium, low }

class NetplanRouteInput {
  const NetplanRouteInput({
    required this.id,
    required this.ifaceId,
    required this.to,
    required this.via,
    required this.metric,
  });

  final String id;
  final String ifaceId;
  final String to;
  final String via;
  final String metric;

  NetplanRouteInput copyWith({
    String? id,
    String? ifaceId,
    String? to,
    String? via,
    String? metric,
  }) {
    return NetplanRouteInput(
      id: id ?? this.id,
      ifaceId: ifaceId ?? this.ifaceId,
      to: to ?? this.to,
      via: via ?? this.via,
      metric: metric ?? this.metric,
    );
  }
}

class NetplanIfaceInput {
  const NetplanIfaceInput({
    required this.id,
    required this.name,
    required this.mac,
    required this.mtu,
    required this.optional,
    required this.addresses,
    required this.gateway,
    required this.gatewayMetric,
    required this.dns,
    required this.dnsSearch,
  });

  final String id;
  final String name;
  final String mac;
  final String mtu;
  final bool optional;
  final String addresses;
  final String gateway;
  final String gatewayMetric;
  final String dns;
  final String dnsSearch;

  NetplanIfaceInput copyWith({
    String? id,
    String? name,
    String? mac,
    String? mtu,
    bool? optional,
    String? addresses,
    String? gateway,
    String? gatewayMetric,
    String? dns,
    String? dnsSearch,
  }) {
    return NetplanIfaceInput(
      id: id ?? this.id,
      name: name ?? this.name,
      mac: mac ?? this.mac,
      mtu: mtu ?? this.mtu,
      optional: optional ?? this.optional,
      addresses: addresses ?? this.addresses,
      gateway: gateway ?? this.gateway,
      gatewayMetric: gatewayMetric ?? this.gatewayMetric,
      dns: dns ?? this.dns,
      dnsSearch: dnsSearch ?? this.dnsSearch,
    );
  }
}

class NetplanInput {
  const NetplanInput({
    required this.filename,
    required this.renderer,
    required this.interfaces,
    required this.routes,
  });

  final String filename;
  final NetplanRenderer renderer;
  final List<NetplanIfaceInput> interfaces;
  final List<NetplanRouteInput> routes;

  NetplanInput copyWith({
    String? filename,
    NetplanRenderer? renderer,
    List<NetplanIfaceInput>? interfaces,
    List<NetplanRouteInput>? routes,
  }) {
    return NetplanInput(
      filename: filename ?? this.filename,
      renderer: renderer ?? this.renderer,
      interfaces: interfaces ?? this.interfaces,
      routes: routes ?? this.routes,
    );
  }
}

class NetplanRisk {
  const NetplanRisk({
    required this.level,
    required this.text,
    this.vars = const <String, String>{},
  });

  final RiskLevel level;
  final String text;
  final Map<String, String> vars;
}

class NetplanPatch {
  const NetplanPatch({
    this.filename,
    this.renderer,
    this.interfaces,
    this.routes,
  });

  final String? filename;
  final NetplanRenderer? renderer;
  final List<NetplanIfaceInput>? interfaces;
  final List<NetplanRouteInput>? routes;
}

class NetplanPreset {
  const NetplanPreset({
    required this.key,
    required this.label,
    required this.desc,
    required this.patch,
  });

  final String key;
  final String label;
  final String desc;
  final NetplanPatch patch;
}

class ParsedCidr {
  const ParsedCidr({
    required this.family,
    required this.value,
    required this.prefix,
    required this.network,
  });

  final IpFamily family;
  final BigInt value;
  final int prefix;
  final BigInt network;
}

class ParsedIp {
  const ParsedIp({required this.family, required this.value});

  final IpFamily family;
  final BigInt value;
}

class NetplanSummary {
  const NetplanSummary({
    required this.interfaces,
    required this.addresses,
    required this.additionalRoutes,
    required this.defaultRoutes,
  });

  final int interfaces;
  final int addresses;
  final int additionalRoutes;
  final int defaultRoutes;
}

const NetplanIfaceInput _kDefaultIface = NetplanIfaceInput(
  id: 'nic-1',
  name: 'eth0',
  mac: '',
  mtu: '',
  optional: false,
  addresses: '192.168.1.10/24',
  gateway: '192.168.1.1',
  gatewayMetric: '',
  dns: '223.5.5.5, 119.29.29.29',
  dnsSearch: '',
);

const NetplanInput kDefaultNetplanInput = NetplanInput(
  filename: '01-netcfg.yaml',
  renderer: NetplanRenderer.unspecified,
  interfaces: <NetplanIfaceInput>[_kDefaultIface],
  routes: <NetplanRouteInput>[],
);

NetplanIfaceInput _iface({
  String? id,
  String? name,
  String? addresses,
  String? gateway,
  String? dns,
}) {
  return _kDefaultIface.copyWith(
    id: id,
    name: name,
    addresses: addresses,
    gateway: gateway,
    dns: dns,
  );
}

NetplanRouteInput _route({
  required String id,
  required String ifaceId,
  required String to,
  required String via,
  required String metric,
}) {
  return NetplanRouteInput(
    id: id,
    ifaceId: ifaceId,
    to: to,
    via: via,
    metric: metric,
  );
}

final List<NetplanPreset> kNetplanPresets = <NetplanPreset>[
  NetplanPreset(
    key: 'single',
    label: '单网卡静态 IP',
    desc: 'eth0 配置 192.168.1.10/24 + 网关 + 公共 DNS',
    patch: NetplanPatch(
      filename: '01-netcfg.yaml',
      renderer: NetplanRenderer.unspecified,
      interfaces: <NetplanIfaceInput>[_iface()],
      routes: const <NetplanRouteInput>[],
    ),
  ),
  NetplanPreset(
    key: 'dual',
    label: '双网卡（业务 + 内网）',
    desc: 'eth0 业务口带默认网关，eth1 内网口仅静态 IP',
    patch: NetplanPatch(
      filename: '01-netcfg.yaml',
      renderer: NetplanRenderer.unspecified,
      interfaces: <NetplanIfaceInput>[
        _iface(
          id: 'nic-1',
          name: 'eth0',
          addresses: '10.0.1.10/24',
          gateway: '10.0.1.1',
          dns: '223.5.5.5, 119.29.29.29',
        ),
        _iface(
          id: 'nic-2',
          name: 'eth1',
          addresses: '192.168.100.10/24',
          gateway: '',
          dns: '',
        ),
      ],
      routes: const <NetplanRouteInput>[],
    ),
  ),
  NetplanPreset(
    key: 'vip',
    label: '单网卡多 IP / VIP',
    desc: '一个网卡同时配置主地址与附加地址',
    patch: NetplanPatch(
      filename: '01-netcfg.yaml',
      renderer: NetplanRenderer.unspecified,
      interfaces: <NetplanIfaceInput>[
        _iface(addresses: '192.168.1.10/24\n192.168.1.20/24'),
      ],
      routes: const <NetplanRouteInput>[],
    ),
  ),
  NetplanPreset(
    key: 'routes',
    label: '静态 IP + 多条路由',
    desc: '配置默认网关，并追加内网网段静态路由',
    patch: NetplanPatch(
      filename: '01-netcfg.yaml',
      renderer: NetplanRenderer.unspecified,
      interfaces: <NetplanIfaceInput>[_iface()],
      routes: <NetplanRouteInput>[
        _route(
          id: 'route-1',
          ifaceId: 'nic-1',
          to: '10.10.0.0/16',
          via: '192.168.1.254',
          metric: '100',
        ),
        _route(
          id: 'route-2',
          ifaceId: 'nic-1',
          to: '172.16.0.0/12',
          via: '192.168.1.254',
          metric: '100',
        ),
      ],
    ),
  ),
  NetplanPreset(
    key: 'dualstack',
    label: 'IPv4 + IPv6 双栈',
    desc: 'eth0 同时配置 IPv4 与 IPv6 地址和默认路由',
    patch: NetplanPatch(
      filename: '01-netcfg.yaml',
      renderer: NetplanRenderer.unspecified,
      interfaces: <NetplanIfaceInput>[
        _iface(
          addresses: '192.168.1.10/24\n2001:db8::10/64',
          gateway: '192.168.1.1\n2001:db8::1',
          dns: '223.5.5.5, 119.29.29.29, 2400:3200::1',
        ),
      ],
      routes: const <NetplanRouteInput>[],
    ),
  ),
];

/// 深拷贝输入, 避免预设与状态共享引用
NetplanInput cloneNetplanInput(NetplanInput inp) {
  return inp.copyWith(
    interfaces: inp.interfaces.map((i) => i.copyWith()).toList(),
    routes: inp.routes.map((r) => r.copyWith()).toList(),
  );
}

/// 将预设转换成完整输入
NetplanInput presetToInput(NetplanPreset preset) {
  final base = cloneNetplanInput(kDefaultNetplanInput);
  return base.copyWith(
    filename: preset.patch.filename ?? base.filename,
    renderer: preset.patch.renderer ?? base.renderer,
    interfaces: preset.patch.interfaces != null
        ? preset.patch.interfaces!.map((i) => i.copyWith()).toList()
        : base.interfaces,
    routes: preset.patch.routes != null
        ? preset.patch.routes!.map((r) => r.copyWith()).toList()
        : base.routes,
  );
}

/// 按逗号、分号或空白拆分列表
List<String> splitList(String raw) {
  return raw
      .split(RegExp(r'[\s,;]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
}

/// 按换行或逗号拆分多值(地址、网关)
List<String> splitLines(String raw) {
  return raw
      .split(RegExp(r'[\n,]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
}

BigInt? parseIPv4(String s) {
  final parts = s.split('.');
  if (parts.length != 4) return null;
  var n = BigInt.zero;
  for (final p in parts) {
    if (!RegExp(r'^\d{1,3}$').hasMatch(p)) return null;
    if (p.length > 1 && p.startsWith('0')) return null;
    final v = int.tryParse(p);
    if (v == null || v > 255) return null;
    n = (n << 8) | BigInt.from(v);
  }
  return n;
}

BigInt? parseIPv6(String s) {
  if (!s.contains(':')) return null;
  if ('::'.allMatches(s).length > 1) return null;
  var full = s;
  if (s.contains('::')) {
    final idx = s.indexOf('::');
    final a = s.substring(0, idx);
    final b = s.substring(idx + 2);
    final ga = a.isNotEmpty ? a.split(':') : <String>[];
    final gb = b.isNotEmpty ? b.split(':') : <String>[];
    final missing = 8 - ga.length - gb.length;
    if (missing < 1) return null;
    full = <String>[
      ...ga,
      ...List<String>.filled(missing, '0'),
      ...gb,
    ].join(':');
  }
  final groups = full.split(':');
  if (groups.length != 8) return null;
  var n = BigInt.zero;
  for (final g in groups) {
    if (!RegExp(r'^[0-9A-Fa-f]{1,4}$').hasMatch(g)) return null;
    n = (n << 16) | BigInt.parse(g, radix: 16);
  }
  return n;
}

/// 解析 IP 地址, 返回协议族与数值
ParsedIp? parseIp(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;
  if (s.contains(':')) {
    final v6 = parseIPv6(s);
    return v6 == null ? null : ParsedIp(family: IpFamily.v6, value: v6);
  }
  final v4 = parseIPv4(s);
  return v4 == null ? null : ParsedIp(family: IpFamily.v4, value: v4);
}

int _bitsOf(IpFamily family) => family == IpFamily.v4 ? 32 : 128;

BigInt _maskOf(IpFamily family, int prefix) {
  final bits = _bitsOf(family);
  if (prefix <= 0) return BigInt.zero;
  final full = (BigInt.one << bits) - BigInt.one;
  return (full << (bits - prefix)) & full;
}

/// 解析 CIDR (地址/前缀) 并计算网段
ParsedCidr? parseCidr(String raw) {
  final s = raw.trim();
  final idx = s.lastIndexOf('/');
  if (idx <= 0) return null;
  final ip = parseIp(s.substring(0, idx));
  if (ip == null) return null;
  final prefixStr = s.substring(idx + 1);
  if (!RegExp(r'^\d{1,3}$').hasMatch(prefixStr)) return null;
  if (prefixStr.length > 1 && prefixStr.startsWith('0')) return null;
  final prefix = int.parse(prefixStr);
  final max = _bitsOf(ip.family);
  if (prefix < 0 || prefix > max) return null;
  final network = ip.value & _maskOf(ip.family, prefix);
  return ParsedCidr(
    family: ip.family,
    value: ip.value,
    prefix: prefix,
    network: network,
  );
}

/// 判断两个网段是否重叠(同协议族)
bool cidrsOverlap(ParsedCidr a, ParsedCidr b) {
  if (a.family != b.family) return false;
  final minPrefix = a.prefix < b.prefix ? a.prefix : b.prefix;
  final mask = _maskOf(a.family, minPrefix);
  return (a.network & mask) == (b.network & mask);
}

const int _kInvalidNum = -1;

int? _parseMetric(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;
  if (!RegExp(r'^\d+$').hasMatch(s)) return _kInvalidNum;
  final n = int.tryParse(s);
  if (n == null || n < 0 || n > 4294967295) return _kInvalidNum;
  return n;
}

int? _parseMtu(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;
  if (!RegExp(r'^\d+$').hasMatch(s)) return _kInvalidNum;
  final n = int.tryParse(s);
  if (n == null || n < 68 || n > 65535) return _kInvalidNum;
  return n;
}

final RegExp _ifnameRe = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_.:-]{0,14}$');
final RegExp _macRe = RegExp(r'^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$');
final RegExp _domainRe = RegExp(
  r'^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)*$',
);
final RegExp _filenameRe = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_.-]*\.ya?ml$');

class _IfaceParsed {
  _IfaceParsed({
    required this.addresses,
    required this.badAddresses,
    required this.gateways,
    required this.badGateways,
    required this.dns,
    required this.badDns,
    required this.search,
    required this.badSearch,
  });

  final List<ParsedCidr> addresses;
  final List<String> badAddresses;
  final List<ParsedIp> gateways;
  final List<String> badGateways;
  final List<String> dns;
  final List<String> badDns;
  final List<String> search;
  final List<String> badSearch;
}

_IfaceParsed _parseIfaceFields(NetplanIfaceInput ifaceInp) {
  final addresses = <ParsedCidr>[];
  final badAddresses = <String>[];
  for (final a in splitLines(ifaceInp.addresses)) {
    final c = parseCidr(a);
    if (c != null) {
      addresses.add(c);
    } else {
      badAddresses.add(a);
    }
  }
  final gateways = <ParsedIp>[];
  final badGateways = <String>[];
  for (final g in splitLines(ifaceInp.gateway)) {
    final p = parseIp(g);
    if (p != null && !g.contains('/')) {
      gateways.add(p);
    } else {
      badGateways.add(g);
    }
  }
  final dns = <String>[];
  final badDns = <String>[];
  for (final d in splitList(ifaceInp.dns)) {
    if (parseIp(d) != null) {
      dns.add(d);
    } else {
      badDns.add(d);
    }
  }
  final search = splitList(ifaceInp.dnsSearch);
  final badSearch = search.where((s) => !_domainRe.hasMatch(s)).toList();
  return _IfaceParsed(
    addresses: addresses,
    badAddresses: badAddresses,
    gateways: gateways,
    badGateways: badGateways,
    dns: dns,
    badDns: badDns,
    search: search,
    badSearch: badSearch,
  );
}

bool _isValidNum(int? v) => v != null && v != _kInvalidNum;

/// 校验 netplan 输入, 返回中文错误列表
List<String> validateNetplan(NetplanInput inp) {
  final errors = <String>[];
  final filename = inp.filename.trim();
  if (filename.isEmpty) {
    errors.add('配置文件名不能为空');
  } else if (filename.contains('/') ||
      filename.contains('\\') ||
      !_filenameRe.hasMatch(filename)) {
    errors.add('配置文件名格式无效（仅文件名，需以 .yaml 或 .yml 结尾）');
  }
  if (inp.interfaces.isEmpty) {
    errors.add('至少需要一个网卡接口');
  }
  final names = <String, int>{};
  final allCidrs = <(int, ParsedCidr)>[];
  final defaultRoutes = <(IpFamily, int?)>[];
  var addressCount = 0;

  for (var ifaceIdx = 0; ifaceIdx < inp.interfaces.length; ifaceIdx += 1) {
    final ifaceInp = inp.interfaces[ifaceIdx];
    final name = ifaceInp.name.trim();
    if (name.isEmpty) {
      errors.add('网卡名称不能为空');
    } else if (!_ifnameRe.hasMatch(name)) {
      errors.add('网卡名称格式无效（最多 15 个字符，仅允许字母、数字、下划线、点号、连字符与冒号）');
    } else {
      names[name] = (names[name] ?? 0) + 1;
    }
    if (ifaceInp.mac.trim().isNotEmpty &&
        !_macRe.hasMatch(ifaceInp.mac.trim())) {
      errors.add('MAC 地址格式无效（如 aa:bb:cc:dd:ee:ff）');
    }
    if (_parseMtu(ifaceInp.mtu) == _kInvalidNum) {
      errors.add('MTU 必须为 68-65535 之间的整数');
    }
    final parsed = _parseIfaceFields(ifaceInp);
    if (ifaceInp.addresses.trim().isEmpty) {
      errors.add('至少需要一个静态 IP 地址');
    } else if (parsed.badAddresses.isNotEmpty) {
      errors.add('IP/CIDR 格式无效（应为 地址/前缀，如 192.168.1.10/24）');
    }
    if (parsed.badGateways.isNotEmpty) {
      errors.add('默认网关格式无效（应为 IPv4 或 IPv6 地址）');
    }
    if (parsed.badDns.isNotEmpty) {
      errors.add('DNS 服务器格式无效（应为 IPv4 或 IPv6 地址）');
    }
    if (parsed.badSearch.isNotEmpty) {
      errors.add('DNS 搜索域格式无效（应为域名，如 example.com）');
    }
    if (ifaceInp.gatewayMetric.trim().isNotEmpty &&
        _parseMetric(ifaceInp.gatewayMetric) == _kInvalidNum) {
      errors.add('metric 必须为 0-4294967295 之间的整数');
    }
    // 网关协议族需与网卡地址一致, 且落在同族地址的网段内
    final metricVal = _parseMetric(ifaceInp.gatewayMetric);
    for (final gw in parsed.gateways) {
      final sameFamily = parsed.addresses
          .where((a) => a.family == gw.family)
          .toList();
      if (sameFamily.isEmpty) {
        errors.add('默认网关协议族需与网卡地址协议族一致');
      } else if (!sameFamily.any(
        (a) => (gw.value & _maskOf(a.family, a.prefix)) == a.network,
      )) {
        errors.add('默认网关不在网卡地址所在网段内');
      }
      defaultRoutes.add((gw.family, _isValidNum(metricVal) ? metricVal : null));
    }
    // 同一网卡内地址重复
    final seen = <String>{};
    for (final a in parsed.addresses) {
      final key = '${a.family.wire}:${a.value}/${a.prefix}';
      if (seen.contains(key)) errors.add('IP 地址重复');
      seen.add(key);
      allCidrs.add((ifaceIdx, a));
      addressCount += 1;
    }
  }
  for (final count in names.values) {
    if (count > 1) errors.add('网卡名称重复');
  }
  // 网段重叠（仅检查不同网卡之间，同网卡多 IP/VIP 属于正常用法）
  var overlap = false;
  for (var i = 0; i < allCidrs.length && !overlap; i += 1) {
    for (var j = i + 1; j < allCidrs.length; j += 1) {
      if (allCidrs[i].$1 == allCidrs[j].$1) continue;
      if (cidrsOverlap(allCidrs[i].$2, allCidrs[j].$2)) {
        overlap = true;
        break;
      }
    }
  }
  if (overlap) errors.add('存在网段重叠（同一或不同网卡的 IP 子网相互重叠）');
  if (inp.interfaces.isNotEmpty &&
      addressCount == 0 &&
      errors.every((e) => !e.contains('静态 IP'))) {
    errors.add('至少需要一个静态 IP 地址');
  }

  // 附加静态路由
  final ifaceIds = inp.interfaces.map((i) => i.id).toSet();
  for (final r in inp.routes) {
    if (r.ifaceId.isEmpty || !ifaceIds.contains(r.ifaceId)) {
      errors.add('附加路由必须选择所在网卡');
    }
    final to = parseCidr(r.to);
    if (to == null) {
      errors.add('附加路由目标网段格式无效（应为 CIDR，如 10.0.0.0/8）');
    }
    final via = parseIp(r.via);
    if (via == null || r.via.contains('/')) {
      errors.add('附加路由下一跳格式无效（应为 IPv4 或 IPv6 地址）');
    }
    if (to != null && via != null && to.family != via.family) {
      errors.add('附加路由目标网段与下一跳协议族不一致');
    }
    if (r.metric.trim().isNotEmpty && _parseMetric(r.metric) == _kInvalidNum) {
      errors.add('metric 必须为 0-4294967295 之间的整数');
    }
    if (to != null && to.prefix == 0) {
      final m = _parseMetric(r.metric);
      defaultRoutes.add((to.family, _isValidNum(m) ? m : null));
    }
  }
  // 同一协议族存在多个默认网关时, metric 必须互不相同且显式设置
  for (final family in <IpFamily>[IpFamily.v4, IpFamily.v6]) {
    final list = defaultRoutes.where((r) => r.$1 == family).toList();
    if (list.length > 1) {
      final metrics = list.map((r) => r.$2).toList();
      final valid =
          metrics.every((m) => m != null) &&
          metrics.toSet().length == metrics.length;
      if (!valid) {
        errors.add('同一协议族存在多个默认网关时，请为每个网关设置不同的 metric');
      }
    }
  }
  // 去重保持顺序
  return errors.toSet().toList();
}

String _yamlToken(String s) {
  final v = s.trim();
  if (RegExp(r'''^[:#?&*!|>'"%@`]''').hasMatch(v) ||
      v.contains(': ') ||
      v.contains(' #')) {
    return '"$v"';
  }
  return v;
}

class _RouteOut {
  const _RouteOut({required this.to, required this.via, this.metric});

  final String to;
  final String via;
  final int? metric;
}

String _formatIPv4(BigInt value) {
  return <int>[
    24,
    16,
    8,
    0,
  ].map((shift) => ((value >> shift) & BigInt.from(255)).toString()).join('.');
}

String _formatIPv6(BigInt value) {
  final groups = List<String>.filled(8, '0');
  for (var i = 0; i < 8; i += 1) {
    final g = ((value >> (i * 16)) & BigInt.from(0xffff)).toRadixString(16);
    groups[7 - i] = g;
  }
  var bestStart = -1;
  var bestLen = 0;
  for (var i = 0; i < 8; i += 1) {
    if (groups[i] == '0') {
      var j = i;
      while (j < 8 && groups[j] == '0') {
        j += 1;
      }
      if (j - i > bestLen) {
        bestStart = i;
        bestLen = j - i;
      }
    }
  }
  if (bestLen >= 2) {
    final head = groups.sublist(0, bestStart).join(':');
    final tail = groups.sublist(bestStart + bestLen).join(':');
    return '$head::$tail';
  }
  return groups.join(':');
}

List<_RouteOut> _ifaceRoutes(
  NetplanIfaceInput ifaceInp,
  List<NetplanRouteInput> allRoutes,
) {
  final out = <_RouteOut>[];
  final parsed = _parseIfaceFields(ifaceInp);
  final metricRaw = _parseMetric(ifaceInp.gatewayMetric);
  final metric = _isValidNum(metricRaw) ? metricRaw : null;
  for (final gw in parsed.gateways) {
    out.add(
      _RouteOut(
        to: gw.family == IpFamily.v4 ? 'default' : '"::/0"',
        via: gw.family == IpFamily.v4
            ? _formatIPv4(gw.value)
            : _formatIPv6(gw.value),
        metric: metric,
      ),
    );
  }
  for (final r in allRoutes) {
    if (r.ifaceId != ifaceInp.id) continue;
    final to = parseCidr(r.to);
    final via = parseIp(r.via);
    if (to == null || via == null) continue;
    final m = _parseMetric(r.metric);
    out.add(
      _RouteOut(
        to: _yamlToken(r.to),
        via: _yamlToken(r.via),
        metric: _isValidNum(m) ? m : null,
      ),
    );
  }
  return out;
}

/// 生成 netplan YAML 配置文本
String buildNetplanYaml(NetplanInput inp) {
  final filename = inp.filename.trim().isEmpty
      ? '01-netcfg.yaml'
      : inp.filename.trim();
  final lines = <String>[];
  lines.add('# /etc/netplan/$filename');
  lines.add('# 由 MagicTools 生成 - netplan 静态 IP 配置');
  lines.add('# 应用前先 ls /etc/netplan/ 检查是否与 cloud-init 等配置冲突');
  lines.add(
    '# 验证与应用：sudo chmod 600 /etc/netplan/$filename && sudo netplan try',
  );
  lines.add('network:');
  lines.add('  version: 2');
  if (inp.renderer != NetplanRenderer.unspecified) {
    lines.add('  renderer: ${inp.renderer.wire}');
  }
  lines.add('  ethernets:');
  for (final ifaceInp in inp.interfaces) {
    final name = ifaceInp.name.trim().isEmpty ? 'eth0' : ifaceInp.name.trim();
    final parsed = _parseIfaceFields(ifaceInp);
    final mtu = _parseMtu(ifaceInp.mtu);
    lines.add('    $name:');
    lines.add('      dhcp4: false');
    lines.add('      dhcp6: false');
    if (ifaceInp.mac.trim().isNotEmpty) {
      lines.add('      match:');
      lines.add('        macaddress: "${ifaceInp.mac.trim()}"');
    }
    if (_isValidNum(mtu)) lines.add('      mtu: $mtu');
    if (ifaceInp.optional) lines.add('      optional: true');
    if (parsed.addresses.isNotEmpty) {
      lines.add('      addresses:');
      for (final a in parsed.addresses) {
        final ip = a.family == IpFamily.v4
            ? _formatIPv4(a.value)
            : _formatIPv6(a.value);
        lines.add('        - $ip/${a.prefix}');
      }
    }
    final routes = _ifaceRoutes(ifaceInp, inp.routes);
    if (routes.isNotEmpty) {
      lines.add('      routes:');
      for (final r in routes) {
        lines.add('        - to: ${r.to}');
        lines.add('          via: ${r.via}');
        if (r.metric != null) lines.add('          metric: ${r.metric}');
      }
    }
    if (parsed.dns.isNotEmpty || parsed.search.isNotEmpty) {
      lines.add('      nameservers:');
      if (parsed.dns.isNotEmpty) {
        lines.add('        addresses:');
        for (final d in parsed.dns) {
          lines.add('          - ${_yamlToken(d)}');
        }
      }
      if (parsed.search.isNotEmpty) {
        lines.add('        search:');
        for (final s in parsed.search) {
          lines.add('          - ${_yamlToken(s)}');
        }
      }
    }
  }
  return lines.join('\n');
}

/// 生成应用、校验与回滚命令
String buildNetplanCommands(NetplanInput inp) {
  final filename = inp.filename.trim().isEmpty
      ? '01-netcfg.yaml'
      : inp.filename.trim();
  final yaml = buildNetplanYaml(inp);
  var pingTarget = '223.5.5.5';
  for (final ifaceInp in inp.interfaces) {
    final parsed = _parseIfaceFields(ifaceInp);
    if (parsed.dns.isNotEmpty) {
      pingTarget = parsed.dns[0];
      break;
    }
  }
  return <String>[
    '# 1. 查看现有配置，确认无 cloud-init 等冲突',
    'ls -l /etc/netplan/',
    '# 2. 备份当前 netplan 配置',
    'sudo cp -a /etc/netplan /etc/netplan.bak.\$(date +%Y%m%d%H%M%S)',
    '# 3. 写入新配置并收紧权限（属主 root，权限 600）',
    "sudo tee /etc/netplan/$filename > /dev/null <<'EOF'",
    yaml,
    'EOF',
    'sudo chown root:root /etc/netplan/$filename',
    'sudo chmod 600 /etc/netplan/$filename',
    '# 4. 检查 cloud-init 是否同时管理网络（如有冲突需禁用其网络配置）',
    'grep -R "network" /etc/cloud/cloud.cfg /etc/cloud/cloud.cfg.d/ 2>/dev/null',
    '# 5. 生成后端配置并校验 YAML 语法',
    'sudo netplan generate',
    '# 6. 试运行：60 秒内未确认会自动回滚',
    'sudo netplan try',
    '# 7. 确认无误后正式应用',
    'sudo netplan apply',
    '# 8. 验证地址、路由与 DNS',
    'ip -br addr show',
    'ip route show',
    'ip -6 route show',
    'resolvectl status 2>/dev/null || cat /etc/resolv.conf',
    'ping -c 3 $pingTarget',
    '# 9. 异常时回滚：恢复备份目录后重新应用',
    '# sudo cp -a /etc/netplan.bak.<时间戳>/. /etc/netplan/ && sudo netplan apply',
  ].join('\n');
}

/// 统计网卡、地址与路由数量
NetplanSummary summarizeNetplan(NetplanInput inp) {
  var addresses = 0;
  var defaultRoutes = 0;
  for (final ifaceInp in inp.interfaces) {
    final parsed = _parseIfaceFields(ifaceInp);
    addresses += parsed.addresses.length;
    defaultRoutes += parsed.gateways.length;
  }
  for (final r in inp.routes) {
    final to = parseCidr(r.to);
    if (to != null && to.prefix == 0) defaultRoutes += 1;
  }
  return NetplanSummary(
    interfaces: inp.interfaces.length,
    addresses: addresses,
    additionalRoutes: inp.routes.length,
    defaultRoutes: defaultRoutes,
  );
}

/// 检查配置中的潜在风险与注意事项
List<NetplanRisk> checkNetplanRisks(NetplanInput inp) {
  final risks = <NetplanRisk>[];
  if (inp.renderer == NetplanRenderer.unspecified) {
    risks.add(
      const NetplanRisk(
        level: RiskLevel.low,
        text: '未指定 renderer：netplan 会使用系统默认后端，建议根据系统显式指定 networkd 或 NetworkManager',
      ),
    );
  }
  final summary = summarizeNetplan(inp);
  if (summary.defaultRoutes > 1) {
    risks.add(
      const NetplanRisk(
        level: RiskLevel.low,
        text: '配置了多个默认网关或默认路由：请确认业务流量走向，并为同协议族默认网关设置不同 metric',
      ),
    );
  }
  if (summary.defaultRoutes == 0) {
    risks.add(
      const NetplanRisk(
        level: RiskLevel.low,
        text: '未配置默认网关：服务器可能无法访问其它网段，如仅内网互联可忽略',
      ),
    );
  }
  if (inp.interfaces.any((i) => splitList(i.dns).isEmpty)) {
    risks.add(
      const NetplanRisk(
        level: RiskLevel.low,
        text: '存在未配置 DNS 服务器的网卡：可能需要手动维护 /etc/resolv.conf',
      ),
    );
  }
  if (inp.interfaces.any((i) => i.mac.trim().isNotEmpty)) {
    risks.add(
      const NetplanRisk(
        level: RiskLevel.low,
        text: '使用 match: macaddress 按 MAC 匹配网卡：更换网卡后配置不会自动生效，请同步更新 macaddress',
      ),
    );
  }
  if (inp.routes.any((r) => r.metric.trim().isEmpty)) {
    risks.add(
      const NetplanRisk(
        level: RiskLevel.low,
        text: '附加静态路由未设置 metric：多条同目标路由时可能产生优先级冲突',
      ),
    );
  }
  final trimmed = inp.filename.trim();
  if (trimmed.isNotEmpty && trimmed != '01-netcfg.yaml') {
    risks.add(
      const NetplanRisk(
        level: RiskLevel.low,
        text: '配置文件名不是 01-netcfg.yaml：请确认 /etc/netplan/ 下没有其它配置冲突',
      ),
    );
  }
  return risks;
}

RiskLevel overallNetplanRisk(List<NetplanRisk> risks) {
  if (risks.any((r) => r.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((r) => r.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}

const Map<RiskLevel, String> kNetplanRiskLabel = <RiskLevel, String>{
  RiskLevel.high: '高',
  RiskLevel.medium: '中',
  RiskLevel.low: '低',
};
