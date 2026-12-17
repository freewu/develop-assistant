// IPv6 子网计算器：输入 IPv6 前缀，算子网并做压缩/展开。
import '../netaddr.dart';

class Ipv6SubnetRow {
  const Ipv6SubnetRow({
    required this.index,
    required this.compressed,
    required this.full,
    required this.cidr,
  });

  final int index;
  final String compressed;
  final String full;
  final String cidr;
}

class Ipv6SubnetResult {
  const Ipv6SubnetResult({
    required this.inputValue,
    required this.compressed,
    required this.full,
    required this.networkCompressed,
    required this.networkFull,
    required this.networkCidr,
    required this.prefix,
    required this.targetPrefix,
    required this.subnetCount,
    required this.rangeStart,
    required this.rangeEnd,
    required this.totalAddresses,
    required this.subnets,
    required this.truncated,
    this.error,
  });

  final String inputValue;
  final String compressed;
  final String full;
  final String networkCompressed;
  final String networkFull;
  final String networkCidr;
  final int prefix;
  final int targetPrefix;
  final String subnetCount;
  final String rangeStart;
  final String rangeEnd;
  final String totalAddresses;
  final List<Ipv6SubnetRow> subnets;
  final bool truncated;
  final String? error;
}

const int kIpv6SubnetLimit = 8;

Ipv6SubnetResult _ipv6Error(String code) => Ipv6SubnetResult(
  inputValue: '',
  compressed: '',
  full: '',
  networkCompressed: '',
  networkFull: '',
  networkCidr: '',
  prefix: 0,
  targetPrefix: 0,
  subnetCount: '',
  rangeStart: '',
  rangeEnd: '',
  totalAddresses: '',
  subnets: const [],
  truncated: false,
  error: code,
);

/// 计算 IPv6 子网信息与首批子网列表。
Ipv6SubnetResult calcIpv6Subnet(
  String input,
  int? targetPrefix, {
  int limit = kIpv6SubnetLimit,
}) {
  final parsed = parseIpv6Cidr(input);
  if (parsed == null) return _ipv6Error('invalidInput');
  final value = parsed.value;
  final prefix = parsed.prefix;
  final target = targetPrefix ?? prefix;
  if (target < 0 || target > 128) return _ipv6Error('invalidTarget');
  if (target < prefix) return _ipv6Error('targetTooSmall');
  final mask = ipv6Mask(prefix);
  final network = value & mask;
  final all = (BigInt.one << 128) - BigInt.one;
  final rangeEnd = network | (all ^ mask);
  final diff = target - prefix;
  final subnetCount = BigInt.one << diff;
  final subnetSize = BigInt.one << (128 - target);
  final showCount = subnetCount < BigInt.from(limit)
      ? subnetCount.toInt()
      : limit;
  final subnets = <Ipv6SubnetRow>[];
  for (var i = 0; i < showCount; i++) {
    final net = network + BigInt.from(i) * subnetSize;
    final compressed = formatIpv6Compressed(net);
    subnets.add(
      Ipv6SubnetRow(
        index: i + 1,
        compressed: compressed,
        full: formatIpv6Full(net),
        cidr: '$compressed/$target',
      ),
    );
  }
  return Ipv6SubnetResult(
    inputValue: formatIpv6Compressed(value),
    compressed: formatIpv6Compressed(value),
    full: formatIpv6Full(value),
    networkCompressed: formatIpv6Compressed(network),
    networkFull: formatIpv6Full(network),
    networkCidr: '${formatIpv6Compressed(network)}/$prefix',
    prefix: prefix,
    targetPrefix: target,
    subnetCount: subnetCount.toString(),
    rangeStart: formatIpv6Compressed(network),
    rangeEnd: formatIpv6Compressed(rangeEnd),
    totalAddresses: (BigInt.one << (128 - prefix)).toString(),
    subnets: subnets,
    truncated: subnetCount > BigInt.from(limit),
  );
}

const List<String> kIpv6Samples = [
  '2001:db8::/32',
  '2001:db8:abcd::/48',
  'fd00:1234::/64',
  '::/64',
];
