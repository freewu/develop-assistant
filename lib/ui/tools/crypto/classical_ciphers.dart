import 'dart:convert';
import 'dart:math';

import 'cipher_core.dart';

// 古典密码：凯撒、维吉尼亚、栅栏、希尔、Cisco Type 7。
//
// 这些算法都直接作用于文本（不是分组 / 流式字节密码），所以单独放在这里，
// 由 `text_cipher_workbench.dart` 的通用页面驱动；逻辑不依赖 Flutter。

/// 凯撒密码：英文字母按 [shift] 循环位移，大小写分别保持，其它字符原样保留。
String caesarEncrypt(String text, int shift) {
  final k = ((shift % 26) + 26) % 26;
  if (k == 0) return text;
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= 0x41 && rune <= 0x5A) {
      buffer.writeCharCode(((rune - 0x41 + k) % 26) + 0x41);
    } else if (rune >= 0x61 && rune <= 0x7A) {
      buffer.writeCharCode(((rune - 0x61 + k) % 26) + 0x61);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

/// 凯撒解密：反向位移。
String caesarDecrypt(String text, int shift) => caesarEncrypt(text, -shift);

/// 文本里是否含英文字母（界面用来给「没有字母」的提示）。
bool hasLetters(String text) => RegExp('[A-Za-z]').hasMatch(text);

/// 解析维吉尼亚密钥：只允许英文字母，返回 0..25 的位移量。
List<int> vigenereKey(String key) {
  if (key.isEmpty) throw CipherFailure('key is empty');
  if (!RegExp(r'^[A-Za-z]+$').hasMatch(key)) {
    throw CipherFailure('key must be letters only');
  }
  return [for (final unit in key.toUpperCase().codeUnits) unit - 0x41];
}

/// 维吉尼亚加密：明文字母 i 位移「密钥字母[i mod len]」位，非字母不消耗密钥。
String vigenereEncrypt(String text, String key) {
  final k = vigenereKey(key);
  return _vigenere(text, k, 1);
}

/// 维吉尼亚解密：位移取负。
String vigenereDecrypt(String text, String key) {
  final k = vigenereKey(key);
  return _vigenere(text, k, -1);
}

String _vigenere(String text, List<int> key, int sign) {
  final buffer = StringBuffer();
  var i = 0;
  for (final rune in text.runes) {
    final shift = key[i % key.length] * sign;
    if (rune >= 0x41 && rune <= 0x5A) {
      buffer.writeCharCode(((rune - 0x41 + shift + 26) % 26) + 0x41);
      i++;
    } else if (rune >= 0x61 && rune <= 0x7A) {
      buffer.writeCharCode(((rune - 0x61 + shift + 26) % 26) + 0x61);
      i++;
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

/// 校验栏数：不小于 1 的整数。
int parseRails(int rails) {
  if (rails < 1) throw CipherFailure('rails must be >= 1');
  return rails;
}

/// 第 [i] 个字符所在的栏（锯齿形，周期 2n-2）。
int _railOf(int i, int rails) {
  final cycle = 2 * rails - 2;
  final m = i % cycle;
  return m < rails ? m : cycle - m;
}

/// 栅栏加密：按锯齿顺序写入各栏，再从上到下读出。
String railFenceEncrypt(String text, int rails) {
  final n = parseRails(rails);
  final chars = text.runes.toList();
  if (chars.isEmpty || n == 1) return text;
  final rows = List.generate(n, (_) => <int>[]);
  for (var i = 0; i < chars.length; i++) {
    rows[_railOf(i, n)].add(chars[i]);
  }
  return String.fromCharCodes(rows.expand((row) => row));
}

/// 栅栏解密：先按各栏长度切分，再按原锯齿顺序取回。
String railFenceDecrypt(String cipher, int rails) {
  final n = parseRails(rails);
  final chars = cipher.runes.toList();
  if (chars.isEmpty || n == 1) return cipher;
  final counts = List.filled(n, 0);
  for (var i = 0; i < chars.length; i++) {
    counts[_railOf(i, n)]++;
  }
  final rows = <List<int>>[];
  var pos = 0;
  for (var r = 0; r < n; r++) {
    rows.add(chars.sublist(pos, pos + counts[r]));
    pos += counts[r];
  }
  final ptr = List.filled(n, 0);
  final out = <int>[];
  for (var i = 0; i < chars.length; i++) {
    final r = _railOf(i, n);
    out.add(rows[r][ptr[r]++]);
  }
  return String.fromCharCodes(out);
}

/// 希尔密钥串 → 行优先矩阵（字母序号 0..25）；只接受 4（2×2）或 9（3×3）个字母。
List<List<int>> hillKeyMatrix(String key) {
  final letters = key.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');
  if (letters.length != 4 && letters.length != 9) {
    throw CipherFailure('key must be 4 (2x2) or 9 (3x3) letters');
  }
  final n = letters.length == 4 ? 2 : 3;
  return [
    for (var i = 0; i < n; i++)
      [for (var j = 0; j < n; j++) letters.codeUnitAt(i * n + j) - 0x41],
  ];
}

/// 文本里的字母 → 序号（其余字符丢掉）。
List<int> _hillLetters(String text) => [
  for (final unit in text.toUpperCase().codeUnits)
    if (unit >= 0x41 && unit <= 0x5A) unit - 0x41,
];

List<int> _mulMatVec(List<List<int>> m, List<int> v) => [
  for (final row in m)
    () {
      var sum = 0;
      for (var j = 0; j < row.length; j++) {
        sum += row[j] * v[j];
      }
      return ((sum % 26) + 26) % 26;
    }(),
];

List<List<int>> _minor(List<List<int>> m, int r, int c) => [
  for (var i = 0; i < m.length; i++)
    if (i != r)
      [
        for (var j = 0; j < m[i].length; j++)
          if (j != c) m[i][j],
      ],
];

int _det(List<List<int>> m) {
  final n = m.length;
  if (n == 1) return m[0][0];
  if (n == 2) return m[0][0] * m[1][1] - m[0][1] * m[1][0];
  var sum = 0;
  for (var j = 0; j < n; j++) {
    final sign = j.isEven ? 1 : -1;
    sum += sign * m[0][j] * _det(_minor(m, 0, j));
  }
  return sum;
}

/// a 关于 26 的模逆（1..25），不存在返回 null。
int? _modInverse(int a) {
  var t = 0, nt = 1, r = 26, nr = ((a % 26) + 26) % 26;
  while (nr != 0) {
    final q = r ~/ nr;
    final tmpT = nt;
    nt = t - q * nt;
    t = tmpT;
    final tmpR = nr;
    nr = r - q * nr;
    r = tmpR;
  }
  if (r != 1) return null;
  return ((t % 26) + 26) % 26;
}

/// 矩阵的模 26 逆（伴随矩阵 × det⁻¹），不可逆返回 null。
List<List<int>>? _invertMatrix(List<List<int>> m) {
  final n = m.length;
  final det = ((_det(m) % 26) + 26) % 26;
  final invDet = _modInverse(det);
  if (invDet == null) return null;
  return [
    for (var i = 0; i < n; i++)
      [
        for (var j = 0; j < n; j++)
          () {
            final cofactor = _det(_minor(m, j, i)) * ((i + j).isEven ? 1 : -1);
            return (((cofactor % 26) + 26) % 26) * invDet % 26;
          }(),
      ],
  ];
}

/// 希尔加密：只保留字母，末尾补 X 到矩阵阶数的整数倍。
String hillEncrypt(String text, String key) {
  final m = hillKeyMatrix(key);
  final n = m.length;
  final nums = _hillLetters(text);
  if (nums.isEmpty) return '';
  while (nums.length % n != 0) {
    nums.add(23);
  }
  final out = StringBuffer();
  for (var i = 0; i < nums.length; i += n) {
    for (final c in _mulMatVec(m, nums.sublist(i, i + n))) {
      out.writeCharCode(c + 0x41);
    }
  }
  return out.toString();
}

/// 希尔解密：密钥矩阵必须可逆，密文字母数需为阶数整数倍。
String hillDecrypt(String cipher, String key) {
  final m = hillKeyMatrix(key);
  final n = m.length;
  final inv = _invertMatrix(m);
  if (inv == null) {
    throw CipherFailure('key matrix is not invertible mod 26');
  }
  final nums = _hillLetters(cipher);
  if (nums.isEmpty) return '';
  if (nums.length % n != 0) {
    throw CipherFailure('ciphertext letters must be a multiple of $n');
  }
  final out = StringBuffer();
  for (var i = 0; i < nums.length; i += n) {
    for (final c in _mulMatVec(inv, nums.sublist(i, i + n))) {
      out.writeCharCode(c + 0x41);
    }
  }
  return out.toString();
}

/// 希尔密钥的矩阵阶数（2 / 3），非法返回 0。
int hillKeySize(String key) {
  final letters = key.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');
  if (letters.length == 4) return 2;
  if (letters.length == 9) return 3;
  return 0;
}

/// Cisco IOS 密码 Type 7 的固定密钥表（业界通用串，公开的弱加密）。
const String kType7Key = 'tfd;kfoA,.iyewrkldJKDHSUBsgvCa6983;tzqxR59ee\$eoH';

/// Type 7 盐偏移范围。
const int kType7SaltMax = 15;

String _hexByte(int n) => n.toRadixString(16).padLeft(2, '0').toUpperCase();

/// 随机盐偏移 0~15（加密时没填盐就用它）。
int randomType7Salt() => Random().nextInt(kType7SaltMax + 1);

/// Type 7 加密：前两字节是盐（0~15）的十六进制，其后逐字节 XOR 密钥表。
///
/// [salt] 为 null 时随机取 0~15；超出范围会被钳制。
String type7Encrypt(String plain, int? salt) {
  final s = salt == null ? randomType7Salt() : salt.clamp(0, kType7SaltMax);
  final bytes = utf8.encode(plain);
  final out = StringBuffer(_hexByte(s));
  for (var i = 0; i < bytes.length; i++) {
    out.write(_hexByte(bytes[i] ^ kType7Key.codeUnitAt((s + i) % kType7Key.length)));
  }
  return out.toString();
}

/// Type 7 解密：容忍空白分隔与大小写，前两字节即盐。
String type7Decrypt(String type7) {
  final s = type7.replaceAll(RegExp(r'\s+'), '').toUpperCase();
  if (s.length < 2 || s.length.isOdd) {
    throw CipherFailure('Type 7 string must be even length, at least 2');
  }
  final salt = int.tryParse(s.substring(0, 2), radix: 16);
  if (salt == null || salt > kType7SaltMax) {
    throw CipherFailure('Type 7 salt must be 00..0F');
  }
  final bytes = <int>[];
  for (var i = 0; i < (s.length - 2) ~/ 2; i++) {
    final byte = int.tryParse(s.substring(2 + i * 2, 4 + i * 2), radix: 16);
    if (byte == null) throw CipherFailure('Type 7 string has a bad hex byte');
    bytes.add(byte ^ kType7Key.codeUnitAt((salt + i) % kType7Key.length));
  }
  return utf8.decode(bytes, allowMalformed: true);
}
