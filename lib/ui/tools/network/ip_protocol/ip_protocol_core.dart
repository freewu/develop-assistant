// IP 协议号查询：按协议号或名称双向查 IANA 协议表与 RFC。
class IpProtocolEntry {
  const IpProtocolEntry({
    required this.number,
    required this.keyword,
    required this.name,
    required this.rfc,
  });

  final int number;
  final String keyword;
  final String name;
  final String rfc;
}

/// 常见 IANA 协议号（IPv4/IPv6 协议字段）。
const List<IpProtocolEntry> kIpProtocols = [
  IpProtocolEntry(number: 0, keyword: 'HOPOPT', name: 'IPv6 Hop-by-Hop Option', rfc: 'RFC 8200'),
  IpProtocolEntry(number: 1, keyword: 'ICMP', name: 'Internet Control Message', rfc: 'RFC 792'),
  IpProtocolEntry(number: 2, keyword: 'IGMP', name: 'Internet Group Management', rfc: 'RFC 1112'),
  IpProtocolEntry(number: 4, keyword: 'IPv4', name: 'IPv4 encapsulation', rfc: 'RFC 2003'),
  IpProtocolEntry(number: 6, keyword: 'TCP', name: 'Transmission Control Protocol', rfc: 'RFC 9293'),
  IpProtocolEntry(number: 8, keyword: 'EGP', name: 'Exterior Gateway Protocol', rfc: 'RFC 888'),
  IpProtocolEntry(number: 9, keyword: 'IGP', name: 'Interior Gateway Protocol', rfc: 'RFC 791'),
  IpProtocolEntry(number: 17, keyword: 'UDP', name: 'User Datagram Protocol', rfc: 'RFC 768'),
  IpProtocolEntry(number: 27, keyword: 'RDP', name: 'Reliable Data Protocol', rfc: 'RFC 908'),
  IpProtocolEntry(number: 33, keyword: 'DCCP', name: 'Datagram Congestion Control Protocol', rfc: 'RFC 4340'),
  IpProtocolEntry(number: 41, keyword: 'IPv6', name: 'IPv6 encapsulation', rfc: 'RFC 2473'),
  IpProtocolEntry(number: 43, keyword: 'IPv6-Route', name: 'Routing Header for IPv6', rfc: 'RFC 8200'),
  IpProtocolEntry(number: 44, keyword: 'IPv6-Frag', name: 'Fragment Header for IPv6', rfc: 'RFC 8200'),
  IpProtocolEntry(number: 46, keyword: 'RSVP', name: 'Resource Reservation Protocol', rfc: 'RFC 2205'),
  IpProtocolEntry(number: 47, keyword: 'GRE', name: 'Generic Routing Encapsulation', rfc: 'RFC 2784'),
  IpProtocolEntry(number: 50, keyword: 'ESP', name: 'Encap Security Payload', rfc: 'RFC 4303'),
  IpProtocolEntry(number: 51, keyword: 'AH', name: 'Authentication Header', rfc: 'RFC 4302'),
  IpProtocolEntry(number: 58, keyword: 'IPv6-ICMP', name: 'ICMP for IPv6', rfc: 'RFC 4443'),
  IpProtocolEntry(number: 59, keyword: 'IPv6-NoNxt', name: 'No Next Header for IPv6', rfc: 'RFC 8200'),
  IpProtocolEntry(number: 60, keyword: 'IPv6-Opts', name: 'Destination Options for IPv6', rfc: 'RFC 8200'),
  IpProtocolEntry(number: 88, keyword: 'EIGRP', name: 'Enhanced Interior Gateway Routing Protocol', rfc: 'RFC 7868'),
  IpProtocolEntry(number: 89, keyword: 'OSPFIGP', name: 'Open Shortest Path First', rfc: 'RFC 2328'),
  IpProtocolEntry(number: 103, keyword: 'PIM', name: 'Protocol Independent Multicast', rfc: 'RFC 7761'),
  IpProtocolEntry(number: 108, keyword: 'IPComp', name: 'IP Payload Compression Protocol', rfc: 'RFC 3173'),
  IpProtocolEntry(number: 112, keyword: 'VRRP', name: 'Virtual Router Redundancy Protocol', rfc: 'RFC 5798'),
  IpProtocolEntry(number: 115, keyword: 'L2TP', name: 'Layer Two Tunneling Protocol', rfc: 'RFC 3931'),
  IpProtocolEntry(number: 132, keyword: 'SCTP', name: 'Stream Control Transmission Protocol', rfc: 'RFC 9260'),
  IpProtocolEntry(number: 136, keyword: 'UDPLite', name: 'Lightweight User Datagram Protocol', rfc: 'RFC 3828'),
  IpProtocolEntry(number: 137, keyword: 'MPLS-in-IP', name: 'MPLS in IP', rfc: 'RFC 4023'),
  IpProtocolEntry(number: 143, keyword: 'Ethernet', name: 'Ethernet over IP', rfc: 'RFC 8986'),
];

class ProtocolLookupResult {
  const ProtocolLookupResult({
    required this.query,
    required this.matches,
    this.exact,
  });

  final String query;
  final List<IpProtocolEntry> matches;
  final IpProtocolEntry? exact;
}

/// 按协议号或名称 / 关键字查询（空查询返回全部）。
ProtocolLookupResult lookupProtocol(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) {
    return const ProtocolLookupResult(query: '', matches: kIpProtocols);
  }
  if (RegExp(r'^\d+$').hasMatch(q)) {
    final num = int.parse(q);
    IpProtocolEntry? exact;
    for (final p in kIpProtocols) {
      if (p.number == num) {
        exact = p;
        break;
      }
    }
    return ProtocolLookupResult(
      query: q,
      matches: exact == null ? const [] : [exact],
      exact: exact,
    );
  }
  final matches = kIpProtocols.where((p) {
    return p.keyword.toLowerCase().contains(q) ||
        p.name.toLowerCase().contains(q) ||
        p.number.toString() == q;
  }).toList();
  return ProtocolLookupResult(
    query: q,
    matches: matches,
    exact: matches.length == 1 ? matches.first : null,
  );
}

/// 协议号 -> 名称文本。
String protocolNameByNumber(int num) {
  for (final p in kIpProtocols) {
    if (p.number == num) {
      return '$num (${p.keyword.isEmpty ? p.name : p.keyword})';
    }
  }
  return '$num';
}

const List<String> kProtocolQuick = ['6', '17', '1', 'icmp', 'TCP', 'gre'];
