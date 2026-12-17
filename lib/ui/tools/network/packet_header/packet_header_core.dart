// 报文头部可视化：逐字段拆解 IPv4/TCP/UDP 头部并实时计算校验和。
import '../netaddr.dart';

class HeaderField {
  const HeaderField({
    required this.name,
    required this.bits,
    required this.value,
    required this.description,
  });

  final String name;
  final int bits;
  final String value;
  final String description;
}

class HeaderBuildResult {
  const HeaderBuildResult({
    required this.bytes,
    required this.fields,
    required this.checksum,
    required this.checksumHex,
    required this.hex,
    required this.totalLength,
    this.error,
  });

  final List<int> bytes;
  final List<HeaderField> fields;
  final int checksum;
  final String checksumHex;
  final String hex;
  final int totalLength;
  final String? error;
}

const Map<String, int> kTcpFlagValues = {
  'FIN': 0x01,
  'SYN': 0x02,
  'RST': 0x04,
  'PSH': 0x08,
  'ACK': 0x10,
  'URG': 0x20,
  'ECE': 0x40,
  'CWR': 0x80,
};

const List<String> kTcpFlagOrder = [
  'FIN',
  'SYN',
  'RST',
  'PSH',
  'ACK',
  'URG',
  'ECE',
  'CWR',
];

/// 16 位反码校验和（输入中的校验和字段须为 0）。
int onesComplementChecksum(List<int> bytes) {
  var sum = 0;
  for (var i = 0; i < bytes.length; i += 2) {
    final hi = bytes[i] & 0xff;
    final lo = (i + 1 < bytes.length ? bytes[i + 1] : 0) & 0xff;
    sum += (hi << 8) | lo;
  }
  while ((sum >> 16) != 0) {
    sum = (sum & 0xffff) + (sum >> 16);
  }
  return ~sum & 0xffff;
}

/// 字节数组转十六进制文本。
String bytesToHex(List<int> bytes) => bytes
    .map((b) => (b & 0xff).toRadixString(16).padLeft(2, '0').toUpperCase())
    .join(' ');

List<int> _intToBytes(int v, int len) {
  final out = <int>[];
  for (var i = len - 1; i >= 0; i--) {
    out.add((v >> (i * 8)) & 0xff);
  }
  return out;
}

void _push16(List<int> arr, int v) {
  arr.add((v >> 8) & 0xff);
  arr.add(v & 0xff);
}

void _push32(List<int> arr, int v) {
  arr.add((v >> 24) & 0xff);
  arr.add((v >> 16) & 0xff);
  arr.add((v >> 8) & 0xff);
  arr.add(v & 0xff);
}

bool _portOk(int? p) => p != null && p >= 0 && p <= 65535;

/// 校验报文头部十六进制字段。
bool verifyPacketChecksum(List<int> bytes) => onesComplementChecksum(bytes) == 0;

HeaderBuildResult _emptyBuild([String? error]) => HeaderBuildResult(
  bytes: const [],
  fields: const [],
  checksum: 0,
  checksumHex: '',
  hex: '',
  totalLength: 0,
  error: error,
);

/// 构造 20 字节 IPv4 首部并计算首部校验和。
HeaderBuildResult buildIpv4Header({
  required String src,
  required String dst,
  required int protocol,
  required int payloadLength,
  int ttl = 64,
  int id = 1,
}) {
  final srcInt = parseIpv4Int(src.trim());
  final dstInt = parseIpv4Int(dst.trim());
  if (srcInt == null || dstInt == null) return _emptyBuild('invalidIp');
  if (payloadLength < 0 || 20 + payloadLength > 65535) {
    return _emptyBuild('tooLong');
  }
  final totalLength = 20 + payloadLength;
  final bytes = <int>[0x45, 0x00];
  _push16(bytes, totalLength);
  _push16(bytes, id);
  _push16(bytes, 0x4000);
  bytes.addAll([
    ttl & 0xff,
    protocol & 0xff,
    0x00,
    0x00,
  ]);
  _push32(bytes, srcInt);
  _push32(bytes, dstInt);
  final checksum = onesComplementChecksum(bytes);
  bytes[10] = (checksum >> 8) & 0xff;
  bytes[11] = checksum & 0xff;
  final checksumHex =
      '0x${checksum.toRadixString(16).padLeft(4, '0').toUpperCase()}';
  final fields = [
    const HeaderField(name: '版本', bits: 4, value: '4', description: 'IP 协议版本 (4 = IPv4)'),
    const HeaderField(name: '首部长度', bits: 4, value: '5 (20 字节)', description: '首部长度以 4 字节为单位'),
    const HeaderField(name: '服务类型', bits: 8, value: '0x00', description: 'DSCP / ECN'),
    HeaderField(name: '总长度', bits: 16, value: '$totalLength', description: '首部 + 数据总字节数'),
    HeaderField(
      name: '标识',
      bits: 16,
      value: '0x${id.toRadixString(16).padLeft(4, '0')}',
      description: '分片重组标识',
    ),
    const HeaderField(
      name: '标志与片偏移',
      bits: 16,
      value: '0x4000 (DF)',
      description: 'DF=1 禁止分片, 片偏移=0',
    ),
    HeaderField(name: 'TTL', bits: 8, value: '$ttl', description: '生存时间 (最大跳数)'),
    HeaderField(name: '协议', bits: 8, value: '$protocol', description: '上层协议 (6=TCP, 17=UDP)'),
    HeaderField(name: '首部校验和', bits: 16, value: checksumHex, description: '首部反码校验和'),
    HeaderField(name: '源地址', bits: 32, value: src.trim(), description: '发送方 IPv4 地址'),
    HeaderField(name: '目的地址', bits: 32, value: dst.trim(), description: '接收方 IPv4 地址'),
  ];
  return HeaderBuildResult(
    bytes: bytes,
    fields: fields,
    checksum: checksum,
    checksumHex: checksumHex,
    hex: bytesToHex(bytes),
    totalLength: totalLength,
  );
}

/// 构造 20 字节 TCP 首部并计算含伪首部的校验和。
HeaderBuildResult buildTcpHeader({
  required String srcIp,
  required String dstIp,
  required int? srcPort,
  required int? dstPort,
  int seq = 1,
  int ack = 0,
  List<String> flags = const ['ACK'],
  int window = 65535,
  List<int> payload = const [],
}) {
  final src = parseIpv4Int(srcIp.trim());
  final dst = parseIpv4Int(dstIp.trim());
  if (src == null || dst == null) return _emptyBuild('invalidIp');
  if (!_portOk(srcPort) || !_portOk(dstPort)) return _emptyBuild('invalidPort');
  var flagValue = 0;
  for (final f in flags) {
    flagValue |= kTcpFlagValues[f] ?? 0;
  }
  final bytes = <int>[];
  _push16(bytes, srcPort!);
  _push16(bytes, dstPort!);
  _push32(bytes, seq & 0xffffffff);
  _push32(bytes, ack & 0xffffffff);
  bytes.addAll([0x50, flagValue]);
  _push16(bytes, window);
  _push16(bytes, 0x0000);
  _push16(bytes, 0);
  final segmentLength = bytes.length + payload.length;
  final pseudo = <int>[..._intToBytes(src, 4), ..._intToBytes(dst, 4), 0, 6];
  _push16(pseudo, segmentLength);
  final checksum = onesComplementChecksum([...pseudo, ...bytes, ...payload]);
  bytes[16] = (checksum >> 8) & 0xff;
  bytes[17] = checksum & 0xff;
  final checksumHex =
      '0x${checksum.toRadixString(16).padLeft(4, '0').toUpperCase()}';
  final fields = [
    HeaderField(name: '源端口', bits: 16, value: '$srcPort', description: '发送方端口'),
    HeaderField(name: '目的端口', bits: 16, value: '$dstPort', description: '接收方端口'),
    HeaderField(name: '序号', bits: 32, value: '${seq & 0xffffffff}', description: '字节流序号'),
    HeaderField(name: '确认号', bits: 32, value: '${ack & 0xffffffff}', description: '期望收到的下一个序号'),
    const HeaderField(name: '数据偏移', bits: 4, value: '5 (20 字节)', description: 'TCP 首部长度以 4 字节为单位'),
    const HeaderField(name: '保留', bits: 3, value: '0', description: '保留位'),
    HeaderField(
      name: '标志位',
      bits: 9,
      value: flags.isEmpty ? '无' : flags.join(', '),
      description: 'NS/CWR/ECE/URG/ACK/PSH/RST/SYN/FIN',
    ),
    HeaderField(name: '窗口', bits: 16, value: '$window', description: '接收窗口大小'),
    HeaderField(name: '校验和', bits: 16, value: checksumHex, description: '含 IPv4 伪首部的 TCP 校验和'),
    const HeaderField(name: '紧急指针', bits: 16, value: '0', description: 'URG 置位时有效'),
  ];
  return HeaderBuildResult(
    bytes: bytes,
    fields: fields,
    checksum: checksum,
    checksumHex: checksumHex,
    hex: bytesToHex(bytes),
    totalLength: segmentLength,
  );
}

/// 构造 8 字节 UDP 首部并计算含伪首部的校验和。
HeaderBuildResult buildUdpHeader({
  required String srcIp,
  required String dstIp,
  required int? srcPort,
  required int? dstPort,
  List<int> payload = const [],
}) {
  final src = parseIpv4Int(srcIp.trim());
  final dst = parseIpv4Int(dstIp.trim());
  if (src == null || dst == null) return _emptyBuild('invalidIp');
  if (!_portOk(srcPort) || !_portOk(dstPort)) return _emptyBuild('invalidPort');
  final length = 8 + payload.length;
  final bytes = <int>[];
  _push16(bytes, srcPort!);
  _push16(bytes, dstPort!);
  _push16(bytes, length);
  _push16(bytes, 0x0000);
  final pseudo = <int>[..._intToBytes(src, 4), ..._intToBytes(dst, 4), 0, 17];
  _push16(pseudo, length);
  var checksum = onesComplementChecksum([...pseudo, ...bytes, ...payload]);
  if (checksum == 0) checksum = 0xffff;
  bytes[6] = (checksum >> 8) & 0xff;
  bytes[7] = checksum & 0xff;
  final checksumHex =
      '0x${checksum.toRadixString(16).padLeft(4, '0').toUpperCase()}';
  final fields = [
    HeaderField(name: '源端口', bits: 16, value: '$srcPort', description: '发送方端口'),
    HeaderField(name: '目的端口', bits: 16, value: '$dstPort', description: '接收方端口'),
    HeaderField(name: '长度', bits: 16, value: '$length', description: 'UDP 首部 + 数据总长度'),
    HeaderField(name: '校验和', bits: 16, value: checksumHex, description: '含 IPv4 伪首部的 UDP 校验和'),
  ];
  return HeaderBuildResult(
    bytes: bytes,
    fields: fields,
    checksum: checksum,
    checksumHex: checksumHex,
    hex: bytesToHex(bytes),
    totalLength: length,
  );
}

const String kPacketSampleSrcIp = '192.168.1.10';
const String kPacketSampleDstIp = '93.184.216.34';
const String kPacketSamplePayload = 'hello';
