// 子网划分工具：按目标前缀把网段等分为多个子网。
import '../netaddr.dart';

class SplitSubnetRow {
  const SplitSubnetRow({
    required this.index,
    required this.network,
    required this.broadcast,
    required this.first,
    required this.last,
    required this.prefix,
    required this.mask,
    required this.usable,
  });

  final int index;
  final String network;
  final String broadcast;
  final String first;
  final String last;
  final int prefix;
  final String mask;
  final int usable;
}

class SplitResult {
  const SplitResult({
    required this.base,
    required this.basePrefix,
    required this.newPrefix,
    required this.count,
    required this.rows,
    this.error,
  });

  final String base;
  final int basePrefix;
  final int newPrefix;
  final int count;
  final List<SplitSubnetRow> rows;
  final String? error;
}

const int kMaxSplitSubnets = 1024;

/// 把 cidr 按 newPrefix 划分；失败返回 error。
SplitResult splitSubnet(String cidr, int? newPrefix) {
  SplitResult fail(String code) => SplitResult(
    base: '',
    basePrefix: 0,
    newPrefix: 0,
    count: 0,
    rows: const [],
    error: code,
  );
  final parsed = parseCidr(cidr);
  if (parsed == null) return fail('invalidCidr');
  if (newPrefix == null || newPrefix < 0 || newPrefix > 32) {
    return fail('invalidPrefix');
  }
  if (newPrefix < parsed.prefix) return fail('prefixTooSmall');
  final bits = newPrefix - parsed.prefix;
  final count = 1 << bits;
  if (count > kMaxSplitSubnets) return fail('tooMany');
  final baseMask = prefixToMaskInt(parsed.prefix);
  final baseNet = parsed.ip & baseMask;
  final step = 1 << (32 - newPrefix);
  final rows = <SplitSubnetRow>[];
  for (var i = 0; i < count; i++) {
    final netInt = baseNet + i * step;
    final info = subnetInfo(netInt, newPrefix);
    rows.add(
      SplitSubnetRow(
        index: i + 1,
        network: info.network,
        broadcast: info.broadcast,
        first: info.first ?? info.network,
        last: info.last ?? info.broadcast,
        prefix: newPrefix,
        mask: info.mask,
        usable: info.usable,
      ),
    );
  }
  return SplitResult(
    base: '${intToIpv4(baseNet)}/${parsed.prefix}',
    basePrefix: parsed.prefix,
    newPrefix: newPrefix,
    count: count,
    rows: rows,
  );
}

/// 划分为可读 CSV。
String splitToCsv(SplitResult r) {
  const head = 'Index,Network,Prefix,Mask,Usable Range,Broadcast';
  final lines = r.rows
      .map(
        (row) =>
            '${row.index},${row.network},/${row.prefix},${row.mask},${row.first} - ${row.last},${row.broadcast}',
      )
      .toList();
  return [head, ...lines].join('\n');
}

const String kSplitSampleCidr = '192.168.1.0/24';
const String kSplitSamplePrefix = '26';
