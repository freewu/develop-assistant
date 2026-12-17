// MAC 地址处理：批量转换四种写法，校验并识别组播/本地管理位。

class MacRow {
  const MacRow({
    required this.input,
    required this.valid,
    required this.colon,
    required this.hyphen,
    required this.cisco,
    required this.plain,
    required this.isMulticast,
    required this.isLocal,
    required this.isBroadcast,
    required this.isZero,
    required this.oui,
  });

  final String input;
  final bool valid;
  final String colon;
  final String hyphen;
  final String cisco;
  final String plain;
  final bool isMulticast;
  final bool isLocal;
  final bool isBroadcast;
  final bool isZero;
  final String oui;
}

/// 解析 MAC 为 12 位小写十六进制；支持 : - . 空格分隔或纯十六进制。
String? normalizeMac(String input) {
  final s = input.trim();
  if (s.isEmpty) return null;
  if (!RegExp(r'^[0-9a-fA-F:.\-\s]+$').hasMatch(s)) return null;
  final hex = s.replaceAll(RegExp(r'[:.\-\s]'), '').toLowerCase();
  if (hex.length != 12 || !RegExp(r'^[0-9a-f]{12}$').hasMatch(hex)) return null;
  return hex;
}

MacRow analyzeMac(String input) {
  final hex = normalizeMac(input);
  if (hex == null) {
    return MacRow(
      input: input,
      valid: false,
      colon: '',
      hyphen: '',
      cisco: '',
      plain: '',
      isMulticast: false,
      isLocal: false,
      isBroadcast: false,
      isZero: false,
      oui: '',
    );
  }
  final bytes = <String>[
    for (var i = 0; i < 12; i += 2) hex.substring(i, i + 2),
  ];
  final first = int.parse(bytes[0], radix: 16);
  return MacRow(
    input: input,
    valid: true,
    colon: bytes.join(':'),
    hyphen: bytes.join('-'),
    cisco: '${bytes.sublist(0, 2).join()}.${bytes.sublist(2, 4).join()}.${bytes.sublist(4, 6).join()}',
    plain: hex,
    isMulticast: (first & 1) == 1,
    isLocal: (first & 2) == 2,
    isBroadcast: hex == 'ffffffffffff',
    isZero: hex == '000000000000',
    oui: bytes.sublist(0, 3).join().toUpperCase(),
  );
}

/// 批量解析：按行/逗号切分。
List<MacRow> analyzeMacBatch(String text) {
  final tokens = text
      .split(RegExp(r'[\n,;]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  return tokens.map(analyzeMac).toList();
}

const String kMacSample = '''00:1A:2B:3C:4D:5E
aabb.ccdd.eeff
01-00-5E-00-00-01
FF:FF:FF:FF:FF:FF
00-00-00-00-00-00
zz:11:22:33:44:55''';
