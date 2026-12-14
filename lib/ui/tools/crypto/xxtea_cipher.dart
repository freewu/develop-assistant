// XXTEA (Corrected Block TEA, Wheeler & Needham 1998) 纯 Dart 实现
//
// 与 magic-tools 里 xxtea-js 参考实现位级一致：明文按 4 字节小端组字，末尾追加
// 原始字节长度作为标记；密钥取 16 字节（不足补 0，超出截断）。没有分组模式与填充。

const int _delta = 0x9E3779B9;
const int _mask32 = 0xFFFFFFFF;

int _m32(int value) => value & _mask32;

/// 字节数组 → 32 位字（小端）；[includeLength] 为 true 时末尾附加原始长度。
List<int> _toWords(List<int> bytes, {required bool includeLength}) {
  final length = bytes.length;
  var wordCount = length >> 2;
  if (length & 3 != 0) wordCount++;
  final words = List<int>.filled(includeLength ? wordCount + 1 : wordCount, 0);
  if (includeLength) words[wordCount] = length;
  for (var i = 0; i < length; i++) {
    words[i >> 2] = _m32(words[i >> 2] | ((bytes[i] & 0xFF) << ((i & 3) << 3)));
  }
  return words;
}

/// 32 位字 → 字节（小端）；[includeLength] 为 true 时校验长度标记，不合法返回 null。
List<int>? _toBytes(List<int> words, {required bool includeLength}) {
  final length = words.length;
  var n = length << 2;
  if (includeLength) {
    final m = words[length - 1];
    n -= 4;
    if (m < n - 3 || m > n) return null;
    n = m;
  }
  final result = List<int>.filled(length << 2, 0);
  for (var i = 0; i < length; i++) {
    result[i * 4] = words[i] & 0xFF;
    result[i * 4 + 1] = (words[i] >> 8) & 0xFF;
    result[i * 4 + 2] = (words[i] >> 16) & 0xFF;
    result[i * 4 + 3] = (words[i] >> 24) & 0xFF;
  }
  return includeLength ? result.sublist(0, n) : result;
}

/// 16 字节密钥 → 4 个 32 位小端字（不足补 0，超出截断）。
List<int> xxteaKeyWords(List<int> key) {
  final fixed = List<int>.filled(16, 0);
  final copy = key.length > 16 ? key.sublist(0, 16) : key;
  for (var i = 0; i < copy.length; i++) {
    fixed[i] = copy[i] & 0xFF;
  }
  return _toWords(fixed, includeLength: false);
}

int _mx(int sum, int y, int z, int p, int e, List<int> key) {
  return _m32(
    (((z >> 5) ^ (y << 2)) + ((y >> 3) ^ (z << 4))) ^
        ((sum ^ y) + (key[(p & 3) ^ e] ^ z)),
  );
}

List<int> _encryptWords(List<int> v, List<int> key) {
  final length = v.length;
  final n = length - 1;
  var z = v[n];
  var sum = 0;
  final q = (6 + 52 / length).floor();
  for (var i = q; i > 0; i--) {
    sum = _m32(sum + _delta);
    final e = (sum >> 2) & 3;
    var p = 0;
    for (; p < n; p++) {
      final y = v[p + 1];
      z = v[p] = _m32(v[p] + _mx(sum, y, z, p, e, key));
    }
    final y = v[0];
    z = v[n] = _m32(v[n] + _mx(sum, y, z, n, e, key));
  }
  return v;
}

List<int> _decryptWords(List<int> v, List<int> key) {
  final length = v.length;
  final n = length - 1;
  var y = v[0];
  final q = (6 + 52 / length).floor();
  var sum = _m32(q * _delta);
  while (sum != 0) {
    final e = (sum >> 2) & 3;
    var p = n;
    for (; p > 0; p--) {
      final z = v[p - 1];
      y = v[p] = _m32(v[p] - _mx(sum, y, z, p, e, key));
    }
    final z = v[n];
    y = v[0] = _m32(v[0] - _mx(sum, y, z, 0, e, key));
    sum = _m32(sum - _delta);
  }
  return v;
}

/// XXTEA 加密任意字节（输出字节数 = 4 * ceil((n+4)/4)）。
List<int> xxteaEncrypt(List<int> data, List<int> key) {
  final words = _toWords(data, includeLength: true);
  return _toBytes(_encryptWords(words, xxteaKeyWords(key)), includeLength: false)!;
}

/// XXTEA 解密；密文不合法时抛 [FormatException]。
List<int> xxteaDecrypt(List<int> data, List<int> key) {
  if (data.length < 8) {
    throw const FormatException('ciphertext must be at least 8 bytes');
  }
  final words = _toWords(data, includeLength: false);
  final result = _toBytes(_decryptWords(words, xxteaKeyWords(key)), includeLength: true);
  if (result == null) {
    throw const FormatException('ciphertext is not valid XXTEA data');
  }
  return result;
}
