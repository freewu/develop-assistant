import 'dart:convert';
import 'dart:typed_data';

import 'package:develop_assistant/ui/tools/value/cmac_core.dart';
import 'package:develop_assistant/ui/tools/value/kmac_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AES-CMAC (RFC 4493 / SP 800-38B)', () {
    final key128 = _hex('2b7e151628aed2a6abf7158809cf4f3c');
    final key192 = _hex('8e73b0f7da0e6452c810f32b809079e562f8ead2522c6b7b');
    final key256 = _hex(
      '603deb1015ca71be2b73aef0857d77811f352c073b6108d72d9810a30914dff4',
    );
    const b1 = '6bc1bee22e409f96e93d7e117393172a';
    const b2 = 'ae2d8a571e03ac9c9eb76fac45af8e51';
    const b3 = '30c81c46a35ce411e5fbc1191a0a52ef';
    const b4 = 'f69f2445df4f9b17ad2b417be66c3710';

    test('AES-128 官方向量', () {
      expect(cmacHex(key128, <int>[]), 'bb1d6929e95937287fa37d129b756746');
      expect(cmacHex(key128, _hex(b1)), '070a16b46b4d4144f79bdd9dd04a287c');
      expect(
        cmacHex(key128, _hex('$b1$b2${b3.substring(0, 16)}')),
        'dfa66747de9ae63030ca32611497c827',
      );
      expect(
        cmacHex(key128, _hex('$b1$b2$b3$b4')),
        '51f0bebf7e3b9d92fc49741779363cfe',
      );
      expect(
        cmacHex(key128, _hex('$b1$b2')),
        'ce0cbf1738f4df6428b1d93bf12081c9',
      );
    });

    test('AES-192 官方向量', () {
      expect(cmacHex(key192, <int>[]), 'd17ddf46adaacde531cac483de7a9367');
      expect(cmacHex(key192, _hex(b1)), '9e99a7bf31e710900662f65e617c5184');
      expect(
        cmacHex(key192, _hex('$b1$b2${b3.substring(0, 16)}')),
        '8a1de5be2eb31aad089a82e6ee908b0e',
      );
      expect(
        cmacHex(key192, _hex('$b1$b2$b3$b4')),
        'a1d5df0eed790f794d77589659f39a11',
      );
    });

    test('AES-256 官方向量', () {
      expect(cmacHex(key256, <int>[]), '028962f61b7bf89efc6b551f4667d983');
      expect(cmacHex(key256, _hex(b1)), '28a7023f452e8f82bd4bf28d8c37c35c');
      expect(
        cmacHex(key256, _hex('$b1$b2${b3.substring(0, 16)}')),
        'aaf3d8f1de5640c232f5b169b9c911e6',
      );
      expect(
        cmacHex(key256, _hex('$b1$b2$b3$b4')),
        'e1992190549f6ed5696a2c056c315410',
      );
    });

    test('UTF-8 文本入口与输出长度固定为 16 字节', () {
      expect(
        cmacHex(utf8.encode('abcdefghijklmnop'), utf8.encode('hello')),
        cmacHex(_hex('6162636465666768696a6b6c6d6e6f70'), utf8.encode('hello')),
      );
      expect(cmacTag(key128, <int>[]).length, kCmacTagBytes);
      for (var len = 0; len <= 40; len++) {
        final msg = List<int>.generate(len, (i) => i);
        expect(cmacTag(key128, msg).length, 16);
      }
    });

    test('非法密钥长度抛 FormatException', () {
      expect(
        () => cmacTag(List<int>.filled(15, 0), <int>[]),
        throwsFormatException,
      );
      expect(
        () => cmacTag(List<int>.filled(33, 0), <int>[]),
        throwsFormatException,
      );
    });
  });

  group('KMAC (NIST SP 800-185)', () {
    final key32 = Uint8List.fromList(List<int>.generate(32, (i) => 0x40 + i));
    final msg4 = <int>[0x00, 0x01, 0x02, 0x03];
    final msg200 = List<int>.generate(200, (i) => i);
    const tagged = 'My Tagged Application';

    test('leftEncode / rightEncode 编码原语', () {
      expect(leftEncode(0), <int>[1, 0]);
      expect(leftEncode(255), <int>[1, 255]);
      expect(leftEncode(256), <int>[2, 1, 0]);
      expect(leftEncode(168), <int>[1, 168]);
      expect(rightEncode(0), <int>[0, 1]);
      expect(rightEncode(168), <int>[168, 1]);
      expect(rightEncode(65535), <int>[255, 255, 2]);
    });

    test('KMAC128 官方向量', () {
      expect(
        kmacHex(capacity: 128, key: key32, data: msg4, outLen: 32),
        'e5780b0d3ea6f7d3a429c5706aa43a00fadbd7d49628839e3187243f456ee14e',
      );
      expect(
        kmacHex(
          capacity: 128,
          key: key32,
          data: msg4,
          outLen: 32,
          custom: tagged,
        ),
        '3b1fba963cd8b0b59e8c1a6d71888b7143651af8ba0a7070c0979e2811324aa5',
      );
      expect(
        kmacHex(
          capacity: 128,
          key: key32,
          data: msg200,
          outLen: 32,
          custom: tagged,
        ),
        '1f5b4e6cca02209e0dcb5ca635b89a15e271ecc760071dfd805faa38f9729230',
      );
      expect(
        kmacHex(
          capacity: 128,
          key: key32,
          data: msg4,
          outLen: 32,
          custom: tagged,
          xof: true,
        ),
        '31a44527b4ed9f5c6101d11de6d26f0620aa5c341def41299657fe9df1a3b16c',
      );
    });

    test('KMAC256 官方向量', () {
      expect(
        kmacHex(
          capacity: 256,
          key: key32,
          data: msg4,
          outLen: 64,
          custom: tagged,
        ),
        '20c570c31346f703c9ac36c61c03cb64c3970d0cfc787e9b79599d273a68d2f7'
        'f69d4cc3de9d104a351689f27cf6f5951f0103f33f4f24871024d9c27773a8dd',
      );
      expect(
        kmacHex(capacity: 256, key: key32, data: msg200, outLen: 64),
        '75358cf39e41494e949707927cee0af20a3ff553904c86b08f21cc414bcfd6915'
        '89d27cf5e15369cbbff8b9a4c2eb17800855d0235ff635da82533ec6b759b69',
      );
      expect(
        kmacHex(
          capacity: 256,
          key: key32,
          data: msg200,
          outLen: 64,
          custom: tagged,
        ),
        'b58618f71f92e1d56c1b8c55ddd7cd188b97b4ca4d99831eb2699a837da2e4d9'
        '70fbacfde50033aea585f1a2708510c32d07880801bd182898fe476876fc8965',
      );
    });

    test('UTF-8 文本、算法差异与非法输出长度', () {
      final a = kmacHex(
        capacity: 128,
        key: utf8.encode('abc'),
        data: utf8.encode('你好'),
        outLen: 16,
      );
      expect(a, hasLength(32));
      expect(
        a,
        kmacHex(
          capacity: 128,
          key: ['abc'].expand(utf8.encode).toList(),
          data: utf8.encode('你好'),
          outLen: 16,
        ),
      );
      expect(
        kmacHex(capacity: 128, key: [1], data: [2], outLen: 32),
        isNot(kmacHex(capacity: 256, key: [1], data: [2], outLen: 32)),
      );
      expect(
        () => kmacBytes(capacity: 128, key: [1], data: [], outLen: 0),
        throwsFormatException,
      );
      expect(
        () => kmacBytes(capacity: 128, key: [1], data: [], outLen: 8193),
        throwsFormatException,
      );
    });
  });
}

List<int> _hex(String text) {
  final clean = text.replaceAll(RegExp(r'\s+'), '');
  return <int>[
    for (var i = 0; i < clean.length; i += 2)
      int.parse(clean.substring(i, i + 2), radix: 16),
  ];
}
