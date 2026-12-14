import 'dart:convert';

import 'base_x.dart';

final BaseXCodec _base58 = BaseXCodec(kBase58Alphabet);

/// 文本（UTF-8）→ Base58。
String encodeBase58(String text) => _base58.encode(utf8.encode(text));

/// Base58 → 文本（UTF-8，二进制内容会显示为替换符）。
String decodeBase58(String text) =>
    utf8.decode(_base58.decode(text), allowMalformed: true);
