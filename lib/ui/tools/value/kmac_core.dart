import 'dart:convert';
import 'dart:typed_data';

import '../codec/codec_bytes.dart';
import '../hash/keccak_core.dart';

/// KMAC128 / KMAC256（NIST SP 800-185）纯算法实现。
///
/// KMAC(K, X, L, S) = cSHAKE(bytepad(encode_string(K), rate) || X || right_encode(L), L, "KMAC", S)。
const List<String> kKmacAlgos = <String>['KMAC128', 'KMAC256'];

/// KMAC128（cSHAKE128）吸收速率，字节。
const int kKmacRate128 = 168;

/// KMAC256（cSHAKE256）吸收速率，字节。
const int kKmacRate256 = 136;

const int kKmacOutMin = 1;
const int kKmacOutMax = 8192;

/// SP 800-185 的 `left_encode`：大端无前导零整数，首字节写字节长度。
Uint8List leftEncode(int x) {
  if (x < 0) {
    throw const FormatException('left_encode 输入必须为非负整数');
  }
  var n = 1;
  var t = x;
  while (t >= 256) {
    t ~/= 256;
    n++;
  }
  if (n > 255) {
    throw const FormatException('整数过大, 无法单字节编码长度');
  }
  final out = Uint8List(1 + n);
  out[0] = n;
  var value = x;
  for (var i = n - 1; i >= 0; i--) {
    out[1 + i] = value & 0xff;
    value ~/= 256;
  }
  return out;
}

/// SP 800-185 的 `right_encode`：大端整数后附字节长度。
Uint8List rightEncode(int x) {
  final le = leftEncode(x);
  final out = Uint8List(le.length);
  out.setRange(0, le.length - 1, le, 1);
  out[le.length - 1] = le[0];
  return out;
}

Uint8List _concat(List<List<int>> parts) {
  var total = 0;
  for (final part in parts) {
    total += part.length;
  }
  final out = Uint8List(total);
  var offset = 0;
  for (final part in parts) {
    out.setRange(offset, offset + part.length, part);
    offset += part.length;
  }
  return out;
}

// encode_string(S) = left_encode(len(S) * 8) || S（长度按比特计）。
Uint8List _encodeString(List<int> s) =>
    _concat(<List<int>>[leftEncode(s.length * 8), s]);

// bytepad(X, w) = left_encode(w) || X || 0x00 补齐到 w 的倍数。
Uint8List _bytepad(List<int> x, int w) {
  final head = _concat(<List<int>>[leftEncode(w), x]);
  final pad = (w - (head.length % w)) % w;
  if (pad == 0) return head;
  final out = Uint8List(head.length + pad);
  out.setRange(0, head.length, head);
  return out;
}

/// 计算 KMAC 输出字节。
///
/// [capacity] 为 128（KMAC128）或 256（KMAC256）；[custom] 按 UTF-8 编码；
/// [xof] 为 true 时使用 `right_encode(0)` 的 XOF 分支。
Uint8List kmacBytes({
  required int capacity,
  required List<int> key,
  required List<int> data,
  required int outLen,
  String custom = '',
  bool xof = false,
}) {
  if (capacity != 128 && capacity != 256) {
    throw FormatException('不支持的 KMAC 算法: $capacity');
  }
  if (outLen < kKmacOutMin || outLen > kKmacOutMax) {
    throw const FormatException('输出长度需在 1 - 8192 字节之间');
  }
  final rate = capacity == 128 ? kKmacRate128 : kKmacRate256;
  final n = utf8.encode('KMAC');
  final s = utf8.encode(custom);
  final prefix = _bytepad(
    _concat(<List<int>>[_encodeString(n), _encodeString(s)]),
    rate,
  );
  final keyBlock = _bytepad(_encodeString(key), rate);
  final trailer = rightEncode(xof ? 0 : outLen * 8);
  final message = _concat(<List<int>>[keyBlock, data, trailer]);
  final input = _concat(<List<int>>[prefix, message]);
  return Uint8List.fromList(
    keccakBytes(input, rate: rate, suffix: 0x04, outBytes: outLen),
  );
}

/// 计算 KMAC 输出的小写十六进制字符串。
String kmacHex({
  required int capacity,
  required List<int> key,
  required List<int> data,
  required int outLen,
  String custom = '',
  bool xof = false,
}) => bytesToHex(
  kmacBytes(
    capacity: capacity,
    key: key,
    data: data,
    outLen: outLen,
    custom: custom,
    xof: xof,
  ),
);
