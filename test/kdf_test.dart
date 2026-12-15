import 'package:develop_assistant/ui/tools/codec/codec_bytes.dart';
import 'package:develop_assistant/ui/tools/value/kdf_core.dart';
import 'package:flutter_test/flutter_test.dart';

List<int> _hex(String s) => parseHkdfHex(s);

String _hexOf(List<int> bytes) => bytesToHex(bytes);

void main() {
  group('PBKDF2', () {
    test('RFC 6070 SHA-1 向量', () {
      expect(
        pbkdf2Derive(
          'password',
          'salt',
          algo: 'SHA1',
          iterations: 1,
          keyLengthBits: 160,
        ),
        '0c60c80f961f0e71f3a9b524af6012062fe037a6',
      );
      expect(
        pbkdf2Derive(
          'password',
          'salt',
          algo: 'SHA1',
          iterations: 2,
          keyLengthBits: 160,
        ),
        'ea6c014dc72d6f8ccd1ed92ace1d41f0d8de8957',
      );
    });

    test('PBKDF2-HMAC-SHA256 参考向量', () {
      expect(
        pbkdf2Derive(
          'password',
          'salt',
          algo: 'SHA256',
          iterations: 1,
          keyLengthBits: 256,
        ),
        '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
      );
      expect(
        pbkdf2Derive(
          'password',
          'salt',
          algo: 'SHA256',
          iterations: 2,
          keyLengthBits: 256,
        ),
        'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
      );
    });

    test('全部算法可用且输出长度按位换算', () {
      for (final algo in kPbkdf2Algos) {
        final hex = pbkdf2Derive(
          'password',
          'salt',
          algo: algo,
          iterations: 1,
          keyLengthBits: 128,
        );
        expect(hex, matches(RegExp(r'^[0-9a-f]+$')), reason: algo);
        expect(hex.length, 32, reason: algo);
      }
      expect(
        pbkdf2Derive(
          'password',
          '',
          algo: 'MD5',
          iterations: 1,
          keyLengthBits: 128,
        ).length,
        32,
      );
    });

    test('参数校验与未知算法', () {
      expect(
        () => pbkdf2Derive(
          'p',
          's',
          algo: 'SHA256',
          iterations: 0,
          keyLengthBits: 128,
        ),
        throwsFormatException,
      );
      expect(
        () => pbkdf2Derive(
          'p',
          's',
          algo: 'SHA256',
          iterations: 100001,
          keyLengthBits: 128,
        ),
        throwsFormatException,
      );
      expect(
        () => pbkdf2Derive(
          'p',
          's',
          algo: 'SHA256',
          iterations: 1,
          keyLengthBits: 130,
        ),
        throwsFormatException,
      );
      expect(
        () => pbkdf2Derive(
          'p',
          's',
          algo: 'NOPE',
          iterations: 1,
          keyLengthBits: 128,
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('不支持的散列算法'),
          ),
        ),
      );
    });
  });

  group('Scrypt (RFC 7914)', () {
    test('测试向量 1: 空口令/空盐 N=16 r=1 p=1 L=64', () {
      expect(
        scryptDerive('', '', n: 16, r: 1, p: 1, dkLen: 64),
        '77d6576238657b203b19ca42c18a0497f16b4844e3074ae8dfdffa3fede21442'
        'fcd0069ded0948f8326a753a0fc81f17e8d3e0fb2e0d3628cf35e20c38d18906',
      );
    });

    test('测试向量 2: password/NaCl N=1024 r=8 p=16 L=64', () {
      expect(
        scryptDerive('password', 'NaCl', n: 1024, r: 8, p: 16, dkLen: 64),
        'fdbabe1c9d3472007856e7190d01e9fe7c6ad7cbc8237830e77376634b373162'
        '2eaf30d92e22a3886ff109279d9830dac727afb94a83ee6d8360cbdfa2cc0640',
      );
    });

    test('参数校验: N 非 2 幂 / r, p, 长度非法均抛错', () {
      expect(
        () => scryptDerive('x', 'y', n: 17, r: 1, p: 1, dkLen: 32),
        throwsFormatException,
      );
      expect(
        () => scryptDerive('x', 'y', n: 0, r: 1, p: 1, dkLen: 32),
        throwsFormatException,
      );
      expect(
        () => scryptDerive('x', 'y', n: 16, r: 0, p: 1, dkLen: 32),
        throwsFormatException,
      );
      expect(
        () => scryptDerive('x', 'y', n: 16, r: 1, p: 0, dkLen: 32),
        throwsFormatException,
      );
      expect(
        () => scryptDerive('x', 'y', n: 16, r: 1, p: 1, dkLen: 0),
        throwsFormatException,
      );
    });

    test('随机盐为 16 字节的十六进制串', () {
      final salt = randomSaltHex();
      expect(salt.length, 32);
      expect(salt, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(randomSaltHex(), isNot(equals(salt)));
    });
  });

  group('HKDF (RFC 5869)', () {
    test('A.1 Test Case 1 (SHA-256)', () {
      final ikm = _hex('0b' * 22);
      final salt = _hex('000102030405060708090a0b0c');
      final info = _hex('f0f1f2f3f4f5f6f7f8f9');
      expect(
        _hexOf(hkdfExtract('SHA-256', ikm, salt)),
        '077709362c2e32df0ddc3f0dc47bba6390b6c73bb50f9c3122ec844ad7c2b3e5',
      );
      expect(
        hkdfDeriveHex('SHA-256', ikm: ikm, salt: salt, info: info, outLen: 42),
        '3cb25f25faacd57a90434f64d0362f2a2d2d0a90cf1a5a4c5db02d56ecc4c5bf'
        '34007208d5b887185865',
      );
    });

    test('A.3 Test Case 3 (SHA-256 空盐空 info)', () {
      final ikm = _hex('0b' * 22);
      expect(
        _hexOf(hkdfExtract('SHA-256', ikm, const <int>[])),
        '19ef24a32c717b167f33a91d6f648bdf96596776afdb6377ac434c1c293ccb04',
      );
      expect(
        hkdfDeriveHex(
          'SHA-256',
          ikm: ikm,
          salt: const <int>[],
          info: const <int>[],
          outLen: 42,
        ),
        '8da4e775a563c18f715f802a063c5a31b8a11f5c5ee1879ec3454e5f3c738d2d'
        '9d201395faa4b61a96c8',
      );
    });

    test('A.4 / A.7 (SHA-1)', () {
      final ikm11 = _hex('0b' * 11);
      final salt = _hex('000102030405060708090a0b0c');
      final info = _hex('f0f1f2f3f4f5f6f7f8f9');
      expect(
        _hexOf(hkdfExtract('SHA-1', ikm11, salt)),
        '9b6c18c432a7bf8f0e71c8eb88f4b30baa2ba243',
      );
      expect(
        hkdfDeriveHex('SHA-1', ikm: ikm11, salt: salt, info: info, outLen: 42),
        '085a01ea1b10f36933068b56efa5ad81a4f14b822f5b091568a9cdd4f155fda2'
        'c22e422478d305f3f896',
      );
      final ikm22 = _hex('0c' * 22);
      expect(
        _hexOf(hkdfExtract('SHA-1', ikm22, const <int>[])),
        '2adccada18779e7c2077ad2eb19d3f3e731385dd',
      );
    });

    test('SHA-384 / SHA-512 扩展锚与截断前缀', () {
      final ikm = _hex('0b' * 22);
      expect(
        _hexOf(hkdfExtract('SHA-512', ikm, const <int>[])),
        'fd200c4987ac491313bd4a2a13287121247239e11c9ef82802044b66ef357e5b'
        '194498d0682611382348572a7b1611de54764094286320578a863f36562b0df6',
      );
      expect(
        hkdfDeriveHex(
          'SHA-512',
          ikm: ikm,
          salt: const <int>[],
          info: const <int>[],
          outLen: 64,
        ),
        'f5fa02b18298a72a8c23898a8703472c6eb179dc204c03425c970e3b164bf90f'
        'ff22d04836d0e2343bacc4e7cb6045faaa698e0e3b3eb91331306def1db8319e',
      );
      expect(
        hkdfDeriveHex(
          'SHA-384',
          ikm: ikm,
          salt: const <int>[],
          info: const <int>[],
          outLen: 48,
        ),
        'c8c96e710f89b0d7990bca68bcdec8cf854062e54c73a7abc743fade9b242daa'
        'cc1cea5670415b52849c97c4e787c1f2',
      );

      final prk = hkdfExtract('SHA-512', ikm, const <int>[]);
      final shorter = hkdfExpand('SHA-512', prk, const <int>[], 65);
      expect(shorter.length, 65);
      expect(
        _hexOf(shorter.sublist(0, 64)),
        'f5fa02b18298a72a8c23898a8703472c6eb179dc204c03425c970e3b164bf90f'
        'ff22d04836d0e2343bacc4e7cb6045faaa698e0e3b3eb91331306def1db8319e',
      );
    });

    test('输入解析与错误处理', () {
      expect(parseHkdfInput('  ', 'hex'), isEmpty);
      expect(parseHkdfInput('0b 0B\n0c', 'hex'), <int>[0x0b, 0x0b, 0x0c]);
      expect(parseHkdfInput('中文', 'utf8'), <int>[
        0xe4,
        0xb8,
        0xad,
        0xe6,
        0x96,
        0x87,
      ]);
      expect(parseHkdfHex('0b 0b'), <int>[0x0b, 0x0b]);
      expect(() => parseHkdfHex('abc'), throwsFormatException);
      expect(() => parseHkdfHex('zz'), throwsFormatException);
      expect(() => parseHkdfHex('  '), throwsFormatException);

      expect(
        () => hkdfExtract('MD5', const <int>[1], const <int>[]),
        throwsFormatException,
      );
      expect(
        () => hkdfExpand('SHA-256', List<int>.filled(32, 0), const [], 0),
        throwsFormatException,
      );
      expect(
        () => hkdfExpand('SHA-256', List<int>.filled(32, 0), const [], 8161),
        throwsFormatException,
      );
      expect(
        hkdfExpand('SHA-256', List<int>.filled(32, 0), const [], 8160).length,
        8160,
      );
    });
  });
}
