// MTU 分片可视化：设 MTU 与报文大小，演示 IPv4 分片与 DF 置位。
class FragmentRow {
  const FragmentRow({
    required this.index,
    required this.offsetBytes,
    required this.offsetUnits,
    required this.payloadSize,
    required this.totalLength,
    required this.mf,
    required this.df,
    required this.rangeStart,
    required this.rangeEnd,
  });

  final int index;
  final int offsetBytes;
  final int offsetUnits;
  final int payloadSize;
  final int totalLength;
  final bool mf;
  final bool df;
  final int rangeStart;
  final int rangeEnd;
}

class MtuFragmentResult {
  const MtuFragmentResult({
    required this.mtu,
    required this.packetSize,
    required this.headerSize,
    required this.payloadSize,
    required this.maxPayloadPerFragment,
    required this.df,
    required this.fragmented,
    required this.dropped,
    required this.icmpMessage,
    required this.fragments,
    this.error,
  });

  final int mtu;
  final int packetSize;
  final int headerSize;
  final int payloadSize;
  final int maxPayloadPerFragment;
  final bool df;
  final bool fragmented;
  final bool dropped;
  final String? icmpMessage;
  final List<FragmentRow> fragments;
  final String? error;
}

const int kIpv4HeaderSize = 20;
const int kIpv4MaxPacket = 65535;

/// 计算 IPv4 分片结果。
MtuFragmentResult fragmentPacket(
  int packetSize,
  int mtu,
  bool df, {
  int headerSize = kIpv4HeaderSize,
}) {
  MtuFragmentResult base({String? error}) => MtuFragmentResult(
    mtu: mtu,
    packetSize: packetSize,
    headerSize: headerSize,
    payloadSize: 0,
    maxPayloadPerFragment: 0,
    df: df,
    fragmented: false,
    dropped: false,
    icmpMessage: null,
    fragments: const [],
    error: error,
  );
  if (packetSize <= headerSize || packetSize > kIpv4MaxPacket) {
    return base(error: 'invalidPacket');
  }
  if (mtu <= headerSize || mtu > kIpv4MaxPacket) {
    return base(error: 'invalidMtu');
  }
  final payloadSize = packetSize - headerSize;
  if (packetSize <= mtu) {
    return MtuFragmentResult(
      mtu: mtu,
      packetSize: packetSize,
      headerSize: headerSize,
      payloadSize: payloadSize,
      maxPayloadPerFragment: payloadSize,
      df: df,
      fragmented: false,
      dropped: false,
      icmpMessage: null,
      fragments: [
        FragmentRow(
          index: 0,
          offsetBytes: 0,
          offsetUnits: 0,
          payloadSize: payloadSize,
          totalLength: packetSize,
          mf: false,
          df: df,
          rangeStart: 0,
          rangeEnd: payloadSize - 1,
        ),
      ],
    );
  }
  if (df) {
    return MtuFragmentResult(
      mtu: mtu,
      packetSize: packetSize,
      headerSize: headerSize,
      payloadSize: payloadSize,
      maxPayloadPerFragment: 0,
      df: df,
      fragmented: false,
      dropped: true,
      icmpMessage: 'ICMP Type 3 Code 4: Fragmentation Needed and DF Set',
      fragments: const [],
    );
  }
  final maxPayload = ((mtu - headerSize) ~/ 8) * 8;
  final fragments = <FragmentRow>[];
  var offset = 0;
  var index = 0;
  while (offset < payloadSize) {
    final remaining = payloadSize - offset;
    final chunk = remaining < maxPayload ? remaining : maxPayload;
    final isLast = offset + chunk >= payloadSize;
    fragments.add(
      FragmentRow(
        index: index,
        offsetBytes: offset,
        offsetUnits: offset ~/ 8,
        payloadSize: chunk,
        totalLength: headerSize + chunk,
        mf: !isLast,
        df: df,
        rangeStart: offset,
        rangeEnd: offset + chunk - 1,
      ),
    );
    offset += chunk;
    index += 1;
  }
  return MtuFragmentResult(
    mtu: mtu,
    packetSize: packetSize,
    headerSize: headerSize,
    payloadSize: payloadSize,
    maxPayloadPerFragment: maxPayload,
    df: df,
    fragmented: fragments.length > 1,
    dropped: false,
    icmpMessage: null,
    fragments: fragments,
  );
}

const List<int> kMtuPresets = [1500, 1492, 1400, 1280, 576, 68];
