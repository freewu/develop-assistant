// 掩码数轴可视化：数轴上演示掩码连续 1 位如何切分子网。
import '../netaddr.dart';

class NumberlineSegment {
  const NumberlineSegment({
    required this.index,
    required this.start,
    required this.end,
    required this.startInt,
    required this.endInt,
    required this.leftPercent,
    required this.widthPercent,
    required this.isCurrent,
  });

  final int index;
  final String start;
  final String end;
  final int startInt;
  final int endInt;
  final double leftPercent;
  final double widthPercent;
  final bool isCurrent;
}

class MaskNumberlineResult {
  const MaskNumberlineResult({
    required this.ip,
    required this.prefix,
    required this.mask,
    required this.blockSize,
    required this.network,
    required this.broadcast,
    required this.parentPrefix,
    required this.parentStart,
    required this.parentEnd,
    required this.parentSize,
    required this.segments,
    required this.ipPositionPercent,
    required this.cutBitPosition,
  });

  final String ip;
  final int prefix;
  final String mask;
  final int blockSize;
  final String network;
  final String broadcast;
  final int parentPrefix;
  final String parentStart;
  final String parentEnd;
  final int parentSize;
  final List<NumberlineSegment> segments;
  final double ipPositionPercent;
  final int? cutBitPosition;
}

/// 计算数轴信息：父网段（/prefix-1）被当前掩码切成 2 个子网。
MaskNumberlineResult? calcNumberline(String ipText, int prefix) {
  final ip = parseIpv4Int(ipText.trim());
  if (ip == null) return null;
  if (prefix < 0 || prefix > 32) return null;
  final info = subnetInfo(ip, prefix);
  final parentPrefix = prefix == 0 ? 0 : prefix - 1;
  final parentMask = prefixToMaskInt(parentPrefix);
  final parentStart = ip & parentMask;
  final parentSize = 1 << (32 - parentPrefix);
  final parentEnd = parentStart + parentSize - 1;
  final segments = <NumberlineSegment>[];
  if (prefix == 0) {
    segments.add(
      NumberlineSegment(
        index: 0,
        start: intToIpv4(parentStart),
        end: intToIpv4(parentEnd),
        startInt: parentStart,
        endInt: parentEnd,
        leftPercent: 0,
        widthPercent: 100,
        isCurrent: true,
      ),
    );
  } else {
    final half = parentSize ~/ 2;
    for (var i = 0; i < 2; i++) {
      final s = parentStart + i * half;
      final e = s + half - 1;
      segments.add(
        NumberlineSegment(
          index: i,
          start: intToIpv4(s),
          end: intToIpv4(e),
          startInt: s,
          endInt: e,
          leftPercent: i * 50.0,
          widthPercent: 50,
          isCurrent: s == info.networkInt,
        ),
      );
    }
  }
  final ipPositionPercent = ((ip - parentStart) / parentSize) * 100;
  return MaskNumberlineResult(
    ip: intToIpv4(ip),
    prefix: prefix,
    mask: info.mask,
    blockSize: 1 << (32 - prefix),
    network: info.network,
    broadcast: info.broadcast,
    parentPrefix: parentPrefix,
    parentStart: intToIpv4(parentStart),
    parentEnd: intToIpv4(parentEnd),
    parentSize: parentSize,
    segments: segments,
    ipPositionPercent: ipPositionPercent.clamp(0, 100).toDouble(),
    cutBitPosition: prefix == 0 ? null : 32 - prefix + 1,
  );
}

/// 前缀下每一位的掩码示意（1=网络位，0=主机位）。
String maskBitStrip(int prefix) =>
    '${List.filled(prefix, '1').join()}${List.filled(32 - prefix, '0').join()}';

const List<int> kNumberlinePrefixes = [8, 16, 24, 26, 30];
