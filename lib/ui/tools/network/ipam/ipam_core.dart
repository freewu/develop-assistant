// IPAM 地址规划器：管理基础网段内的子网分配，检测重叠并寻找下一个可用子网。
import '../netaddr.dart';

class IpamAllocationRow {
  const IpamAllocationRow({
    required this.name,
    required this.input,
    required this.cidr,
    required this.prefix,
    required this.start,
    required this.end,
    required this.size,
    required this.valid,
    required this.insideBase,
    required this.overlap,
    required this.note,
  });

  final String name;
  final String input;
  final String cidr;
  final int prefix;
  final int start;
  final int end;
  final int size;
  final bool valid;
  final bool insideBase;
  final bool overlap;
  final String note;
}

class IpamFreeRange {
  const IpamFreeRange({required this.start, required this.end, required this.size});

  final String start;
  final String end;
  final int size;
}

class IpamBaseInfo {
  const IpamBaseInfo({
    required this.cidr,
    required this.prefix,
    required this.start,
    required this.end,
    required this.size,
  });

  final String cidr;
  final int prefix;
  final int start;
  final int end;
  final int size;
}

class IpamPlanResult {
  const IpamPlanResult({
    required this.base,
    required this.allocations,
    required this.freeRanges,
    required this.allocatedSize,
    required this.freeSize,
    required this.utilizationPercent,
    required this.overlaps,
    required this.nextFree,
    required this.nextPrefix,
    required this.invalidLines,
    this.error,
  });

  final IpamBaseInfo? base;
  final List<IpamAllocationRow> allocations;
  final List<IpamFreeRange> freeRanges;
  final int allocatedSize;
  final int freeSize;
  final double utilizationPercent;
  final List<MapEntry<String, String>> overlaps;
  final String? nextFree;
  final int nextPrefix;
  final List<String> invalidLines;
  final String? error;
}

class _ParsedLine {
  const _ParsedLine(this.name, this.cidr);

  final String name;
  final String cidr;
}

/// 解析单行 "名称 CIDR" 或 "CIDR"。
_ParsedLine? _parseAllocationLine(String line) {
  final parts = line.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  if (parts.isEmpty) return null;
  if (parts.length == 1) return _ParsedLine(parts[0], parts[0]);
  return _ParsedLine(parts[0], parts.sublist(1).join(' '));
}

/// 计算 IPAM 分配情况、空闲范围与下一个可用子网。
IpamPlanResult planIpam(String baseCidr, String allocText, int? nextPrefixInput) {
  final nextPrefixSafe =
      (nextPrefixInput ?? 24).clamp(0, 32);
  IpamPlanResult empty() => IpamPlanResult(
    base: null,
    allocations: const [],
    freeRanges: const [],
    allocatedSize: 0,
    freeSize: 0,
    utilizationPercent: 0,
    overlaps: const [],
    nextFree: null,
    nextPrefix: nextPrefixSafe,
    invalidLines: const [],
    error: 'invalidBase',
  );
  final bp = parseCidr(baseCidr.trim());
  if (bp == null) return empty();
  final baseMask = prefixToMaskInt(bp.prefix);
  final baseStart = bp.ip & baseMask;
  final baseEnd = cidrRange(baseStart, bp.prefix).end;
  final baseSize = 1 << (32 - bp.prefix);
  final base = IpamBaseInfo(
    cidr: '${intToIpv4(baseStart)}/${bp.prefix}',
    prefix: bp.prefix,
    start: baseStart,
    end: baseEnd,
    size: baseSize,
  );
  final allocations = <IpamAllocationRow>[];
  final invalidLines = <String>[];
  final overlaps = <MapEntry<String, String>>[];
  final validInside = <IpamAllocationRow>[];
  for (final raw in allocText.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final parsed = _parseAllocationLine(line);
    if (parsed == null) {
      invalidLines.add(line);
      continue;
    }
    final p = parseCidr(parsed.cidr);
    if (p == null) {
      invalidLines.add(line);
      allocations.add(
        IpamAllocationRow(
          name: parsed.name,
          input: line,
          cidr: '',
          prefix: 0,
          start: 0,
          end: 0,
          size: 0,
          valid: false,
          insideBase: false,
          overlap: false,
          note: 'invalid',
        ),
      );
      continue;
    }
    final mask = prefixToMaskInt(p.prefix);
    final net = p.ip & mask;
    final range = cidrRange(net, p.prefix);
    final cidr = '${intToIpv4(net)}/${p.prefix}';
    final insideBase = range.start >= baseStart && range.end <= baseEnd;
    final row = IpamAllocationRow(
      name: parsed.name,
      input: line,
      cidr: cidr,
      prefix: p.prefix,
      start: range.start,
      end: range.end,
      size: range.end - range.start + 1,
      valid: true,
      insideBase: insideBase,
      overlap: false,
      note: insideBase ? 'ok' : 'outside',
    );
    var overlap = false;
    if (insideBase) {
      for (final other in validInside) {
        if (range.start <= other.end && other.start <= range.end) {
          overlap = true;
          overlaps.add(MapEntry(other.cidr, cidr));
        }
      }
      validInside.add(row);
    }
    allocations.add(
      IpamAllocationRow(
        name: row.name,
        input: row.input,
        cidr: row.cidr,
        prefix: row.prefix,
        start: row.start,
        end: row.end,
        size: row.size,
        valid: row.valid,
        insideBase: row.insideBase,
        overlap: overlap,
        note: overlap ? 'overlap' : row.note,
      ),
    );
  }
  final sorted = [...validInside]..sort((a, b) => a.start.compareTo(b.start));
  final merged = <List<int>>[];
  for (final r in sorted) {
    if (merged.isNotEmpty && r.start <= merged.last[1] + 1) {
      if (r.end > merged.last[1]) merged.last[1] = r.end;
    } else {
      merged.add([r.start, r.end]);
    }
  }
  var allocatedSize = 0;
  for (final m in merged) {
    allocatedSize += m[1] - m[0] + 1;
  }
  final freeRanges = <IpamFreeRange>[];
  var cursor = baseStart;
  for (final m in merged) {
    if (m[0] > cursor) {
      final end = m[0] - 1;
      freeRanges.add(
        IpamFreeRange(
          start: intToIpv4(cursor),
          end: intToIpv4(end),
          size: end - cursor + 1,
        ),
      );
    }
    if (m[1] + 1 > cursor) cursor = m[1] + 1;
  }
  if (cursor <= baseEnd) {
    freeRanges.add(
      IpamFreeRange(
        start: intToIpv4(cursor),
        end: intToIpv4(baseEnd),
        size: baseEnd - cursor + 1,
      ),
    );
  }
  final freeSize = baseSize - allocatedSize;
  String? nextFree;
  if (nextPrefixSafe >= bp.prefix) {
    final blockSize = 1 << (32 - nextPrefixSafe);
    for (final range in freeRanges) {
      final rs = parseIpv4Int(range.start);
      final re = parseIpv4Int(range.end);
      if (rs == null || re == null) continue;
      final aligned = ((rs + blockSize - 1) ~/ blockSize) * blockSize;
      if (aligned + blockSize - 1 <= re) {
        nextFree = '${intToIpv4(aligned)}/$nextPrefixSafe';
        break;
      }
    }
  }
  return IpamPlanResult(
    base: base,
    allocations: allocations,
    freeRanges: freeRanges,
    allocatedSize: allocatedSize,
    freeSize: freeSize,
    utilizationPercent: baseSize == 0 ? 0 : allocatedSize / baseSize * 100,
    overlaps: overlaps,
    nextFree: nextFree,
    nextPrefix: nextPrefixSafe,
    invalidLines: invalidLines,
  );
}

const List<int> kIpamPrefixes = [16, 20, 22, 24, 25, 26, 28];
const String kIpamSampleBase = '10.0.0.0/16';
const String kIpamSampleAlloc = 'web 10.0.0.0/24\nweb-dr 10.0.0.128/25\ndb 10.0.1.0/24\noffice 10.0.2.0/25\noutside 192.168.1.0/24';
