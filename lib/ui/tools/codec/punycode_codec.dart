/// Punycode（RFC 3492）编解码。
///
/// 与 punycode.js 2.x 行为一致：单标签编解码 + 整段域名按 `.` 分段处理，
/// 非 ASCII 段加 / 去 `xn--` 前缀。参考向量：`bücher` → `bcher-kva`，
/// `中文` → `fiq228c`，`💩` → `ls8h`，`☃-⌘` → `--dqo34k`。
library;

const int _base = 36;
const int _tMin = 1;
const int _tMax = 26;
const int _skew = 38;
const int _damp = 700;
const int _initialBias = 72;
const int _initialN = 128;
const String _delimiter = '-';
const int _maxInt = 0x7fffffff;

int _digitToBasic(int digit) => digit + 22 + 75 * (digit < 26 ? 1 : 0);

int _basicToDigit(int code) {
  if (code - 48 >= 0 && code - 48 < 10) return code - 22;
  if (code - 65 >= 0 && code - 65 < 26) return code - 65;
  if (code - 97 >= 0 && code - 97 < 26) return code - 97;
  return _base;
}

int _adapt(int delta, int numPoints, bool firstTime) {
  var k = 0;
  var d = firstTime ? delta ~/ _damp : delta ~/ 2;
  d += d ~/ numPoints;
  while (d > ((_base - _tMin) * _tMax) ~/ 2) {
    d = d ~/ (_base - _tMin);
    k += _base;
  }
  return k + ((_base - _tMin + 1) * d) ~/ (d + _skew);
}

/// Unicode 文本（单个标签）→ Punycode ASCII（不含 `xn--` 前缀）。
String punycodeEncode(String input) {
  final codePoints = input.runes.toList();
  final inputLength = codePoints.length;
  final buffer = StringBuffer();
  var handled = 0;
  for (var i = 0; i < inputLength; i++) {
    if (codePoints[i] < 0x80) {
      buffer.writeCharCode(codePoints[i]);
      handled++;
    }
  }
  final basicLength = handled;
  if (basicLength > 0) buffer.write(_delimiter);

  var n = _initialN;
  var delta = 0;
  var bias = _initialBias;

  while (handled < inputLength) {
    var m = _maxInt;
    for (var i = 0; i < inputLength; i++) {
      final cp = codePoints[i];
      if (cp >= n && cp < m) m = cp;
    }
    if (m == _maxInt) break;
    delta += (m - n) * (handled + 1);
    n = m;
    for (var i = 0; i < inputLength; i++) {
      final cp = codePoints[i];
      if (cp < n) {
        delta++;
      } else if (cp == n) {
        var q = delta;
        for (var k = _base; ; k += _base) {
          final t = k <= bias ? _tMin : (k >= bias + _tMax ? _tMax : k - bias);
          if (q < t) break;
          buffer.writeCharCode(_digitToBasic(t + (q - t) % (_base - t)));
          q = (q - t) ~/ (_base - t);
        }
        buffer.writeCharCode(_digitToBasic(q));
        bias = _adapt(delta, handled + 1, handled == basicLength);
        delta = 0;
        handled++;
      }
    }
    delta++;
    n++;
  }
  return buffer.toString();
}

/// Punycode ASCII（单个标签，不含 `xn--` 前缀）→ Unicode 文本。
String punycodeDecode(String input) {
  final output = <String>[];
  var basic = input.lastIndexOf(_delimiter);
  if (basic < 0) basic = 0;
  for (var j = 0; j < basic; j++) {
    final cp = input.codeUnitAt(j);
    if (cp >= 0x80) {
      throw const FormatException('无效的 Punycode 输入：基础段含非 ASCII 字符');
    }
    output.add(String.fromCharCode(cp));
  }

  var index = basic > 0 ? basic + 1 : 0;
  var i = 0;
  var n = _initialN;
  var bias = _initialBias;

  while (index < input.length) {
    final oldi = i;
    var w = 1;
    for (var k = _base; ; k += _base) {
      if (index >= input.length) {
        throw const FormatException('无效的 Punycode 输入：编码数据不完整');
      }
      final codePoint = input.codeUnitAt(index++);
      final digit = _basicToDigit(codePoint);
      if (digit >= _base) {
        throw FormatException('无效的 Punycode 输入：非法字符 "${input[index - 1]}"');
      }
      if (digit > (_maxInt - i) ~/ w) {
        throw const FormatException('无效的 Punycode 输入：数值溢出');
      }
      i += digit * w;
      final t = k <= bias ? _tMin : (k >= bias + _tMax ? _tMax : k - bias);
      if (digit < t) break;
      if (w > _maxInt ~/ (_base - t)) {
        throw const FormatException('无效的 Punycode 输入：数值溢出');
      }
      w *= _base - t;
    }
    final out = output.length + 1;
    bias = _adapt(i - oldi, out, oldi == 0);
    if (i ~/ out > 0x10ffff - n) {
      throw const FormatException('无效的 Punycode 输入：码点越界');
    }
    n += i ~/ out;
    i %= out;
    output.insert(i, String.fromCharCode(n));
    i++;
  }
  return output.join();
}

bool _hasNonAscii(String text) => RegExp(r'[^\x00-\x7F]').hasMatch(text);

/// Unicode 文本 → Punycode 文本（整段域名或单标签均可）。
String encodePunycode(String input) => input
    .split('.')
    .map(
      (label) => _hasNonAscii(label) ? 'xn--${punycodeEncode(label)}' : label,
    )
    .join('.');

/// Punycode 文本 → Unicode 文本（带 / 不带 `xn--` 前缀都支持）。
String decodePunycode(String input) => input
    .split('.')
    .map((label) {
      if (RegExp('^xn--', caseSensitive: false).hasMatch(label)) {
        return punycodeDecode(label.substring(4));
      }
      if (label.indexOf(_delimiter) > 0 &&
          RegExp(r'^[a-zA-Z0-9-]+$').hasMatch(label)) {
        try {
          return punycodeDecode(label);
        } on FormatException {
          return label;
        }
      }
      return label;
    })
    .join('.');
