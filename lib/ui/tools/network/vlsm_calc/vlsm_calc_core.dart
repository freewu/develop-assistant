// VLSM 规划计算器：按各子网主机数自动 VLSM 切分并校验容量。
import '../netaddr.dart';

class VlsmRequest {
  const VlsmRequest({required this.name, required this.hosts});

  final String name;
  final int hosts;
}

class VlsmAllocation {
  const VlsmAllocation({
    required this.name,
    required this.requestedHosts,
    required this.network,
    required this.cidr,
    required this.prefix,
    required this.mask,
    required this.first,
    required this.last,
    required this.broadcast,
    required this.usable,
  });

  final String name;
  final int requestedHosts;
  final String network;
  final String cidr;
  final int prefix;
  final String mask;
  final String first;
  final String last;
  final String broadcast;
  final int usable;
}

class VlsmFreeCidr {
  const VlsmFreeCidr({required this.cidr, required this.total});

  final String cidr;
  final int total;
}

class VlsmResult {
  const VlsmResult({
    required this.base,
    required this.basePrefix,
    required this.rows,
    required this.freeCidrs,
    this.error,
    this.detail,
  });

  final String base;
  final int basePrefix;
  final List<VlsmAllocation> rows;
  final List<VlsmFreeCidr> freeCidrs;
  final String? error;
  final String? detail;
}

class VlsmParseResult {
  const VlsmParseResult({required this.requests, required this.invalid});

  final List<VlsmRequest> requests;
  final List<String> invalid;
}

/// 解析 "名称 主机数" 行（也支持逗号/冒号分隔或纯数字）。
VlsmParseResult parseVlsmLines(String text) {
  final requests = <VlsmRequest>[];
  final invalid = <String>[];
  var autoIdx = 0;
  for (final rawLine in text.split(RegExp(r'\r?\n'))) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    final tokens = line
        .split(RegExp(r'[\s,，;]+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty) continue;
    final last = tokens.last;
    if (!RegExp(r'^\d+$').hasMatch(last)) {
      invalid.add(line);
      continue;
    }
    final hosts = int.tryParse(last);
    if (hosts == null || hosts < 1 || hosts > 4294967296) {
      invalid.add(line);
      continue;
    }
    final isAuto = tokens.length == 1;
    String name;
    if (isAuto) {
      autoIdx++;
      name = 'Subnet$autoIdx';
    } else {
      name = tokens.sublist(0, tokens.length - 1).join(' ');
    }
    requests.add(VlsmRequest(name: name, hosts: hosts));
  }
  return VlsmParseResult(requests: requests, invalid: invalid);
}

/// 主机数所需的最长前缀（最小可容纳子网），不超过 minPrefix。
int? prefixForHosts(int hosts, int minPrefix) {
  if (hosts < 1) return null;
  for (var p = 32; p >= minPrefix; p--) {
    final usable = p == 32
        ? 1
        : p == 31
        ? 2
        : (1 << (32 - p)) - 2;
    if (usable >= hosts) return p;
  }
  return null;
}

/// 按主机数从大到小分配 VLSM 地址块。
VlsmResult allocateVlsm(String baseCidr, List<VlsmRequest> requests) {
  VlsmResult fail(String error, [String? detail]) => VlsmResult(
    base: '',
    basePrefix: 0,
    rows: const [],
    freeCidrs: const [],
    error: error,
    detail: detail,
  );
  final parsed = parseCidr(baseCidr);
  if (parsed == null) return fail('invalidCidr');
  if (requests.isEmpty) return fail('empty');
  for (final req in requests) {
    if (req.name.trim().isEmpty) return fail('invalidRequest', '${req.hosts}');
  }
  final baseMask = prefixToMaskInt(parsed.prefix);
  final baseStart = (parsed.ip & baseMask) & 0xffffffff;
  final baseSize = 1 << (32 - parsed.prefix);
  final baseEnd = baseStart + baseSize - 1;
  final indexed = [
    for (var i = 0; i < requests.length; i++) (i, requests[i]),
  ];
  indexed.sort((a, b) {
    final c = b.$2.hosts.compareTo(a.$2.hosts);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  var cursor = baseStart;
  final rows = <VlsmAllocation>[];
  for (final entry in indexed) {
    final req = entry.$2;
    final prefix = prefixForHosts(req.hosts, parsed.prefix);
    if (prefix == null || prefix < parsed.prefix) {
      return fail('tooLarge', req.name);
    }
    final size = 1 << (32 - prefix);
    cursor = ((cursor + size - 1) ~/ size) * size;
    if (cursor + size - 1 > baseEnd) return fail('noSpace', req.name);
    final info = subnetInfo(cursor, prefix);
    rows.add(
      VlsmAllocation(
        name: req.name,
        requestedHosts: req.hosts,
        network: info.network,
        cidr: '${info.network}/$prefix',
        prefix: prefix,
        mask: info.mask,
        first: info.first ?? info.network,
        last: info.last ?? info.broadcast,
        broadcast: info.broadcast,
        usable: info.usable,
      ),
    );
    cursor += size;
  }
  final freeCidrs = <VlsmFreeCidr>[];
  if (cursor <= baseEnd) {
    for (final c in rangeToCidrs(cursor, baseEnd)) {
      freeCidrs.add(
        VlsmFreeCidr(
          cidr: '${intToIpv4(c.network)}/${c.prefix}',
          total: 1 << (32 - c.prefix),
        ),
      );
    }
  }
  return VlsmResult(
    base: '${intToIpv4(baseStart)}/${parsed.prefix}',
    basePrefix: parsed.prefix,
    rows: rows,
    freeCidrs: freeCidrs,
  );
}

/// 规划结果转文本。
String vlsmToText(VlsmResult r) => r.rows
    .map(
      (x) =>
          '${x.name}: ${x.cidr} (${x.first} ~ ${x.last}, ${x.requestedHosts} hosts)',
    )
    .join('\n');

const String kVlsmSample = '办公网 100\n服务器区 50\n会议室 20';
const String kVlsmSampleBase = '192.168.0.0/24';
