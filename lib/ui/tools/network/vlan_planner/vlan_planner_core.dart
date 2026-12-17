// VLAN 规划工具：按基础网段批量切分 VLAN 网段，生成规划表与设备配置骨架。
import '../netaddr.dart';

class VlanPlanRow {
  const VlanPlanRow({
    required this.vlanId,
    required this.name,
    required this.network,
    required this.cidr,
    required this.prefix,
    required this.mask,
    required this.first,
    required this.last,
    required this.broadcast,
    required this.usable,
  });

  final int vlanId;
  final String name;
  final String network;
  final String cidr;
  final int prefix;
  final String mask;
  final String first;
  final String last;
  final String broadcast;
  final int usable;
}

class VlanPlanResult {
  const VlanPlanResult({
    required this.base,
    required this.startVlan,
    required this.count,
    required this.newPrefix,
    required this.rows,
    this.error,
  });

  final String base;
  final int startVlan;
  final int count;
  final int newPrefix;
  final List<VlanPlanRow> rows;
  final String? error;
}

const int kMaxVlanPlan = 256;

int _ceilLog2(int n) {
  var bits = 0;
  var v = 1;
  while (v < n) {
    v <<= 1;
    bits++;
  }
  return bits;
}

/// 规划 VLAN 网段：count 个 VLAN，startVlan 起始 ID，targetPrefix 可选。
VlanPlanResult planVlans(
  String baseCidr,
  int? startVlan,
  int? count,
  int? targetPrefix,
) {
  VlanPlanResult fail(String code) => VlanPlanResult(
    base: '',
    startVlan: 0,
    count: 0,
    newPrefix: 0,
    rows: const [],
    error: code,
  );
  final parsed = parseCidr(baseCidr);
  if (parsed == null) return fail('invalidCidr');
  if (count == null || count < 1 || count > kMaxVlanPlan) {
    return fail('invalidCount');
  }
  if (startVlan == null || startVlan < 1 || startVlan > 4094) {
    return fail('invalidVlan');
  }
  if (startVlan + count - 1 > 4094) return fail('vlanOverflow');
  int newPrefix;
  if (targetPrefix != null) {
    if (targetPrefix < 0 || targetPrefix > 32) return fail('invalidPrefix');
    if (targetPrefix < parsed.prefix) return fail('prefixTooSmall');
    if ((1 << (targetPrefix - parsed.prefix)) < count) {
      return fail('notEnoughSubnets');
    }
    newPrefix = targetPrefix;
  } else {
    final bits = _ceilLog2(count);
    newPrefix = parsed.prefix + bits;
    if (newPrefix > 32) return fail('prefixTooSmall');
  }
  final baseMask = prefixToMaskInt(parsed.prefix);
  final baseNet = (parsed.ip & baseMask) & 0xffffffff;
  final step = 1 << (32 - newPrefix);
  final mask = intToIpv4(prefixToMaskInt(newPrefix));
  final rows = <VlanPlanRow>[];
  for (var i = 0; i < count; i++) {
    final netInt = (baseNet + i * step) & 0xffffffff;
    final info = subnetInfo(netInt, newPrefix);
    final vlanId = startVlan + i;
    rows.add(
      VlanPlanRow(
        vlanId: vlanId,
        name: 'VLAN$vlanId',
        network: info.network,
        cidr: '${info.network}/$newPrefix',
        prefix: newPrefix,
        mask: mask,
        first: info.first ?? info.network,
        last: info.last ?? info.broadcast,
        broadcast: info.broadcast,
        usable: info.usable,
      ),
    );
  }
  return VlanPlanResult(
    base: '${intToIpv4(baseNet)}/${parsed.prefix}',
    startVlan: startVlan,
    count: count,
    newPrefix: newPrefix,
    rows: rows,
  );
}

/// 生成设备配置骨架 (Cisco / 华为)。
String buildVlanConfig(List<VlanPlanRow> rows, String vendor) {
  if (rows.isEmpty) return '';
  if (vendor == 'cisco') {
    return rows
        .map(
          (r) => [
            'vlan ${r.vlanId}',
            ' name ${r.name}',
            ' exit',
            'interface Vlan${r.vlanId}',
            ' ip address ${r.first} ${r.mask}',
            ' no shutdown',
            ' exit',
          ].join('\n'),
        )
        .join('\n');
  }
  return rows
      .map(
        (r) => [
          'vlan ${r.vlanId}',
          ' description ${r.name}',
          ' quit',
          'interface Vlanif${r.vlanId}',
          ' ip address ${r.first} ${r.prefix}',
          ' quit',
        ].join('\n'),
      )
      .join('\n');
}

/// 规划表 CSV。
String planToCsv(List<VlanPlanRow> rows) {
  const head = 'VLAN ID,Name,Network,Mask,Gateway,Usable Range,Broadcast';
  final lines = rows
      .map(
        (r) =>
            '${r.vlanId},${r.name},${r.cidr},${r.mask},${r.first},${r.first} - ${r.last},${r.broadcast}',
      )
      .toList();
  return [head, ...lines].join('\n');
}

const String kVlanPlanSampleCidr = '192.168.0.0/16';
const String kVlanPlanSampleStart = '10';
const String kVlanPlanSampleCount = '6';
