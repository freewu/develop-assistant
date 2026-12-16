// 进制转换纯逻辑层：BIN / OCT / DEC / HEX。

/// 输入进制。
enum NumberInputType {
  bin('BIN', 2),
  oct('OCT', 8),
  dec('DEC', 10),
  hex('HEX', 16);

  const NumberInputType(this.code, this.radix);

  final String code;
  final int radix;
}

const List<NumberInputType> kNumberInputTypes = <NumberInputType>[
  NumberInputType.bin,
  NumberInputType.oct,
  NumberInputType.dec,
  NumberInputType.hex,
];

/// 解析某进制的输入值；非法或为空返回 null。
BigInt? translateDecimal(String value, NumberInputType type) {
  var input = value.replaceAll(RegExp(r'\s+'), '');
  if (input.isEmpty) return null;
  switch (type) {
    case NumberInputType.bin:
      if (!RegExp(r'^[01]+$').hasMatch(input)) return null;
      return BigInt.parse(input, radix: 2);
    case NumberInputType.oct:
      if (!RegExp(r'^[0-7]+$').hasMatch(input)) return null;
      return BigInt.parse(input, radix: 8);
    case NumberInputType.hex:
      if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(input)) return null;
      return BigInt.parse(input, radix: 16);
    case NumberInputType.dec:
      if (input.startsWith('+')) input = input.substring(1);
      if (!RegExp(r'^-?\d+$').hasMatch(input)) return null;
      return BigInt.parse(input);
  }
}

/// 反转字符串（与 magic-tools `reverseString` 等价）。
String reverseString(String input) => input.split('').reversed.join();

/// 每 [size] 个字符插入 [separator]（与 magic-tools `insertIntervalString` 等价）。
String insertIntervalString(String input, int size, [String separator = ' ']) {
  return input.replaceAllMapped(
    RegExp('.{${size.toString()}}'),
    (m) => '${m[0]}$separator',
  );
}

/// 千分位 / 分组显示：从右往左每 [size] 位插空格。
String groupDigits(String value, int size) {
  if (size <= 0 || value.isEmpty) return value;
  final reversed = insertIntervalString(reverseString(value), size).trim();
  return reverseString(reversed);
}

/// 全部进制的转换结果（已按 flag 处理大小写与分组）。
class NumberConversion {
  const NumberConversion({
    required this.bin,
    required this.oct,
    required this.dec,
    required this.hex,
  });

  final String bin;
  final String oct;
  final String dec;
  final String hex;
}

/// 把数值格式化为四种进制；[upper] 只影响 HEX，[grouped] 按 4/4/4/2 位分组。
NumberConversion convertNumber(
  BigInt value, {
  bool upper = false,
  bool grouped = false,
}) {
  final bin = value.toRadixString(2);
  final oct = value.toRadixString(8);
  final dec = value.toString();
  var hex = value.toRadixString(16);
  if (upper) hex = hex.toUpperCase();
  if (!grouped) {
    return NumberConversion(bin: bin, oct: oct, dec: dec, hex: hex);
  }
  return NumberConversion(
    bin: groupDigits(bin, 4),
    oct: groupDigits(oct, 4),
    dec: groupDigits(dec, 4),
    hex: groupDigits(hex, 2),
  );
}
