// VLAN 隔离可视化：编排端口 VLAN 与 Trunk，画出广播域隔离。

class VlanPortConfig {
  const VlanPortConfig({
    required this.port,
    required this.mode,
    required this.vlan,
    required this.allowed,
  });

  final String port;

  /// 'access' | 'trunk'
  final String mode;
  final int? vlan;
  final List<int> allowed;
}

class BroadcastDomain {
  const BroadcastDomain({
    required this.vlan,
    required this.accessPorts,
    required this.trunkPorts,
  });

  final int vlan;
  final List<String> accessPorts;
  final List<String> trunkPorts;
}

class VlanVisualizeResult {
  const VlanVisualizeResult({
    required this.ports,
    required this.domains,
    required this.trunkPorts,
    required this.trunkVlans,
    required this.broadcastDomainCount,
    required this.invalid,
    required this.errors,
  });

  final List<VlanPortConfig> ports;
  final List<BroadcastDomain> domains;
  final List<String> trunkPorts;
  final List<int> trunkVlans;
  final int broadcastDomainCount;
  final List<String> invalid;
  final List<String> errors;
}

const String kVlanVisSample = '''Gi0/1 access 10
Gi0/2 access 10
Gi0/3 access 20
Gi0/4 access 20
Gi0/5 access 30
Gi0/24 trunk 10,20,30''';

/// 解析单行 `端口 access <vlan>` 或 `端口 trunk <vlan,列表>`。
VlanPortConfig? parseVlanPortLine(String line) {
  final parts = line
      .trim()
      .split(RegExp(r'\s+'))
      .where((s) => s.isNotEmpty)
      .toList();
  if (parts.length < 3) return null;
  final port = parts[0];
  final mode = parts[1].toLowerCase();
  final vlanRaw = parts[2];
  if (mode != 'access' && mode != 'trunk') return null;
  if (mode == 'access') {
    if (!RegExp(r'^\d+$').hasMatch(vlanRaw)) return null;
    final vlan = int.tryParse(vlanRaw);
    if (vlan == null || vlan < 1 || vlan > 4094) return null;
    return VlanPortConfig(
      port: port,
      mode: 'access',
      vlan: vlan,
      allowed: [vlan],
    );
  }
  final list = vlanRaw
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (list.isEmpty) return null;
  final allowed = <int>[];
  for (final item in list) {
    if (!RegExp(r'^\d+$').hasMatch(item)) return null;
    final v = int.tryParse(item);
    if (v == null || v < 1 || v > 4094) return null;
    if (!allowed.contains(v)) allowed.add(v);
  }
  allowed.sort();
  return VlanPortConfig(
    port: port,
    mode: 'trunk',
    vlan: null,
    allowed: allowed,
  );
}

/// 解析端口编排并计算广播域。
VlanVisualizeResult visualizeVlans(String text) {
  final ports = <VlanPortConfig>[];
  final invalid = <String>[];
  final errors = <String>[];
  final seen = <String>{};
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final p = parseVlanPortLine(line);
    if (p == null) {
      invalid.add(line);
      continue;
    }
    if (seen.contains(p.port)) {
      errors.add(p.port);
      continue;
    }
    seen.add(p.port);
    ports.add(p);
  }
  final vlanSet = <int>{};
  for (final p in ports) {
    if (p.mode == 'access' && p.vlan != null) {
      vlanSet.add(p.vlan!);
    } else {
      vlanSet.addAll(p.allowed);
    }
  }
  final sortedVlans = vlanSet.toList()..sort();
  final domains = <BroadcastDomain>[];
  for (final vlan in sortedVlans) {
    domains.add(
      BroadcastDomain(
        vlan: vlan,
        accessPorts: [
          for (final p in ports)
            if (p.mode == 'access' && p.vlan == vlan) p.port,
        ],
        trunkPorts: [
          for (final p in ports)
            if (p.mode == 'trunk' && p.allowed.contains(vlan)) p.port,
        ],
      ),
    );
  }
  final trunkPorts = [
    for (final p in ports)
      if (p.mode == 'trunk') p.port,
  ];
  final trunkSet = <int>{};
  for (final p in ports) {
    if (p.mode == 'trunk') trunkSet.addAll(p.allowed);
  }
  final trunkVlans = trunkSet.toList()..sort();
  return VlanVisualizeResult(
    ports: ports,
    domains: domains,
    trunkPorts: trunkPorts,
    trunkVlans: trunkVlans,
    broadcastDomainCount: domains
        .where((d) => d.accessPorts.isNotEmpty)
        .length,
    invalid: invalid,
    errors: errors,
  );
}

const List<int> kVlanDomainColorIdx = [0, 1, 2, 3, 4, 5, 6, 7];
