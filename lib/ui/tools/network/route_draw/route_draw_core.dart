// 路由路径绘图器：按路由表画出转发路径，演示最长前缀匹配。
import '../netaddr.dart';

class RouteEntry {
  const RouteEntry({
    required this.input,
    required this.cidr,
    required this.network,
    required this.prefix,
    required this.nextHop,
    required this.metric,
    required this.iface,
  });

  final String input;
  final String cidr;
  final String network;
  final int prefix;
  final String nextHop;
  final int metric;
  final String iface;
}

class RouteCandidate {
  const RouteCandidate({
    required this.route,
    required this.matched,
    required this.longest,
  });

  final RouteEntry route;
  final bool matched;
  final bool longest;
}

class RouteLookupResult {
  const RouteLookupResult({
    required this.destination,
    required this.destinationInt,
    required this.candidates,
    required this.matched,
    this.error,
  });

  final String destination;
  final int? destinationInt;
  final List<RouteCandidate> candidates;
  final RouteEntry? matched;
  final String? error;
}

class RouteParseResult {
  const RouteParseResult({
    required this.routes,
    required this.invalid,
    required this.duplicateCidrs,
  });

  final List<RouteEntry> routes;
  final List<String> invalid;
  final List<String> duplicateCidrs;
}

const String kRouteDrawSample = '''0.0.0.0/0 10.0.0.254 10 eth0
10.0.0.0/8 10.0.0.1 1 eth0
10.1.0.0/16 10.1.0.1 2 eth1
10.1.2.0/24 10.1.2.254 3 eth2
192.168.1.0/24 192.168.1.1 1 eth0
192.168.1.128/25 192.168.1.254 2 eth1''';

/// 解析路由表行 "CIDR 下一跳 [度量值] [接口]"。
RouteParseResult parseRouteLines(String text) {
  final routes = <RouteEntry>[];
  final invalid = <String>[];
  final cidrCount = <String, int>{};
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final parts = line
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.length < 2) {
      invalid.add(line);
      continue;
    }
    final p = parseCidr(parts[0]);
    final nextHop = parseIpv4Int(parts[1]);
    if (p == null || nextHop == null) {
      invalid.add(line);
      continue;
    }
    var metric = 0;
    var iface = '';
    final rest = parts.sublist(2);
    if (rest.isNotEmpty) {
      final m = int.tryParse(rest[0]);
      if (m != null && m >= 0) {
        metric = m;
        iface = rest.length > 1 ? rest[1] : '';
      } else {
        iface = rest[0];
        if (rest.length > 1) metric = int.tryParse(rest[1]) ?? 0;
      }
    }
    final mask = prefixToMaskInt(p.prefix);
    final networkInt = (p.ip & mask) & 0xffffffff;
    final cidr = '${intToIpv4(networkInt)}/${p.prefix}';
    cidrCount[cidr] = (cidrCount[cidr] ?? 0) + 1;
    routes.add(
      RouteEntry(
        input: line,
        cidr: cidr,
        network: intToIpv4(networkInt),
        prefix: p.prefix,
        nextHop: intToIpv4(nextHop),
        metric: metric,
        iface: iface,
      ),
    );
  }
  final duplicateCidrs = <String>[];
  cidrCount.forEach((cidr, count) {
    if (count > 1) duplicateCidrs.add(cidr);
  });
  return RouteParseResult(
    routes: routes,
    invalid: invalid,
    duplicateCidrs: duplicateCidrs,
  );
}

/// 最长前缀匹配：返回所有匹配项（按前缀长度降序、度量值升序）与最佳路由。
RouteLookupResult lookupRoute(String destinationText, List<RouteEntry> routes) {
  final dest = parseIpv4Int(destinationText.trim());
  if (dest == null) {
    return RouteLookupResult(
      destination: destinationText.trim(),
      destinationInt: null,
      candidates: [
        for (final route in routes)
          RouteCandidate(route: route, matched: false, longest: false),
      ],
      matched: null,
      error: 'invalidDestination',
    );
  }
  final matchedRoutes = routes.where((r) {
    final net = parseIpv4Int(r.network);
    return net != null && ipInCidr(dest, net, r.prefix);
  }).toList()..sort((a, b) {
    final c = b.prefix.compareTo(a.prefix);
    return c != 0 ? c : a.metric.compareTo(b.metric);
  });
  final best = matchedRoutes.isEmpty ? null : matchedRoutes.first;
  final candidates = routes
      .map(
        (route) => RouteCandidate(
          route: route,
          matched: matchedRoutes.contains(route),
          longest: identical(best, route) || best == route,
        ),
      )
      .toList();
  candidates.sort((a, b) {
    if (a.longest != b.longest) return a.longest ? -1 : 1;
    if (a.matched != b.matched) return a.matched ? -1 : 1;
    return b.route.prefix.compareTo(a.route.prefix);
  });
  return RouteLookupResult(
    destination: intToIpv4(dest),
    destinationInt: dest,
    candidates: candidates,
    matched: best,
  );
}

/// 转发路径步骤文本。
List<String> routePathSteps(String dest, RouteEntry? matched) {
  if (matched == null) return [dest, '无匹配路由 (丢包)'];
  final steps = <String>[
    '目的地址 $dest',
    '最长前缀匹配 ${matched.cidr} (/${matched.prefix})',
  ];
  if (matched.iface.isNotEmpty) steps.add('出接口 ${matched.iface}');
  steps.add('下一跳 ${matched.prefix == 32 ? '直连投递' : matched.nextHop}');
  return steps;
}

const String kRouteDrawDest = '10.1.2.34';
