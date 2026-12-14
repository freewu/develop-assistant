import 'dart:typed_data';

/// base-x 风格的任意字母表编解码。
///
/// 把字节串当作大整数在「256 进制 ↔ 字母表进制」之间换算，与 npm 的
/// `base-x` 行为一致：保留前导零字节（每个 0x00 编码成一个字母表首字符），
/// 因此 Base58 等按此规则实现的码表都能直接套用。
///
/// 算法逐字节维护一个「以字母表进制表示的位数组」，避免真的做 [BigInt]
/// 除法，代价小且结果与大整数算法完全一致。
class BaseXCodec {
  BaseXCodec(this.alphabet) : _index = <String, int>{} {
    if (alphabet.length < 2) {
      throw ArgumentError.value(alphabet, 'alphabet', '字母表至少要两个字符');
    }
    for (var i = 0; i < alphabet.length; i++) {
      final char = alphabet[i];
      if (_index.containsKey(char)) {
        throw ArgumentError.value(char, 'alphabet', '字母表里有重复字符');
      }
      _index[char] = i;
    }
  }

  /// 进制字母表，第 0 个字符代表数值 0。
  final String alphabet;

  final Map<String, int> _index;

  int get base => alphabet.length;

  /// 字节串 → 编码文本。
  String encode(List<int> source) {
    if (source.isEmpty) return '';
    final digits = <int>[0];
    for (final byte in source) {
      var carry = byte;
      for (var j = 0; j < digits.length; j++) {
        carry += digits[j] << 8;
        digits[j] = carry % base;
        carry ~/= base;
      }
      while (carry > 0) {
        digits.add(carry % base);
        carry ~/= base;
      }
    }

    final buffer = StringBuffer();
    for (var k = 0; k < source.length - 1 && source[k] == 0; k++) {
      buffer.write(alphabet[0]);
    }
    for (var q = digits.length - 1; q >= 0; q--) {
      buffer.write(alphabet[digits[q]]);
    }
    return buffer.toString();
  }

  /// 编码文本 → 字节串；出现字母表以外的字符时抛 [FormatException]。
  Uint8List decode(String input) {
    if (input.isEmpty) return Uint8List(0);
    final bytes = <int>[0];
    for (var i = 0; i < input.length; i++) {
      final char = input[i];
      final value = _index[char];
      if (value == null) {
        throw FormatException('字母表里没有字符 "$char"');
      }
      var carry = value;
      for (var j = 0; j < bytes.length; j++) {
        carry += bytes[j] * base;
        bytes[j] = carry & 0xff;
        carry >>= 8;
      }
      while (carry > 0) {
        bytes.add(carry & 0xff);
        carry >>= 8;
      }
    }
    for (var k = 0; k < input.length - 1 && input[k] == alphabet[0]; k++) {
      bytes.add(0);
    }
    return Uint8List.fromList(bytes.reversed.toList());
  }
}

/// 内置的进制字母表，键即界面上的名称（与 magic-tools 的 BaseX 一致）。
const Map<String, String> kBaseAlphabets = <String, String>{
  'Base16': '0123456789abcdef',
  'Base32': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567',
  'Base32-hex': '0123456789ABCDEFGHIJKLMNOPQRSTUV',
  'Base32-z-base-32': 'ybndrfg8ejkmcpqxot1uwisza345h769',
  'Base32-Geohash': '0123456789bcdefghjkmnpqrstuvwxyz',
  'Base32-WordSafe': '23456789CFGHJMPQRVWXcfghjmpqrvwx',
  'Base36': '0123456789abcdefghijklmnopqrstuvwxyz',
  'Base45': r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:',
  'Base58': '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz',
  'Base62': 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789',
  'Base64': 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/',
  'Base64-URLSafe':
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_',
  'Base85-Ascii85': r'!"#$%&()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_`abcdefghijklmnopqrstu',
  'Base85-ZeroMQ': r'0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-:+=^!/*?&<>()[]{}@%$#',
  'Base85-IPv6': r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~',
  'Base91': r'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!#$%&()*+,./:;<=>?@[]^_`{|}~"',
};

/// Base58 使用的比特币字母表。
const String kBase58Alphabet =
    '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';

/// 字母表名称列表（按内置顺序），供下拉选项使用。
List<String> get kBaseAlphabetNames =>
    List<String>.unmodifiable(kBaseAlphabets.keys);
