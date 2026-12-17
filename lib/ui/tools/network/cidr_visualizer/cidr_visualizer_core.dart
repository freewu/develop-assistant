// CIDR 地址空间可视化：把网段画成地址空间色块，看出重叠与浪费。
import '../netaddr.dart';

class CidrBar {
  const CidrBar({
    required this.index,
    required this.input,
    required this.cidr,
    required this.prefix,
    required this.start,
    required this.end,
    required this.size,
    required this.leftPercent,
    required this.widthPercent,
    required this.overlapWith,
    required this.colorIndex,
  });

  final int index;
  final String input;
  final String cidr;
  final int prefix;
  final int start;
  final int end;
  final int size;
  final double leftPercent;
  final double widthPercent;
  final List<int> overlapWith;
  final int colorIndex;
}

class VisOverlapPair {
  const VisOverlapPair({
    required this.a,
    required this.b,
    required this.overlapStart,
    required this.overlapEnd,
    required this.overlapSize,
  });

  final String a;
  final String b;
  final String overlapStart;
  final String overlapEnd;
  final int overlapSize;
}

class CidrVisualizeResult {
  const CidrVisualizeResult({
    required this.bars,
    required this.invalid,
    required this.spanStart,
    required this.spanEnd,
    required this.spanSize,
    required this.totalAssigned,
    required this.unionSize,
    required this.overlapSize,
    required this.overlapPairs,
    required this.utilizationPercent,
    required this.overlapPercent,
  });

  final List<CidrBar> bars;
  final List<String> invalid;
  final String spanStart;
  final String spanEnd;
  final int spanSize;
  final int totalAssigned;
  final int unionSize;
  final int overlapSize;
  final List<VisOverlapPair> overlapPairs;
  final double utilizationPercent;
  final double overlapPercent;

  bool get isEmpty => bars.isEmpty;
}

class _Parsed {
  const _Parsed({
    required this.input,
    required this.cidr,
    required this.prefix,
    required this.start,
    required this.end,
    required this.size,
  });

  final String input;
  final String cidr;
  final int prefix;
  final int start;
  final int end;
  final int size;
}

/// 计算各 CIDR 色块位置与重叠统计。
CidrVisualizeResult visualizeCidrs(String text) {
  final tokens = text
      .split(RegExp(r'[\s,;]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final invalid = <String>[];
  final parsed = <_Parsed>[];
  for (final tok in tokens) {
    final p = parseCidr(tok);
    if (p == null) {
      invalid.add(tok);
      continue;
    }
    final mask = prefixToMaskInt(p.prefix);
    final network = p.ip & mask;
    final range = cidrRange(network, p.prefix);
    parsed.add(
      _Parsed(
        input: tok,
        cidr: '${intToIpv4(network)}/${p.prefix}',
        prefix: p.prefix,
        start: range.start,
        end: range.end,
        size: range.end - range.start + 1,
      ),
    );
  }
  if (parsed.isEmpty) {
    return CidrVisualizeResult(
      bars: const [],
      invalid: invalid,
      spanStart: '',
      spanEnd: '',
      spanSize: 0,
      totalAssigned: 0,
      unionSize: 0,
      overlapSize: 0,
      overlapPairs: const [],
      utilizationPercent: 0,
      overlapPercent: 0,
    );
  }
  var minStart = parsed.first.start;
  var maxEnd = parsed.first.end;
  for (final p in parsed.skip(1)) {
    if (p.start < minStart) minStart = p.start;
    if (p.end > maxEnd) maxEnd = p.end;
  }
  final spanSize = maxEnd - minStart + 1;
  final sorted = [...parsed]..sort((a, b) {
    final c = a.start.compareTo(b.start);
    return c != 0 ? c : b.size.compareTo(a.size);
  });
  final bars = <CidrBar>[];
  for (var i = 0; i < sorted.length; i++) {
    final p = sorted[i];
    final overlapWith = <int>[];
    for (var j = 0; j < sorted.length; j++) {
      if (i == j) continue;
      final q = sorted[j];
      if (p.start <= q.end && q.start <= p.end) overlapWith.add(j);
    }
    bars.add(
      CidrBar(
        index: i,
        input: p.input,
        cidr: p.cidr,
        prefix: p.prefix,
        start: p.start,
        end: p.end,
        size: p.size,
        leftPercent: (p.start - minStart) / spanSize * 100,
        widthPercent: p.size / spanSize * 100,
        overlapWith: overlapWith,
        colorIndex: i % 8,
      ),
    );
  }
  final overlapPairs = <VisOverlapPair>[];
  for (var i = 0; i < sorted.length; i++) {
    for (var j = i + 1; j < sorted.length; j++) {
      final a = sorted[i];
      final b = sorted[j];
      final s = a.start > b.start ? a.start : b.start;
      final e = a.end < b.end ? a.end : b.end;
      if (s <= e) {
        overlapPairs.add(
          VisOverlapPair(
            a: a.cidr,
            b: b.cidr,
            overlapStart: intToIpv4(s),
            overlapEnd: intToIpv4(e),
            overlapSize: e - s + 1,
          ),
        );
      }
    }
  }
  final ranges = [...parsed]..sort((a, b) => a.start.compareTo(b.start));
  final merged = <List<int>>[];
  for (final r in ranges) {
    if (merged.isNotEmpty && r.start <= merged.last[1] + 1) {
      if (r.end > merged.last[1]) merged.last[1] = r.end;
    } else {
      merged.add([r.start, r.end]);
    }
  }
  var unionSize = 0;
  for (final m in merged) {
    unionSize += m[1] - m[0] + 1;
  }
  var totalAssigned = 0;
  for (final r in ranges) {
    totalAssigned += r.size;
  }
  final overlapSize = totalAssigned - unionSize;
  return CidrVisualizeResult(
    bars: bars,
    invalid: invalid,
    spanStart: intToIpv4(minStart),
    spanEnd: intToIpv4(maxEnd),
    spanSize: spanSize,
    totalAssigned: totalAssigned,
    unionSize: unionSize,
    overlapSize: overlapSize,
    overlapPairs: overlapPairs,
    utilizationPercent: spanSize == 0 ? 0 : unionSize / spanSize * 100,
    overlapPercent: totalAssigned == 0 ? 0 : overlapSize / totalAssigned * 100,
  );
}

const String kCidrVisSample =
    '192.168.0.0/24\n192.168.0.128/25\n192.168.1.0/24\n192.168.1.128/25\n192.168.2.0/24';
