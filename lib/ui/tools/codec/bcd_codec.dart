/// BCD（二-十进制）码型：十进制数字 0~9 → 4 位二进制码。
enum BcdType {
  b8421('8421 码', <String>[
    '0000',
    '0001',
    '0010',
    '0011',
    '0100',
    '0101',
    '0110',
    '0111',
    '1000',
    '1001',
  ]),
  b5421('5421 码', <String>[
    '0000',
    '0001',
    '0010',
    '0011',
    '0100',
    '1000',
    '1001',
    '1010',
    '1011',
    '1100',
  ]),
  b2421('2421 码', <String>[
    '0000',
    '0001',
    '0010',
    '0011',
    '0100',
    '1011',
    '1100',
    '1101',
    '1110',
    '1111',
  ]),
  xs3('余3码', <String>[
    '0011',
    '0100',
    '0101',
    '0110',
    '0111',
    '1000',
    '1001',
    '1010',
    '1011',
    '1100',
  ]),
  xs3Gray('余3循环码', <String>[
    '0010',
    '0110',
    '0111',
    '0101',
    '0100',
    '1100',
    '1101',
    '1111',
    '1110',
    '1010',
  ]),
  gray('Gray 码', <String>[
    '0000',
    '0001',
    '0011',
    '0010',
    '0110',
    '0111',
    '0101',
    '0100',
    '1100',
    '1101',
  ]);

  const BcdType(this.label, this.table);

  /// 界面上显示的码型名称。
  final String label;

  /// 十进制数字 0~9 对应的四位码，下标即数字。
  final List<String> table;
}

/// 十进制数字串 → BCD 码串（每 4 位一组，空格分隔）。
String encodeBcd(String text, BcdType type) {
  final digits = text.replaceAll(RegExp(r'\s+'), '');
  if (digits.isEmpty) {
    throw const FormatException('请输入要编码的十进制数字');
  }
  if (!RegExp(r'^[0-9]+$').hasMatch(digits)) {
    throw const FormatException('只支持 0-9 数字，可用空格分组');
  }
  return digits.split('').map((char) => type.table[int.parse(char)]).join(' ');
}

/// BCD 码串 → 十进制数字串（每 4 位一个数字，空白会被忽略）。
String decodeBcd(String text, BcdType type) {
  final bits = text.replaceAll(RegExp(r'\s+'), '');
  if (bits.isEmpty) {
    throw const FormatException('请输入要解码的 BCD 码串');
  }
  if (!RegExp(r'^[01]+$').hasMatch(bits)) {
    throw const FormatException('只支持 0/1，可用空格分组');
  }
  if (bits.length % 4 != 0) {
    throw const FormatException('二进制位长度必须是 4 的倍数');
  }
  final reverse = <String, int>{
    for (var i = 0; i < type.table.length; i++) type.table[i]: i,
  };
  final buffer = StringBuffer();
  for (var i = 0; i < bits.length; i += 4) {
    final seg = bits.substring(i, i + 4);
    final digit = reverse[seg];
    if (digit == null) {
      throw FormatException('存在无效的${type.label}序列 $seg');
    }
    buffer.write(digit);
  }
  return buffer.toString();
}
