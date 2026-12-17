// 带宽时延积 (BDP) 计算纯逻辑层。
// BDP = 带宽 × 往返时延 (RTT)，即链路上「已发出但确认未回」的数据量。

enum BandwidthUnit { bit, kbit, mbit, gbit }

const kBandwidthUnits = <BandwidthUnit>[
  BandwidthUnit.bit,
  BandwidthUnit.kbit,
  BandwidthUnit.mbit,
  BandwidthUnit.gbit,
];

double bandwidthFactor(BandwidthUnit unit) => switch (unit) {
  BandwidthUnit.bit => 1,
  BandwidthUnit.kbit => 1e3,
  BandwidthUnit.mbit => 1e6,
  BandwidthUnit.gbit => 1e9,
};

String bandwidthUnitLabel(BandwidthUnit unit) => switch (unit) {
  BandwidthUnit.bit => 'bit/s',
  BandwidthUnit.kbit => 'Kbit/s',
  BandwidthUnit.mbit => 'Mbit/s',
  BandwidthUnit.gbit => 'Gbit/s',
};

/// TCP 窗口字段上限（16 位，未启用窗口缩放时）。
const kTcpWindowMax = 65535;

/// 窗口缩放系数上限（RFC 7323，2^14）。
const kWindowScaleMax = 14;

/// 常用 MSS（MTU 1500 - IP 头 20 - TCP 头 20）。
const kMssBytes = 1460;

class BdpResult {
  const BdpResult({
    required this.bandwidthBps,
    required this.rttMs,
    required this.bdpBits,
    required this.bdpBytes,
    required this.inFlightPackets,
    required this.recommendWindowBytes,
    required this.needWindowScale,
    required this.windowScale,
  });

  final double bandwidthBps;
  final double rttMs;
  final double bdpBits;
  final double bdpBytes;
  final int inFlightPackets;
  final int recommendWindowBytes;
  final bool needWindowScale;
  final int windowScale;
}

BdpResult? calcBdp(double bandwidth, BandwidthUnit unit, double rttMs) {
  final factor = bandwidthFactor(unit);
  if (!bandwidth.isFinite || bandwidth <= 0) return null;
  if (!rttMs.isFinite || rttMs <= 0) return null;
  final bandwidthBps = bandwidth * factor;
  if (!bandwidthBps.isFinite || bandwidthBps <= 0) return null;
  final bdpBits = bandwidthBps * rttMs / 1000;
  final bdpBytes = bdpBits / 8;
  if (!bdpBits.isFinite || !bdpBytes.isFinite) return null;
  final needWindowScale = bdpBytes > kTcpWindowMax;
  final windowScale = needWindowScale
      ? kWindowScaleMax < _ceilLog2(bdpBytes / kTcpWindowMax)
            ? kWindowScaleMax
            : _ceilLog2(bdpBytes / kTcpWindowMax)
      : 0;
  return BdpResult(
    bandwidthBps: bandwidthBps,
    rttMs: rttMs,
    bdpBits: bdpBits,
    bdpBytes: bdpBytes,
    inFlightPackets: bdpBytes / kMssBytes > 1
        ? (bdpBytes / kMssBytes).ceil()
        : 1,
    recommendWindowBytes: (bdpBytes * 2).round(),
    needWindowScale: needWindowScale,
    windowScale: windowScale < 0 ? 0 : windowScale,
  );
}

int _ceilLog2(double x) {
  var v = x <= 1 ? 1.0 : x;
  var n = 0;
  var p = 1.0;
  while (p < v && n < 60) {
    p *= 2;
    n++;
  }
  return n;
}

/// 千分位整数（确定性实现，不依赖运行时 locale）。
String formatBdpInt(num n) {
  if (!n.isFinite) return '0';
  final neg = n < 0;
  final s = n.abs().round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return neg ? '-$buf' : buf.toString();
}

/// 主数值显示：整数走千分位，小于 10 的非整数保留两位小数。
String formatBdpValue(num n) {
  if (!n.isFinite) return '0';
  if (n.abs() < 10 && n != n.roundToDouble()) {
    return n.toStringAsFixed(2);
  }
  return formatBdpInt(n);
}

const _bitUnits = ['bit', 'Kbit', 'Mbit', 'Gbit', 'Tbit'];
const _byteUnits = ['B', 'KiB', 'MiB', 'GiB', 'TiB', 'PiB'];

/// 比特数格式化（SI 十进制：1000 进制）。
String formatBits(num n) {
  if (!n.isFinite || n <= 0) return '0 bit';
  var v = n.toDouble();
  var i = 0;
  while (v >= 1000 && i < _bitUnits.length - 1) {
    v /= 1000;
    i += 1;
  }
  return i == 0
      ? '${formatBdpValue(v)} ${_bitUnits[i]}'
      : '${v.toStringAsFixed(2)} ${_bitUnits[i]}';
}

/// 字节数格式化（IEC 二进制：1024 进制）。
String formatBytesIec(num n) {
  if (!n.isFinite || n <= 0) return '0 B';
  var v = n.toDouble();
  var i = 0;
  while (v >= 1024 && i < _byteUnits.length - 1) {
    v /= 1024;
    i += 1;
  }
  return i == 0
      ? '${formatBdpValue(v)} ${_byteUnits[i]}'
      : '${v.toStringAsFixed(2)} ${_byteUnits[i]}';
}

/// 带宽 (bit/s) 显示：自动选单位。
String formatBandwidth(num bps) => '${formatBits(bps)}/s';

class BdpPreset {
  const BdpPreset({
    required this.id,
    required this.bandwidth,
    required this.unit,
    required this.rttMs,
  });
  final String id;
  final double bandwidth;
  final BandwidthUnit unit;
  final double rttMs;
}

const kBdpPresets = <BdpPreset>[
  BdpPreset(
    id: 'broadband',
    bandwidth: 100,
    unit: BandwidthUnit.mbit,
    rttMs: 40,
  ),
  BdpPreset(id: 'lan', bandwidth: 1, unit: BandwidthUnit.gbit, rttMs: 1),
  BdpPreset(id: 'ocean', bandwidth: 1, unit: BandwidthUnit.gbit, rttMs: 150),
  BdpPreset(
    id: 'satellite',
    bandwidth: 20,
    unit: BandwidthUnit.mbit,
    rttMs: 500,
  ),
];

const kRttReference = <(String, String)>[
  ('local', '< 1 ms'),
  ('metro', '1–10 ms'),
  ('country', '10–40 ms'),
  ('continent', '80–150 ms'),
  ('satellite', '500–700 ms'),
];

const kBandwidthReference = <(String, String)>[
  ('adsl', '5–24 Mbit/s'),
  ('vdsl', '25–100 Mbit/s'),
  ('docsis', '100–1000 Mbit/s'),
  ('ftth', '100 Mbit/s – 10 Gbit/s'),
  ('lte', '10–100 Mbit/s'),
  ('5g', '100 Mbit/s – 1 Gbit/s+'),
  ('gbe', '1 Gbit/s'),
  ('10gbe', '10 Gbit/s'),
];
