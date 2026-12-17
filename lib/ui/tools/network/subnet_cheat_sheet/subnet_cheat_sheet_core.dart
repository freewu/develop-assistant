// 子网速查表：前缀 0-32 -> 掩码 / 通配符 / 地址数（移植自 magic-tools）。
import '../netaddr.dart';

class CheatRow {
  const CheatRow({
    required this.prefix,
    required this.mask,
    required this.wildcard,
    required this.total,
    required this.usable,
    required this.binary,
  });

  final int prefix;
  final String mask;
  final String wildcard;
  final int total;
  final int usable;
  final String binary;
}

List<CheatRow> buildCheatSheet() {
  final rows = <CheatRow>[];
  for (var p = 0; p <= 32; p++) {
    final maskInt = prefixToMaskInt(p);
    final total = 1 << (32 - p);
    final usable = p == 32
        ? 1
        : p == 31
        ? 2
        : (total - 2 < 0 ? 0 : total - 2);
    rows.add(
      CheatRow(
        prefix: p,
        mask: intToIpv4(maskInt),
        wildcard: intToIpv4(prefixToWildcardInt(p)),
        total: total,
        usable: usable,
        binary: intToBinary32(maskInt),
      ),
    );
  }
  return rows;
}

String cheatToCsv(List<CheatRow> rows) {
  const head = 'Prefix,Mask,Wildcard,Total Addresses,Usable Hosts,Binary Mask';
  final lines = rows
      .map(
        (r) => [
          '/${r.prefix}',
          r.mask,
          r.wildcard,
          r.total,
          r.usable,
          r.binary,
        ].join(','),
      )
      .join('\n');
  return '$head\n$lines';
}
