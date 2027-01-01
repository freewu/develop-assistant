// 网卡 Bond / Bridge / VLAN 配置生成：纯逻辑层（类型、预设、校验、配置生成与风险提示）
// 纯 Dart 实现，不依赖 Flutter / UI 库。

enum IpMode { none, static, dhcp }

enum BondMode {
  lacp('802.3ad'),
  activeBackup('active-backup'),
  balanceRr('balance-rr'),
  balanceXor('balance-xor'),
  broadcast('broadcast'),
  balanceTlb('balance-tlb'),
  balanceAlb('balance-alb');

  const BondMode(this.value);

  /// 与 magic-tools / Linux bonding 一致的原始字符串。
  final String value;

  static BondMode fromValue(String value) {
    for (final mode in BondMode.values) {
      if (mode.value == value) return mode;
    }
    return BondMode.lacp;
  }
}

enum LacpRate { fast, slow }

enum RiskLevel { high, medium, low }

class IpConfig {
  const IpConfig({
    required this.ipMode,
    required this.address,
    required this.gateway,
    required this.dns,
  });

  final IpMode ipMode;
  final String address;
  final String gateway;
  final String dns;

  /// 原始字符串形式，便于与配置文件 / 预设对照。
  String get ipModeValue => ipMode.name;

  IpConfig copyWith({
    IpMode? ipMode,
    String? address,
    String? gateway,
    String? dns,
  }) => IpConfig(
    ipMode: ipMode ?? this.ipMode,
    address: address ?? this.address,
    gateway: gateway ?? this.gateway,
    dns: dns ?? this.dns,
  );
}

class BondConfig extends IpConfig {
  const BondConfig({
    required super.ipMode,
    required super.address,
    required super.gateway,
    required super.dns,
    required this.enabled,
    required this.name,
    required this.mode,
    required this.miimon,
    required this.lacpRate,
    required this.hashPolicy,
    required this.slaves,
  });

  final bool enabled;
  final String name;
  final BondMode mode;
  final String miimon;
  final LacpRate lacpRate;
  final String hashPolicy;
  final List<String> slaves;

  @override
  BondConfig copyWith({
    IpMode? ipMode,
    String? address,
    String? gateway,
    String? dns,
    bool? enabled,
    String? name,
    BondMode? mode,
    String? miimon,
    LacpRate? lacpRate,
    String? hashPolicy,
    List<String>? slaves,
  }) => BondConfig(
    ipMode: ipMode ?? this.ipMode,
    address: address ?? this.address,
    gateway: gateway ?? this.gateway,
    dns: dns ?? this.dns,
    enabled: enabled ?? this.enabled,
    name: name ?? this.name,
    mode: mode ?? this.mode,
    miimon: miimon ?? this.miimon,
    lacpRate: lacpRate ?? this.lacpRate,
    hashPolicy: hashPolicy ?? this.hashPolicy,
    slaves: slaves ?? this.slaves,
  );
}

class BridgeConfig extends IpConfig {
  const BridgeConfig({
    required super.ipMode,
    required super.address,
    required super.gateway,
    required super.dns,
    required this.enabled,
    required this.name,
    required this.members,
    required this.stp,
    required this.priority,
    required this.forwardDelay,
    required this.helloTime,
  });

  final bool enabled;
  final String name;
  final List<String> members;
  final bool stp;
  final String priority;
  final String forwardDelay;
  final String helloTime;

  @override
  BridgeConfig copyWith({
    IpMode? ipMode,
    String? address,
    String? gateway,
    String? dns,
    bool? enabled,
    String? name,
    List<String>? members,
    bool? stp,
    String? priority,
    String? forwardDelay,
    String? helloTime,
  }) => BridgeConfig(
    ipMode: ipMode ?? this.ipMode,
    address: address ?? this.address,
    gateway: gateway ?? this.gateway,
    dns: dns ?? this.dns,
    enabled: enabled ?? this.enabled,
    name: name ?? this.name,
    members: members ?? this.members,
    stp: stp ?? this.stp,
    priority: priority ?? this.priority,
    forwardDelay: forwardDelay ?? this.forwardDelay,
    helloTime: helloTime ?? this.helloTime,
  );
}

class VlanConfig extends IpConfig {
  const VlanConfig({
    required super.ipMode,
    required super.address,
    required super.gateway,
    required super.dns,
    required this.id,
    required this.parent,
    required this.note,
  });

  final String id;
  final String parent;
  final String note;

  @override
  VlanConfig copyWith({
    IpMode? ipMode,
    String? address,
    String? gateway,
    String? dns,
    String? id,
    String? parent,
    String? note,
  }) => VlanConfig(
    ipMode: ipMode ?? this.ipMode,
    address: address ?? this.address,
    gateway: gateway ?? this.gateway,
    dns: dns ?? this.dns,
    id: id ?? this.id,
    parent: parent ?? this.parent,
    note: note ?? this.note,
  );
}

class NetInput {
  const NetInput({
    required this.nics,
    required this.bond,
    required this.bridge,
    required this.vlans,
  });

  final String nics;
  final BondConfig bond;
  final BridgeConfig bridge;
  final List<VlanConfig> vlans;

  NetInput copyWith({
    String? nics,
    BondConfig? bond,
    BridgeConfig? bridge,
    List<VlanConfig>? vlans,
  }) => NetInput(
    nics: nics ?? this.nics,
    bond: bond ?? this.bond,
    bridge: bridge ?? this.bridge,
    vlans: vlans ?? this.vlans,
  );
}

class NetRisk {
  const NetRisk({required this.level, required this.text, this.vars});

  final RiskLevel level;
  final String text;
  final Map<String, String>? vars;
}

class NetPatch {
  const NetPatch({this.nics, this.bond, this.bridge, this.vlans});

  final String? nics;
  final BondConfig? bond;
  final BridgeConfig? bridge;
  final List<VlanConfig>? vlans;

  NetInput applyTo(NetInput base) =>
      base.copyWith(nics: nics, bond: bond, bridge: bridge, vlans: vlans);
}

class NetPreset {
  const NetPreset({
    required this.key,
    required this.label,
    required this.desc,
    required this.patch,
  });

  final String key;
  final String label;
  final String desc;
  final NetPatch patch;
}

const BondConfig _defaultBond = BondConfig(
  enabled: true,
  name: 'bond0',
  mode: BondMode.lacp,
  miimon: '100',
  lacpRate: LacpRate.fast,
  hashPolicy: 'layer3+4',
  slaves: <String>['eth0', 'eth1'],
  ipMode: IpMode.static,
  address: '192.168.10.10/24',
  gateway: '192.168.10.1',
  dns: '223.5.5.5, 119.29.29.29',
);

const BondConfig _bondLacpNoIp = BondConfig(
  enabled: true,
  name: 'bond0',
  mode: BondMode.lacp,
  miimon: '100',
  lacpRate: LacpRate.fast,
  hashPolicy: 'layer3+4',
  slaves: <String>['eth0', 'eth1'],
  ipMode: IpMode.none,
  address: '',
  gateway: '',
  dns: '',
);

const BridgeConfig _defaultBridge = BridgeConfig(
  enabled: false,
  name: 'br0',
  members: <String>[],
  stp: true,
  priority: '32768',
  forwardDelay: '15',
  helloTime: '2',
  ipMode: IpMode.dhcp,
  address: '',
  gateway: '',
  dns: '',
);

const NetInput kDefaultNetInput = NetInput(
  nics: 'eth0, eth1',
  bond: _defaultBond,
  bridge: _defaultBridge,
  vlans: <VlanConfig>[],
);

const List<BondMode> kBondModes = <BondMode>[
  BondMode.lacp,
  BondMode.activeBackup,
  BondMode.balanceRr,
  BondMode.balanceXor,
  BondMode.broadcast,
  BondMode.balanceTlb,
  BondMode.balanceAlb,
];

const List<NetPreset> kNetPresets = <NetPreset>[
  NetPreset(
    key: 'lacp',
    label: '双网卡 LACP Bond',
    desc: 'eth0 + eth1 组成 bond0（802.3ad），静态 IP',
    patch: NetPatch(
      nics: 'eth0, eth1',
      bond: _defaultBond,
      bridge: _defaultBridge,
      vlans: <VlanConfig>[],
    ),
  ),
  NetPreset(
    key: 'active-backup',
    label: '主备 Bond 模式',
    desc: 'active-backup 主备链路，DHCP 获取地址',
    patch: NetPatch(
      nics: 'eth0, eth1',
      bond: BondConfig(
        enabled: true,
        name: 'bond0',
        mode: BondMode.activeBackup,
        miimon: '100',
        lacpRate: LacpRate.fast,
        hashPolicy: 'layer3+4',
        slaves: <String>['eth0', 'eth1'],
        ipMode: IpMode.dhcp,
        address: '',
        gateway: '',
        dns: '',
      ),
      bridge: _defaultBridge,
      vlans: <VlanConfig>[],
    ),
  ),
  NetPreset(
    key: 'bond-vlan',
    label: 'Bond + 多 VLAN',
    desc: 'bond0 承载 VLAN 100 / 200 两个业务网段',
    patch: NetPatch(
      nics: 'eth0, eth1',
      bond: _bondLacpNoIp,
      bridge: _defaultBridge,
      vlans: <VlanConfig>[
        VlanConfig(
          id: '100',
          parent: 'bond0',
          ipMode: IpMode.static,
          address: '192.168.100.10/24',
          gateway: '192.168.100.1',
          dns: '223.5.5.5, 119.29.29.29',
          note: '业务 VLAN 100',
        ),
        VlanConfig(
          id: '200',
          parent: 'bond0',
          ipMode: IpMode.static,
          address: '192.168.200.10/24',
          gateway: '',
          dns: '',
          note: '业务 VLAN 200',
        ),
      ],
    ),
  ),
  NetPreset(
    key: 'bond-bridge',
    label: 'Bond 桥接 KVM',
    desc: 'bond0 作为 br0 成员，br0 承载 IP 供虚拟机桥接',
    patch: NetPatch(
      nics: 'eth0, eth1',
      bond: _bondLacpNoIp,
      bridge: BridgeConfig(
        enabled: true,
        name: 'br0',
        members: <String>['bond0'],
        stp: true,
        priority: '32768',
        forwardDelay: '15',
        helloTime: '2',
        ipMode: IpMode.static,
        address: '192.168.10.20/24',
        gateway: '192.168.10.1',
        dns: '223.5.5.5, 119.29.29.29',
      ),
      vlans: <VlanConfig>[],
    ),
  ),
  NetPreset(
    key: 'single-vlan',
    label: '单网卡多 VLAN',
    desc: 'eth0 作为 trunk，创建 VLAN 10 / 20',
    patch: NetPatch(
      nics: 'eth0',
      bond: BondConfig(
        enabled: false,
        name: 'bond0',
        mode: BondMode.lacp,
        miimon: '100',
        lacpRate: LacpRate.fast,
        hashPolicy: 'layer3+4',
        slaves: <String>[],
        ipMode: IpMode.static,
        address: '192.168.10.10/24',
        gateway: '192.168.10.1',
        dns: '223.5.5.5, 119.29.29.29',
      ),
      bridge: _defaultBridge,
      vlans: <VlanConfig>[
        VlanConfig(
          id: '10',
          parent: 'eth0',
          ipMode: IpMode.static,
          address: '192.168.10.10/24',
          gateway: '192.168.10.1',
          dns: '223.5.5.5',
          note: 'VLAN 10',
        ),
        VlanConfig(
          id: '20',
          parent: 'eth0',
          ipMode: IpMode.static,
          address: '192.168.20.10/24',
          gateway: '',
          dns: '',
          note: 'VLAN 20',
        ),
      ],
    ),
  ),
  NetPreset(
    key: 'bridge-two',
    label: '双网卡网桥',
    desc: 'eth0 + eth1 桥接到 br0，DHCP 获取地址',
    patch: NetPatch(
      nics: 'eth0, eth1',
      bond: BondConfig(
        enabled: false,
        name: 'bond0',
        mode: BondMode.lacp,
        miimon: '100',
        lacpRate: LacpRate.fast,
        hashPolicy: 'layer3+4',
        slaves: <String>[],
        ipMode: IpMode.static,
        address: '192.168.10.10/24',
        gateway: '192.168.10.1',
        dns: '223.5.5.5, 119.29.29.29',
      ),
      bridge: BridgeConfig(
        enabled: true,
        name: 'br0',
        members: <String>['eth0', 'eth1'],
        stp: true,
        priority: '32768',
        forwardDelay: '15',
        helloTime: '2',
        ipMode: IpMode.dhcp,
        address: '',
        gateway: '',
        dns: '',
      ),
      vlans: <VlanConfig>[],
    ),
  ),
];

class Cidr {
  const Cidr({required this.ip, required this.prefix, required this.value});

  final String ip;
  final int prefix;
  final int value;
}

class EffectiveTopology {
  const EffectiveTopology({
    required this.nics,
    required this.bondActive,
    required this.bondName,
    required this.bridgeActive,
    required this.bridgeName,
    required this.bondInBridge,
    required this.bondSlaves,
  });

  final List<String> nics;
  final bool bondActive;
  final String bondName;
  final bool bridgeActive;
  final String bridgeName;
  final bool bondInBridge;
  final List<String> bondSlaves;
}

const Map<RiskLevel, String> kNetRiskLabel = <RiskLevel, String>{
  RiskLevel.high: '高',
  RiskLevel.medium: '中',
  RiskLevel.low: '低',
};

final RegExp _ifaceRe = RegExp(r'^[A-Za-z_][A-Za-z0-9_.-]*$');
final RegExp _ipv4Re = RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$');
final RegExp _splitRe = RegExp(r'[\s,]+');

List<String> parseNics(String raw) {
  final out = <String>[];
  for (final s
      in raw.split(_splitRe).map((x) => x.trim()).where((x) => x.isNotEmpty)) {
    if (!out.contains(s)) out.add(s);
  }
  return out;
}

bool isValidIpv4(String s) {
  final m = _ipv4Re.firstMatch(s);
  if (m == null) return false;
  for (var i = 1; i <= 4; i++) {
    final n = int.parse(m.group(i)!);
    if (n < 0 || n > 255) return false;
  }
  return true;
}

int? _ipv4Value(String ip) {
  if (!isValidIpv4(ip)) return null;
  final o = ip.split('.').map(int.parse).toList();
  return (o[0] << 24) + (o[1] << 16) + (o[2] << 8) + o[3];
}

Cidr? parseCidr(String s) {
  final parts = s.trim().split('/');
  if (parts.length != 2) return null;
  final ip = parts[0];
  final p = parts[1];
  if (!isValidIpv4(ip)) return null;
  if (!RegExp(r'^\d{1,2}$').hasMatch(p)) return null;
  final prefix = int.parse(p);
  if (prefix < 0 || prefix > 32) return null;
  final value = _ipv4Value(ip)!;
  return Cidr(ip: ip, prefix: prefix, value: value);
}

int? ipv4ToInt(String ip) => _ipv4Value(ip);

bool sameSubnet(String a, String b) {
  final x = parseCidr(a);
  final y = parseCidr(b);
  if (x == null || y == null) return false;
  final bits = x.prefix < y.prefix ? x.prefix : y.prefix;
  if (bits == 0) return true;
  final mask = bits == 32
      ? 0xffffffff
      : (~((1 << (32 - bits)) - 1)) & 0xffffffff;
  return (x.value & mask) == (y.value & mask);
}

List<String> parseDns(String raw) => raw
    .split(_splitRe)
    .map((x) => x.trim())
    .where((x) => x.isNotEmpty)
    .toList();

void _validateIpFields(IpConfig ip, List<String> errors) {
  if (ip.ipMode != IpMode.static) return;
  if (ip.address.trim().isEmpty) {
    errors.add('静态 IP 地址不能为空');
  } else if (parseCidr(ip.address.trim()) == null) {
    errors.add('静态 IP 地址格式无效（需为 IPv4/CIDR，如 192.168.10.10/24）');
  }
  if (ip.gateway.trim().isNotEmpty && !isValidIpv4(ip.gateway.trim())) {
    errors.add('默认网关格式无效（需为 IPv4 地址）');
  }
  for (final d in parseDns(ip.dns)) {
    if (!isValidIpv4(d)) {
      errors.add('DNS 格式无效（多个用逗号或空格分隔的 IPv4 地址）');
      break;
    }
  }
}

bool _isInt(String s, int min, int max) {
  final t = s.trim();
  if (!RegExp(r'^\d+$').hasMatch(t)) return false;
  final n = int.tryParse(t);
  if (n == null) return false;
  return n >= min && n <= max;
}

EffectiveTopology effectiveTopology(NetInput inp) {
  final nics = parseNics(inp.nics);
  final bondActive = inp.bond.enabled;
  final bondName = inp.bond.name.trim();
  final bridgeActive = inp.bridge.enabled;
  final bridgeName = inp.bridge.name.trim();
  final bondInBridge =
      bondActive && bridgeActive && inp.bridge.members.contains(bondName);
  final bondSlaves = bondActive ? inp.bond.slaves : <String>[];
  return EffectiveTopology(
    nics: nics,
    bondActive: bondActive,
    bondName: bondName,
    bridgeActive: bridgeActive,
    bridgeName: bridgeName,
    bondInBridge: bondInBridge,
    bondSlaves: bondSlaves,
  );
}

List<String> validateNetInput(NetInput inp) {
  final errors = <String>[];
  final nics = parseNics(inp.nics);
  if (nics.isEmpty) errors.add('物理网卡列表不能为空');
  for (final n in nics) {
    if (n.length > 15) {
      errors.add('物理网卡名称不能超过 15 个字符（Linux 限制）');
    } else if (!_ifaceRe.hasMatch(n)) {
      errors.add('物理网卡名称格式无效（仅允许字母、数字、点号、下划线和连字符）');
    }
  }

  final bondName = inp.bond.name.trim();
  if (inp.bond.enabled) {
    if (bondName.isEmpty) {
      errors.add('Bond 接口名不能为空');
    } else if (bondName.length > 15) {
      errors.add('Bond 接口名不能超过 15 个字符（Linux 限制）');
    } else if (!_ifaceRe.hasMatch(bondName)) {
      errors.add('Bond 接口名格式无效');
    } else if (nics.contains(bondName)) {
      errors.add('Bond 接口名不能与物理网卡重名');
    }
    final slaves = inp.bond.slaves;
    if (slaves.length < 2) errors.add('Bond 从网卡至少选择 2 块');
    if (slaves.any((s) => !nics.contains(s))) {
      errors.add('Bond 从网卡必须在物理网卡列表中');
    }
    if (slaves.toSet().length != slaves.length) {
      errors.add('Bond 从网卡存在重复选择');
    }
    if (!RegExp(r'^\d+$').hasMatch(inp.bond.miimon.trim()) ||
        (int.tryParse(inp.bond.miimon.trim()) ?? 0) <= 0) {
      errors.add('miimon 必须为大于 0 的整数（毫秒）');
    }
    _validateIpFields(inp.bond, errors);
  }

  final bridgeName = inp.bridge.name.trim();
  final bondInBridge =
      inp.bond.enabled &&
      inp.bridge.enabled &&
      inp.bridge.members.contains(bondName);
  if (inp.bridge.enabled) {
    if (bridgeName.isEmpty) {
      errors.add('Bridge 接口名不能为空');
    } else if (bridgeName.length > 15) {
      errors.add('Bridge 接口名不能超过 15 个字符（Linux 限制）');
    } else if (!_ifaceRe.hasMatch(bridgeName)) {
      errors.add('Bridge 接口名格式无效');
    } else if (nics.contains(bridgeName)) {
      errors.add('Bridge 接口名不能与物理网卡重名');
    } else if (inp.bond.enabled && bridgeName == bondName) {
      errors.add('Bridge 接口名不能与 Bond 接口名相同');
    }
    if (inp.bridge.members.isEmpty) errors.add('Bridge 成员端口至少选择 1 个');
    final seen = <String>{};
    for (final m in inp.bridge.members) {
      if (seen.contains(m)) errors.add('Bridge 成员端口存在重复选择');
      seen.add(m);
      final isBond = inp.bond.enabled && m == bondName;
      if (isBond) continue;
      if (inp.bond.enabled && inp.bond.slaves.contains(m)) {
        errors.add('已被 Bond 占用的物理网卡不能同时作为 Bridge 成员');
      } else if (!nics.contains(m)) {
        errors.add('Bridge 成员端口必须在物理网卡列表或已启用的 Bond 中');
      }
    }
    if (!_isInt(inp.bridge.priority, 0, 65535)) {
      errors.add('STP 优先级需为 0-65535 的整数');
    }
    if (!_isInt(inp.bridge.forwardDelay, 2, 30)) {
      errors.add('STP forward-delay 需为 2-30 的整数（秒）');
    }
    if (!_isInt(inp.bridge.helloTime, 1, 10)) {
      errors.add('STP hello-time 需为 1-10 的整数（秒）');
    }
    _validateIpFields(inp.bridge, errors);
  }

  final vlanIds = <String>{};
  for (final v in inp.vlans) {
    final id = v.id.trim();
    if (!RegExp(r'^\d+$').hasMatch(id) ||
        int.tryParse(id) == null ||
        int.parse(id) < 1 ||
        int.parse(id) > 4094) {
      errors.add('VLAN ID 需为 1-4094 的整数');
    } else if (vlanIds.contains('${v.parent.trim()}:$id')) {
      errors.add('同一父接口上存在重复的 VLAN ID');
    } else {
      vlanIds.add('${v.parent.trim()}:$id');
    }
    final parent = v.parent.trim();
    if (parent.isEmpty) {
      errors.add('VLAN 父接口不能为空');
    } else if (inp.bond.enabled && inp.bond.slaves.contains(parent)) {
      errors.add('VLAN 父接口不能是已被 Bond 占用的物理网卡');
    } else if (bondInBridge && parent == bondName) {
      errors.add('VLAN 父接口不能是作为 Bridge 成员的 Bond');
    } else {
      final ok =
          nics.contains(parent) ||
          (inp.bond.enabled && parent == bondName) ||
          (inp.bridge.enabled && parent == bridgeName);
      if (!ok) {
        errors.add('VLAN 父接口无效（需为未被占用的物理网卡、未作网桥成员的 Bond 或已启用的 Bridge）');
      }
    }
    if (parent.isNotEmpty && id.isNotEmpty && '$parent.$id'.length > 15) {
      errors.add('VLAN 接口名不能超过 15 个字符（Linux 限制）');
    }
    _validateIpFields(v, errors);
  }

  final entries = <_IpEntry>[];
  if (inp.bond.enabled &&
      !bondInBridge &&
      inp.bond.ipMode == IpMode.static &&
      parseCidr(inp.bond.address.trim()) != null) {
    entries.add(
      _IpEntry(
        name: bondName,
        cidr: inp.bond.address.trim(),
        gateway: inp.bond.gateway.trim(),
      ),
    );
  }
  if (inp.bridge.enabled &&
      inp.bridge.ipMode == IpMode.static &&
      parseCidr(inp.bridge.address.trim()) != null) {
    entries.add(
      _IpEntry(
        name: bridgeName,
        cidr: inp.bridge.address.trim(),
        gateway: inp.bridge.gateway.trim(),
      ),
    );
  }
  for (final v in inp.vlans) {
    if (v.ipMode == IpMode.static && parseCidr(v.address.trim()) != null) {
      entries.add(
        _IpEntry(
          name: '${v.parent.trim()}.${v.id.trim()}',
          cidr: v.address.trim(),
          gateway: v.gateway.trim(),
        ),
      );
    }
  }
  final ips = entries.map((e) => e.cidr.split('/')[0]).toList();
  if (ips.toSet().length != ips.length) errors.add('存在重复的 IP 地址');
  var subnetClash = false;
  for (var i = 0; i < entries.length; i++) {
    for (var j = i + 1; j < entries.length; j++) {
      if (sameSubnet(entries[i].cidr, entries[j].cidr)) subnetClash = true;
    }
  }
  if (subnetClash) errors.add('存在相同网段的多个接口地址，请调整网络规划');
  if (entries.where((e) => e.gateway.isNotEmpty).length > 1) {
    errors.add('存在多个默认网关，请只保留一个接口的默认网关');
  }
  return errors;
}

class _IpEntry {
  const _IpEntry({
    required this.name,
    required this.cidr,
    required this.gateway,
  });

  final String name;
  final String cidr;
  final String gateway;
}

bool _usesHashPolicy(BondMode mode) =>
    mode == BondMode.lacp ||
    mode == BondMode.balanceXor ||
    mode == BondMode.balanceTlb ||
    mode == BondMode.balanceAlb;

String _bondOptionString(BondConfig b) {
  final opts = <String>['mode=${b.mode.value}', 'miimon=${b.miimon.trim()}'];
  if (b.mode == BondMode.lacp) opts.add('lacp_rate=${b.lacpRate.name}');
  if (_usesHashPolicy(b.mode)) opts.add('xmit_hash_policy=${b.hashPolicy}');
  return opts.join(',');
}

List<String> _nmcliIpLines(String name, IpConfig ip) {
  final lines = <String>[];
  if (ip.ipMode == IpMode.static) {
    var line =
        'nmcli connection modify "$name" ipv4.method manual ipv4.addresses ${ip.address.trim()}';
    if (ip.gateway.trim().isNotEmpty) {
      line += ' ipv4.gateway ${ip.gateway.trim()}';
    }
    final dns = parseDns(ip.dns);
    if (dns.isNotEmpty) line += ' ipv4.dns "${dns.join(' ')}"';
    lines.add(line);
  } else if (ip.ipMode == IpMode.dhcp) {
    lines.add('nmcli connection modify "$name" ipv4.method auto');
  } else {
    lines.add(
      'nmcli connection modify "$name" ipv4.method disabled ipv6.method disabled',
    );
  }
  lines.add('nmcli connection modify "$name" connection.autoconnect yes');
  return lines;
}

String buildNmcli(NetInput inp) {
  final bond = inp.bond;
  final br = inp.bridge;
  final bondName = bond.name.trim().isEmpty ? 'bond0' : bond.name.trim();
  final brName = br.name.trim().isEmpty ? 'br0' : br.name.trim();
  final bondInBridge =
      bond.enabled && br.enabled && br.members.contains(bondName);
  final vlanNames = inp.vlans
      .map(
        (v) =>
            '${v.parent.trim().isEmpty ? 'eth0' : v.parent.trim()}.${v.id.trim().isEmpty ? '0' : v.id.trim()}',
      )
      .toList();
  final slaveCons = bond.enabled
      ? bond.slaves.map((s) => 'bond-slave-$s').toList()
      : <String>[];
  final bridgePhys = br.enabled
      ? br.members.where((m) => !(bond.enabled && m == bondName)).toList()
      : <String>[];
  final bridgeCons = bridgePhys.map((m) => 'bridge-slave-$m').toList();

  final deleteCons = <String>[];
  if (bond.enabled) deleteCons.add(bondName);
  if (br.enabled) deleteCons.add(brName);
  deleteCons.addAll(slaveCons);
  deleteCons.addAll(bridgeCons);
  deleteCons.addAll(vlanNames);

  final lines = <String>[];
  lines.add('#!/usr/bin/env bash');
  lines.add('# 由 MagicTools「网卡 Bond/Bridge/VLAN 配置生成器」生成');
  lines.add('# 建议在 IPMI / 云控制台 / 本地终端执行，避免 SSH 断线');
  lines.add('set -euo pipefail');
  lines.add('# 1. 删除同名连接（可重复执行）');
  lines.add('for con in ${deleteCons.map((x) => '"$x"').join(' ')}; do');
  lines.add('  nmcli connection delete "\$con" 2>/dev/null || true');
  lines.add('done');
  lines.add('# 2. 删除占用物理网卡的旧连接（执行前可先用 nmcli connection show 确认）');
  final nics = parseNics(inp.nics);
  lines.add('for dev in ${nics.join(' ')}; do');
  lines.add(
    '  nmcli -t -f UUID,DEVICE connection show | awk -F: -v dev="\$dev" \'\$2 == dev {print \$1}\' | while read -r uuid; do',
  );
  lines.add('    [ -n "\$uuid" ] && nmcli connection delete "\$uuid" || true');
  lines.add('  done');
  lines.add('done');

  if (bond.enabled) {
    lines.add('# 3. 创建 Bond $bondName');
    lines.add(
      'nmcli connection add type bond con-name "$bondName" ifname "$bondName" bond.options "${_bondOptionString(bond)}"',
    );
    if (!bondInBridge) lines.addAll(_nmcliIpLines(bondName, bond));
    for (final s in bond.slaves) {
      lines.add(
        'nmcli connection add type ethernet con-name "bond-slave-$s" ifname "$s" master "$bondName"',
      );
      lines.add(
        'nmcli connection modify "bond-slave-$s" ipv4.method disabled ipv6.method disabled connection.autoconnect yes',
      );
    }
  }

  if (br.enabled) {
    lines.add('# 4. 创建 Bridge $brName');
    lines.add(
      'nmcli connection add type bridge con-name "$brName" ifname "$brName"',
    );
    final stp = br.stp ? 'yes' : 'no';
    lines.add(
      'nmcli connection modify "$brName" bridge.stp $stp bridge.priority ${br.priority.trim()} bridge.forward-delay ${br.forwardDelay.trim()} bridge.hello-time ${br.helloTime.trim()}',
    );
    lines.addAll(_nmcliIpLines(brName, br));
    if (bondInBridge) {
      lines.add('# Bond $bondName 作为 Bridge 成员，不单独配置 IP');
      lines.add('nmcli connection modify "$bondName" master "$brName"');
    }
    for (final m in bridgePhys) {
      lines.add(
        'nmcli connection add type ethernet con-name "bridge-slave-$m" ifname "$m" master "$brName"',
      );
      lines.add(
        'nmcli connection modify "bridge-slave-$m" ipv4.method disabled ipv6.method disabled connection.autoconnect yes',
      );
    }
  }

  if (inp.vlans.isNotEmpty) {
    lines.add('# 5. 创建 VLAN 子接口');
    for (final v in inp.vlans) {
      final parent = v.parent.trim().isEmpty ? 'eth0' : v.parent.trim();
      final id = v.id.trim().isEmpty ? '0' : v.id.trim();
      final name = '$parent.$id';
      lines.add(
        'nmcli connection add type vlan con-name "$name" ifname "$name" dev "$parent" id $id',
      );
      lines.addAll(_nmcliIpLines(name, v));
    }
  }

  final activate = <String>[];
  if (bond.enabled) activate.add(bondName);
  if (br.enabled) activate.add(brName);
  activate.addAll(slaveCons);
  activate.addAll(bridgeCons);
  activate.addAll(vlanNames);
  lines.add('# 7. 激活连接（主设备与父接口在前）');
  for (final c in activate) {
    lines.add('nmcli connection up "$c"');
  }
  lines.add('# 8. 查看结果');
  lines.add('nmcli device status');
  lines.add('ip -br addr');
  return lines.join('\n');
}

List<String> _yamlIpLines(IpConfig ip, String indent) {
  final out = <String>[];
  if (ip.ipMode == IpMode.static) {
    out.add('${indent}addresses: [${ip.address.trim()}]');
    if (ip.gateway.trim().isNotEmpty) {
      out.add('${indent}routes:');
      out.add('$indent  - to: default');
      out.add('$indent    via: ${ip.gateway.trim()}');
    }
    final dns = parseDns(ip.dns);
    if (dns.isNotEmpty) {
      out.add('${indent}nameservers:');
      out.add('$indent  addresses: [${dns.join(', ')}]');
    }
  } else if (ip.ipMode == IpMode.dhcp) {
    out.add('${indent}dhcp4: true');
  }
  return out;
}

String buildNetplan(NetInput inp) {
  final bond = inp.bond;
  final br = inp.bridge;
  final bondName = bond.name.trim().isEmpty ? 'bond0' : bond.name.trim();
  final brName = br.name.trim().isEmpty ? 'br0' : br.name.trim();
  final bondInBridge =
      bond.enabled && br.enabled && br.members.contains(bondName);
  final nics = parseNics(inp.nics);
  final lines = <String>[];
  lines.add(
    '# 由 MagicTools 生成 - netplan 配置（建议保存为 /etc/netplan/01-magic-tools.yaml）',
  );
  lines.add('network:');
  lines.add('  version: 2');
  lines.add('  renderer: networkd');
  lines.add('  ethernets:');
  for (final n in nics) {
    lines.add('    $n: {}');
  }
  if (nics.isEmpty) lines.add('    {}');

  if (bond.enabled) {
    lines.add('  bonds:');
    lines.add('    $bondName:');
    lines.add('      interfaces: [${bond.slaves.join(', ')}]');
    lines.add('      parameters:');
    lines.add('        mode: ${bond.mode.value}');
    lines.add('        mii-monitor-interval: ${bond.miimon.trim()}');
    if (bond.mode == BondMode.lacp) {
      lines.add('        lacp-rate: ${bond.lacpRate.name}');
    }
    if (_usesHashPolicy(bond.mode)) {
      lines.add('        transmit-hash-policy: ${bond.hashPolicy}');
    }
    if (!bondInBridge) lines.addAll(_yamlIpLines(bond, '      '));
  }

  if (br.enabled) {
    lines.add('  bridges:');
    lines.add('    $brName:');
    lines.add('      interfaces: [${br.members.join(', ')}]');
    lines.add('      parameters:');
    lines.add('        stp: ${br.stp ? 'true' : 'false'}');
    lines.add('        priority: ${br.priority.trim()}');
    lines.add('        forward-delay: ${br.forwardDelay.trim()}');
    lines.add('        hello-time: ${br.helloTime.trim()}');
    lines.addAll(_yamlIpLines(br, '      '));
  }

  if (inp.vlans.isNotEmpty) {
    lines.add('  vlans:');
    for (final v in inp.vlans) {
      final parent = v.parent.trim().isEmpty ? 'eth0' : v.parent.trim();
      final id = v.id.trim().isEmpty ? '0' : v.id.trim();
      lines.add('    $parent.$id:');
      lines.add('      id: $id');
      lines.add('      link: $parent');
      lines.addAll(_yamlIpLines(v, '      '));
    }
  }
  return lines.join('\n');
}

List<String> _ifcfgIpLines(IpConfig ip) {
  final out = <String>[];
  if (ip.ipMode == IpMode.static) {
    final cidr = parseCidr(ip.address.trim());
    final ipOnly = cidr != null ? cidr.ip : ip.address.trim();
    out.add('BOOTPROTO=none');
    if (ipOnly.isNotEmpty) out.add('IPADDR=$ipOnly');
    if (cidr != null) out.add('PREFIX=${cidr.prefix}');
    if (ip.gateway.trim().isNotEmpty) {
      out.add('GATEWAY=${ip.gateway.trim()}');
    }
    final dns = parseDns(ip.dns);
    for (var i = 0; i < dns.length; i++) {
      out.add('DNS${i + 1}=${dns[i]}');
    }
  } else if (ip.ipMode == IpMode.dhcp) {
    out.add('BOOTPROTO=dhcp');
  } else {
    out.add('BOOTPROTO=none');
  }
  out.add('ONBOOT=yes');
  return out;
}

String buildIfcfg(NetInput inp) {
  final bond = inp.bond;
  final br = inp.bridge;
  final bondName = bond.name.trim().isEmpty ? 'bond0' : bond.name.trim();
  final brName = br.name.trim().isEmpty ? 'br0' : br.name.trim();
  final bondInBridge =
      bond.enabled && br.enabled && br.members.contains(bondName);
  final blocks = <String>[];

  if (bond.enabled) {
    final lines = <String>['# /etc/sysconfig/network-scripts/ifcfg-$bondName'];
    lines.addAll(<String>[
      'DEVICE=$bondName',
      'NAME=$bondName',
      'TYPE=Bond',
      'BONDING_MASTER=yes',
    ]);
    lines.add('BONDING_OPTS="${_bondOptionString(bond).replaceAll(',', ' ')}"');
    if (!bondInBridge) {
      lines.addAll(_ifcfgIpLines(bond));
    } else {
      lines.addAll(<String>['BOOTPROTO=none', 'ONBOOT=yes']);
    }
    blocks.add(lines.join('\n'));
  }
  if (br.enabled) {
    final lines = <String>['# /etc/sysconfig/network-scripts/ifcfg-$brName'];
    lines.addAll(<String>['DEVICE=$brName', 'NAME=$brName', 'TYPE=Bridge']);
    lines.addAll(<String>[
      'STP=${br.stp ? 'yes' : 'no'}',
      'PRIORITY=${br.priority.trim()}',
    ]);
    lines.add('DELAY=${br.forwardDelay.trim()}');
    lines.addAll(_ifcfgIpLines(br));
    blocks.add(lines.join('\n'));
  }
  if (bond.enabled) {
    for (final s in bond.slaves) {
      final lines = <String>['# /etc/sysconfig/network-scripts/ifcfg-$s'];
      lines.addAll(<String>[
        'DEVICE=$s',
        'NAME=$s',
        'TYPE=Ethernet',
        'MASTER=$bondName',
        'SLAVE=yes',
        'BOOTPROTO=none',
        'ONBOOT=yes',
      ]);
      blocks.add(lines.join('\n'));
    }
  }
  if (br.enabled) {
    for (final m in br.members) {
      if (bond.enabled && m == bondName) {
        blocks.add(
          <String>[
            '# 将 $bondName 桥接到 $brName（请在 $bondName 的 ifcfg 中追加下面一行）',
            'BRIDGE=$brName',
          ].join('\n'),
        );
      } else {
        final lines = <String>['# /etc/sysconfig/network-scripts/ifcfg-$m'];
        lines.addAll(<String>[
          'DEVICE=$m',
          'NAME=$m',
          'TYPE=Ethernet',
          'BRIDGE=$brName',
          'BOOTPROTO=none',
          'ONBOOT=yes',
        ]);
        blocks.add(lines.join('\n'));
      }
    }
  }
  for (final v in inp.vlans) {
    final parent = v.parent.trim().isEmpty ? 'eth0' : v.parent.trim();
    final id = v.id.trim().isEmpty ? '0' : v.id.trim();
    final name = '$parent.$id';
    final lines = <String>['# /etc/sysconfig/network-scripts/ifcfg-$name'];
    lines.addAll(<String>[
      'DEVICE=$name',
      'NAME=$name',
      'TYPE=Vlan',
      'PHYSDEV=$parent',
      'VLAN=yes',
      'VID=$id',
    ]);
    lines.addAll(_ifcfgIpLines(v));
    blocks.add(lines.join('\n'));
  }
  return blocks.join('\n\n');
}

List<String> _networkIpLines(IpConfig ip) {
  final out = <String>[];
  if (ip.ipMode == IpMode.static) {
    out.add('Address=${ip.address.trim()}');
    if (ip.gateway.trim().isNotEmpty) {
      out.add('Gateway=${ip.gateway.trim()}');
    }
    final dns = parseDns(ip.dns);
    if (dns.isNotEmpty) out.add('DNS=${dns.join(' ')}');
  } else if (ip.ipMode == IpMode.dhcp) {
    out.add('DHCP=ipv4');
  }
  return out;
}

String buildNetworkd(NetInput inp) {
  final bond = inp.bond;
  final br = inp.bridge;
  final bondName = bond.name.trim().isEmpty ? 'bond0' : bond.name.trim();
  final brName = br.name.trim().isEmpty ? 'br0' : br.name.trim();
  final bondInBridge =
      bond.enabled && br.enabled && br.members.contains(bondName);
  final blocks = <String>[];

  if (bond.enabled) {
    final dev = <String>[
      '# /etc/systemd/network/10-$bondName.netdev',
      '[NetDev]',
      'Name=$bondName',
      'Kind=bond',
      '',
      '[Bond]',
      'Mode=${bond.mode.value}',
      'MIIMonitorSec=${bond.miimon.trim()}ms',
    ];
    if (bond.mode == BondMode.lacp) {
      dev.add('LACPTransmitRate=${bond.lacpRate.name}');
    }
    if (_usesHashPolicy(bond.mode)) {
      dev.add('TransmitHashPolicy=${bond.hashPolicy}');
    }
    blocks.add(dev.join('\n'));
    final net = <String>[
      '# /etc/systemd/network/10-$bondName.network',
      '[Match]',
      'Name=$bondName',
      '',
      '[Network]',
    ];
    if (!bondInBridge) {
      net.addAll(_networkIpLines(bond));
    } else {
      net.add('LinkLocalAddressing=no');
    }
    if (bondInBridge) net.add('Bridge=$brName');
    blocks.add(net.join('\n'));
  }
  if (br.enabled) {
    final dev = <String>[
      '# /etc/systemd/network/10-$brName.netdev',
      '[NetDev]',
      'Name=$brName',
      'Kind=bridge',
      '',
      '[Bridge]',
      'STP=${br.stp ? 'yes' : 'no'}',
      'Priority=${br.priority.trim()}',
      'ForwardDelaySec=${br.forwardDelay.trim()}',
      'HelloTimeSec=${br.helloTime.trim()}',
    ];
    blocks.add(dev.join('\n'));
    final net = <String>[
      '# /etc/systemd/network/10-$brName.network',
      '[Match]',
      'Name=$brName',
      '',
      '[Network]',
    ];
    net.addAll(_networkIpLines(br));
    blocks.add(net.join('\n'));
  }
  if (bond.enabled) {
    for (final s in bond.slaves) {
      blocks.add(
        <String>[
          '# /etc/systemd/network/10-$s.network',
          '[Match]',
          'Name=$s',
          '',
          '[Network]',
          'Bond=$bondName',
          'LinkLocalAddressing=no',
        ].join('\n'),
      );
    }
  }
  if (br.enabled) {
    for (final m in br.members) {
      if (bond.enabled && m == bondName) continue;
      blocks.add(
        <String>[
          '# /etc/systemd/network/10-$m.network',
          '[Match]',
          'Name=$m',
          '',
          '[Network]',
          'Bridge=$brName',
          'LinkLocalAddressing=no',
        ].join('\n'),
      );
    }
  }
  for (final v in inp.vlans) {
    final parent = v.parent.trim().isEmpty ? 'eth0' : v.parent.trim();
    final id = v.id.trim().isEmpty ? '0' : v.id.trim();
    final name = '$parent.$id';
    blocks.add(
      <String>[
        '# /etc/systemd/network/10-$name.netdev',
        '[NetDev]',
        'Name=$name',
        'Kind=vlan',
        '',
        '[VLAN]',
        'Id=$id',
      ].join('\n'),
    );
    final net = <String>[
      '# /etc/systemd/network/10-$name.network',
      '[Match]',
      'Name=$name',
      '',
      '[Network]',
    ];
    net.addAll(_networkIpLines(v));
    blocks.add(net.join('\n'));
  }
  return blocks.join('\n\n');
}

String buildDeploySteps(NetInput inp) {
  final bondName = inp.bond.enabled
      ? (inp.bond.name.trim().isEmpty ? 'bond0' : inp.bond.name.trim())
      : '';
  final lines = <String>[
    '# 1. 备份现有网络配置',
    'sudo cp -a /etc/NetworkManager/system-connections /root/nm-backup-\$(date +%F) 2>/dev/null || true',
    'sudo cp -a /etc/netplan /root/netplan-backup-\$(date +%F) 2>/dev/null || true',
    'sudo cp -a /etc/sysconfig/network-scripts /root/ifcfg-backup-\$(date +%F) 2>/dev/null || true',
    'sudo cp -a /etc/systemd/network /root/networkd-backup-\$(date +%F) 2>/dev/null || true',
    '# 2. 请在 IPMI / 云控制台 / 本地终端操作，不要仅依赖 SSH',
    '# 3. 应用配置（按实际使用的网络管理后端选择一种，不要重复接管同一批网卡）',
    'sudo nmcli connection reload',
    'sudo netplan try   # 60 秒内不确认会自动回滚',
    'sudo netplan apply',
    'sudo systemctl restart systemd-networkd',
    '# 4. 验证结果',
    'ip -br link',
    'ip -br addr',
  ];
  if (bondName.isNotEmpty) lines.add('cat /proc/net/bonding/$bondName');
  lines.addAll(<String>[
    '# 5. 回滚（示例，按实际后端选择）',
    'sudo cp -a /root/nm-backup-\$(date +%F)/. /etc/NetworkManager/system-connections/',
    'sudo cp -a /root/netplan-backup-\$(date +%F)/. /etc/netplan/ && sudo netplan apply',
    'sudo cp -a /root/ifcfg-backup-\$(date +%F)/. /etc/sysconfig/network-scripts/ && sudo systemctl restart network',
  ]);
  return lines.join('\n');
}

List<NetRisk> checkNetRisks(NetInput inp) {
  final risks = <NetRisk>[];
  final bond = inp.bond;
  final br = inp.bridge;
  final bondName = bond.name.trim().isEmpty ? 'bond0' : bond.name.trim();
  final bondInBridge =
      bond.enabled && br.enabled && br.members.contains(bondName);
  if (bond.enabled && bond.mode == BondMode.lacp) {
    risks.add(
      const NetRisk(
        level: RiskLevel.medium,
        text: '802.3ad（LACP）需要交换机端口配置同一聚合组，且两端速率、双工与 VLAN 放行一致',
      ),
    );
  }
  if (bond.enabled && bond.mode == BondMode.activeBackup) {
    risks.add(
      const NetRisk(
        level: RiskLevel.low,
        text: 'active-backup 主备模式交换机无需聚合配置，但需确认备链路物理连通',
      ),
    );
  }
  if (bondInBridge && bond.ipMode != IpMode.none) {
    risks.add(
      NetRisk(
        level: RiskLevel.medium,
        text: 'Bond {name} 作为 Bridge 成员端口时不应配置 IP，已自动忽略其 IP（IP 应配置在 Bridge 上）',
        vars: <String, String>{'name': bondName},
      ),
    );
  }
  if (br.enabled && !br.stp) {
    risks.add(
      const NetRisk(level: RiskLevel.low, text: 'Bridge 已关闭 STP：请确认拓扑中不存在二层环路'),
    );
  }
  if ((bond.enabled && !bondInBridge && bond.ipMode == IpMode.dhcp) ||
      (br.enabled && br.ipMode == IpMode.dhcp)) {
    risks.add(
      const NetRisk(
        level: RiskLevel.low,
        text: 'DHCP 获取地址时，请确保网络中存在可用的 DHCP 服务器并保留租约记录',
      ),
    );
  }
  if (inp.vlans.isNotEmpty) {
    risks.add(
      const NetRisk(
        level: RiskLevel.low,
        text: 'VLAN 对端交换机端口需配置为 Trunk 并放行对应 VLAN ID',
      ),
    );
  }
  final gatewayChecks = <_GatewayCheck>[];
  if (bond.enabled && !bondInBridge) {
    gatewayChecks.add(_GatewayCheck(name: bondName, ip: bond));
  }
  if (br.enabled) {
    gatewayChecks.add(
      _GatewayCheck(
        name: br.name.trim().isEmpty ? 'br0' : br.name.trim(),
        ip: br,
      ),
    );
  }
  for (final v in inp.vlans) {
    gatewayChecks.add(
      _GatewayCheck(name: '${v.parent.trim()}.${v.id.trim()}', ip: v),
    );
  }
  for (final g in gatewayChecks) {
    if (g.ip.ipMode != IpMode.static || g.ip.gateway.trim().isEmpty) continue;
    final cidr = parseCidr(g.ip.address.trim());
    final gw = g.ip.gateway.trim();
    if (cidr != null &&
        isValidIpv4(gw) &&
        !sameSubnet(g.ip.address.trim(), '$gw/${cidr.prefix}')) {
      risks.add(
        NetRisk(
          level: RiskLevel.low,
          text: '默认网关 {gw} 不在接口 {name} 的网段内，请确认地址与掩码',
          vars: <String, String>{'gw': gw, 'name': g.name},
        ),
      );
    }
  }
  return risks;
}

class _GatewayCheck {
  const _GatewayCheck({required this.name, required this.ip});

  final String name;
  final IpConfig ip;
}

RiskLevel overallNetRisk(List<NetRisk> risks) {
  if (risks.any((x) => x.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((x) => x.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}

/// 把 `{name}` / `{gw}` 占位符替换成实际值（等价于 magic-tools 的 `uT`）。
String formatNetText(String text, [Map<String, String>? vars]) {
  if (vars == null || vars.isEmpty) return text;
  var out = text;
  for (final e in vars.entries) {
    out = out.replaceAll('{${e.key}}', e.value);
  }
  return out;
}
