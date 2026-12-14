/// 摩斯电码表（ITU 常用集：字母、数字与常用标点）。
const Map<String, String> kMorseTable = <String, String>{
  'A': '.-',
  'B': '-...',
  'C': '-.-.',
  'D': '-..',
  'E': '.',
  'F': '..-.',
  'G': '--.',
  'H': '....',
  'I': '..',
  'J': '.---',
  'K': '-.-',
  'L': '.-..',
  'M': '--',
  'N': '-.',
  'O': '---',
  'P': '.--.',
  'Q': '--.-',
  'R': '.-.',
  'S': '...',
  'T': '-',
  'U': '..-',
  'V': '...-',
  'W': '.--',
  'X': '-..-',
  'Y': '-.--',
  'Z': '--..',
  '0': '-----',
  '1': '.----',
  '2': '..---',
  '3': '...--',
  '4': '....-',
  '5': '.....',
  '6': '-....',
  '7': '--...',
  '8': '---..',
  '9': '----.',
  '.': '.-.-.-',
  ',': '--..--',
  '?': '..--..',
  '!': '-.-.--',
  "'": '.----.',
  '/': '-..-.',
  '(': '-.--.',
  ')': '-.--.-',
  '&': '.-...',
  ':': '---...',
  ';': '-.-.-.',
  '=': '-...-',
  '+': '.-.-.',
  '-': '-....-',
  '_': '..--.-',
  '"': '.-..-.',
  r'$': '...-..-',
  '@': '.--.-.',
};

/// 反向表：摩斯符号 → 字符。
final Map<String, String> kMorseReverse = <String, String>{
  for (final entry in kMorseTable.entries) entry.value: entry.key,
};

/// 文本 → 摩斯码。
///
/// 单词以 `/` 分隔，单词内的字母以单空格分隔；表里没有的字符会抛
/// [FormatException]。
String encodeMorse(String text) {
  final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final encoded = <String>[];
  for (final word in words) {
    final letters = <String>[];
    for (final char in word.split('')) {
      final code = kMorseTable[char.toUpperCase()];
      if (code == null) {
        throw FormatException('暂不支持字符 "$char"');
      }
      letters.add(code);
    }
    encoded.add(letters.join(' '));
  }
  return encoded.join(' / ');
}

/// 摩斯码 → 文本。
///
/// 字母以空格分隔、单词以 `/` 分隔；`/` 两侧的空格可以有多个。
String decodeMorse(String text) {
  final tokens = text
      .trim()
      .split(RegExp(r'\s+'))
      .where((token) => token.isNotEmpty);
  final words = <List<String>>[];
  var current = <String>[];
  for (final token in tokens) {
    if (token == '/') {
      words.add(current);
      current = <String>[];
      continue;
    }
    if (!RegExp(r'^[.\-]+$').hasMatch(token)) {
      throw FormatException('无法识别的摩斯符号 "$token"');
    }
    final char = kMorseReverse[token];
    if (char == null) {
      throw FormatException('未收录的摩斯符号 "$token"');
    }
    current.add(char);
  }
  words.add(current);
  return words
      .map((word) => word.join())
      .where((word) => word.isNotEmpty)
      .join(' ');
}
