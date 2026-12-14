import 'dart:convert';
import 'dart:typed_data';

import 'package:develop_assistant/ui/tools/crypto/cipher_core.dart';
import 'package:develop_assistant/ui/tools/crypto/cipher_specs.dart';
import 'package:develop_assistant/ui/tools/crypto/classical_ciphers.dart';
import 'package:flutter_test/flutter_test.dart';

/// 对称加解密算法的参考向量回归测试。
///
/// 向量来源：NIST SP 800-38A（AES-CBC/ECB）、RFC 8439（ChaCha20）、
/// 经典 RC4 / Blowfish 测试向量，DES 用公开的 "Now is the time" 向量。
void main() {
  Uint8List hex(String text) {
    final clean = text.replaceAll(' ', '');
    final out = Uint8List(clean.length ~/ 2);
    for (var i = 0; i < clean.length; i += 2) {
      out[i ~/ 2] = int.parse(clean.substring(i, i + 2), radix: 16);
    }
    return out;
  }

  String toHex(List<int> bytes) =>
      bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

  Uint8List cipher(
    CipherSpec spec, {
    required bool encrypt,
    required Uint8List data,
    required Uint8List key,
    Uint8List? iv,
    CipherMode mode = CipherMode.cbc,
    CipherPadding padding = CipherPadding.pkcs7,
  }) => cipherProcess(
    spec,
    CipherRequest(
      encrypt: encrypt,
      data: data,
      key: key,
      iv: iv,
      mode: mode,
      padding: padding,
    ),
  );

  group('AES（NIST SP 800-38A 向量）', () {
    // 第一段明文与其 CBC / ECB 结果，密钥 2b7e…
    final key = hex('2b7e151628aed2a6abf7158809cf4f3c');
    final iv = hex('000102030405060708090a0b0c0d0e0f');
    final plain = hex('6bc1bee22e409f96e93d7e117393172a');

    test('CBC 首块与标准一致', () {
      final out = cipher(
        kAesSpec,
        encrypt: true,
        data: plain,
        key: key,
        iv: iv,
      );
      // PKCS7 会多补一整块，取前 16 字节比对。
      expect(toHex(out.sublist(0, 16)), '7649abac8119b246cee98e9b12e9197d');
    });

    test('ECB 单块与标准一致', () {
      final out = cipher(
        kAesSpec,
        encrypt: true,
        data: plain,
        key: key,
        mode: CipherMode.ecb,
        padding: CipherPadding.zero,
      );
      expect(toHex(out), '3ad77bb40d7a3660a89ecaf32466ef97');
    });

    test('GCM 明文 + tag 与标准一致', () {
      // NIST GCM test case 3：明文 64 字节，12 字节 nonce，无 AAD。
      final gcmKey = hex('feffe9928665731c6d6a8f9467308308');
      final nonce = hex('cafebabefacedbaddecaf888');
      final gcmPlain = hex(
        'd9313225f88406e5a55909c5aff5269a86a7a9531534f7da2e4c303d8a318a72'
        '1c3c0c95956809532fcf0e2449a6b525b16aedf5aa0de657ba637b391aafd255',
      );
      final out = cipher(
        kAesSpec,
        encrypt: true,
        data: gcmPlain,
        key: gcmKey,
        iv: nonce,
        mode: CipherMode.gcm,
      );
      expect(
        toHex(out),
        '42831ec2217774244b7221b784d0d49ce3aa212f2c02a4e035c17e2329aca12e'
        '21d514b25466931c7d8f6a5aac84aa051ba30b396a0aac973d58e091473f5985'
        '4d5c2af327cd64a62cf35abd2ba6fab4',
      );
      // 解密要能还原（含 tag 校验）。
      final back = cipher(
        kAesSpec,
        encrypt: false,
        data: out,
        key: gcmKey,
        iv: nonce,
        mode: CipherMode.gcm,
      );
      expect(toHex(back), toHex(gcmPlain));
    });
  });

  group('DES / 3DES', () {
    test('DES-ECB 与经典向量一致', () {
      // 经典示例：密钥 133457799bbcdff1，明文 0123456789abcdef → 85e813540f0ab405。
      final out = cipher(
        kDesSpec,
        encrypt: true,
        data: hex('0123456789abcdef'),
        key: hex('133457799bbcdff1'),
        mode: CipherMode.ecb,
        padding: CipherPadding.zero,
      );
      expect(toHex(out), '85e813540f0ab405');
    });

    test('3DES 往返一致（24 字节密钥）', () {
      final key = Uint8List.fromList(utf8.encode('0123456789abcdefghijklmn'));
      final iv = Uint8List.fromList(utf8.encode('87654321'));
      final plain = Uint8List.fromList(utf8.encode('hello 3des'));
      final out = cipher(
        kTripleDesSpec,
        encrypt: true,
        data: plain,
        key: key,
        iv: iv,
      );
      expect(out.length % 8, 0);
      final back = cipher(
        kTripleDesSpec,
        encrypt: false,
        data: out,
        key: key,
        iv: iv,
      );
      expect(utf8.decode(back), 'hello 3des');
    });
  });

  group('流式算法', () {
    test('RC4 与公开向量一致', () {
      final out = cipher(
        kRc4Spec,
        encrypt: true,
        data: Uint8List.fromList(utf8.encode('Plaintext')),
        key: Uint8List.fromList(utf8.encode('Key')),
      );
      expect(toHex(out), 'bbf316e8d940af0ad3');
    });

    test('ChaCha20 零密钥零 nonce 的密钥流与 RFC 一致', () {
      final out = cipher(
        kChaCha20Spec,
        encrypt: true,
        data: Uint8List(64),
        key: Uint8List(32),
        iv: Uint8List(12),
      );
      expect(
        toHex(out),
        '76b8e0ada0f13d90405d6ae55386bd28bdd219b8a08ded1aa836efcc8b770dc7'
        'da41597c5157488d7724e03fb8d84a376a43b8f41518a11cc387b669b2ee6586',
      );
    });
  });

  test('Blowfish / RC2 往返一致', () {
    for (final spec in [kBlowfishSpec, kRc2Spec]) {
      final key = Uint8List.fromList(utf8.encode('0123456789abcdef'));
      final iv = Uint8List.fromList(utf8.encode('abcdefgh'));
      final plain = Uint8List.fromList(utf8.encode('round trip ${spec.name}'));
      final out = cipher(
        spec,
        encrypt: true,
        data: plain,
        key: key,
        iv: iv,
        mode: CipherMode.cbc,
      );
      expect(out.length % 8, 0, reason: spec.name);
      final back = cipher(
        spec,
        encrypt: false,
        data: out,
        key: key,
        iv: iv,
        mode: CipherMode.cbc,
      );
      expect(utf8.decode(back), 'round trip ${spec.name}');
    }
  });

  group('填充方案', () {
    // 各种填充的补位与还原。
    final plain = Uint8List.fromList(utf8.encode('abc'));

    for (final padding in CipherPadding.values) {
      test('${padding.label} 补齐后能还原', () {
        final padded = padBytes(plain, 16, padding);
        expect(padded.length % 16, 0);
        expect(unpadBytes(padded, 16, padding), plain);
      });
    }

    test('PKCS7 塞满一块时多补一整块', () {
      final full = Uint8List(16);
      expect(padBytes(full, 16, CipherPadding.pkcs7).length, 32);
      expect(padBytes(full, 16, CipherPadding.zero).length, 16);
    });

    test('填充损坏时报错', () {
      final broken = Uint8List(16)..[15] = 5;
      expect(
        () => unpadBytes(broken, 16, CipherPadding.pkcs7),
        throwsA(isA<CipherFailure>()),
      );
    });
  });

  group('参数校验', () {
    test('密钥长度不对', () {
      expect(
        () => cipher(
          kAesSpec,
          encrypt: true,
          data: Uint8List(4),
          key: Uint8List(8),
          iv: Uint8List(16),
        ),
        throwsA(isA<CipherFailure>()),
      );
    });

    test('偏移量长度不对', () {
      expect(
        () => cipher(
          kAesSpec,
          encrypt: true,
          data: Uint8List(4),
          key: Uint8List(16),
          iv: Uint8List(8),
        ),
        throwsA(isA<CipherFailure>()),
      );
    });

    test('ECB 不需要偏移量', () {
      final out = cipher(
        kAesSpec,
        encrypt: true,
        data: Uint8List.fromList(utf8.encode('x')),
        key: Uint8List(16),
        mode: CipherMode.ecb,
      );
      expect(out.length, 16);
    });
  });

  group('古典密码', () {
    test('凯撒：经典向量与负位移', () {
      expect(caesarEncrypt('Hello, World! 123', 3), 'Khoor, Zruog! 123');
      expect(caesarDecrypt('Khoor, Zruog! 123', 3), 'Hello, World! 123');
      expect(caesarEncrypt('Az', 1), 'Ba');
      expect(caesarEncrypt('Zz', 1), 'Aa');
      expect(caesarEncrypt('Hello', -3), 'Ebiil');
      expect(caesarEncrypt('Hello', 29), 'Khoor');
      expect(caesarDecrypt('Khoor', 55), 'Hello');
      expect(caesarEncrypt('你好, hello!', 3), '你好, khoor!');
      expect(caesarEncrypt('', 3), '');
      expect(hasLetters('Hello 你好'), isTrue);
      expect(hasLetters('123 你好'), isFalse);
    });

    test('维吉尼亚：LEMON / ATTACKATDAWN', () {
      expect(vigenereEncrypt('ATTACKATDAWN', 'LEMON'), 'LXFOPVEFRNHR');
      expect(vigenereDecrypt('LXFOPVEFRNHR', 'LEMON'), 'ATTACKATDAWN');
      expect(vigenereEncrypt('AttackAtDawn', 'lemon'), 'LxfopvEfRnhr');
      expect(vigenereDecrypt('LxfopvEfRnhr', 'lemon'), 'AttackAtDawn');
      expect(vigenereEncrypt('你好 hello, world!', 'KEY'), '你好 rijvs, uyvjn!');
      expect(vigenereDecrypt('你好 rijvs, uyvjn!', 'KEY'), '你好 hello, world!');
      expect(vigenereEncrypt('Z', 'B'), 'A');
      expect(vigenereEncrypt('HELLO', 'D'), 'KHOOR');
      expect(() => vigenereEncrypt('HI', ''), throwsA(isA<CipherFailure>()));
      expect(() => vigenereEncrypt('HI', 'K3Y'), throwsA(isA<CipherFailure>()));
    });

    test('栅栏：3 栏经典向量', () {
      const plain = 'WEAREDISCOVEREDFLEEATONCE';
      const cipher = 'WECRLTEERDSOEEFEAOCAIVDEN';
      expect(railFenceEncrypt(plain, 3), cipher);
      expect(railFenceDecrypt(cipher, 3), plain);
      expect(railFenceEncrypt('HELLOWORLD', 2), 'HLOOLELWRD');
      expect(railFenceDecrypt('HLOOLELWRD', 2), 'HELLOWORLD');
      expect(railFenceEncrypt('ABCDE', 6), 'ABCDE');
      expect(railFenceEncrypt('HELLO', 1), 'HELLO');
      const wide = '栅栏密码测试: 你好🌍 world 123!';
      expect(railFenceDecrypt(railFenceEncrypt(wide, 4), 4), wide);
      expect(() => railFenceEncrypt('HI', 0), throwsA(isA<CipherFailure>()));
    });

    test('希尔：GYBNQKURP / ACT → POH', () {
      expect(hillEncrypt('ACT', 'GYBNQKURP'), 'POH');
      expect(hillDecrypt('POH', 'GYBNQKURP'), 'ACT');
      expect(hillEncrypt('SHORT', 'hill').length, 6);
      expect(hillDecrypt(hillEncrypt('SHORT', 'hill'), 'HILL'), 'SHORTX');
      expect(hillEncrypt('SH', 'hill'), 'AP');
      expect(hillDecrypt('AP', 'HILL'), 'SH');
      expect(hillEncrypt('a ct!', 'GYBNQKURP'), 'POH');
      expect(hillEncrypt('你好 123', 'GYBNQKURP'), '');
      expect(hillEncrypt('AC', 'KKKK'), 'UU');
      expect(hillKeySize('HILL'), 2);
      expect(hillKeySize('gybnqkurp'), 3);
      expect(hillKeySize('AB'), 0);
      expect(
        () => hillDecrypt('UU', 'KKKK'),
        throwsA(isA<CipherFailure>()),
      );
      expect(
        () => hillEncrypt('ACT', 'ABC'),
        throwsA(isA<CipherFailure>()),
      );
    });

    test('Cisco Type 7：手算向量与往返', () {
      expect(kType7Key, r'tfd;kfoA,.iyewrkldJKDHSUBsgvCa6983;tzqxR59ee$eoH');
      expect(type7Encrypt('A', 0), '0035');
      expect(type7Encrypt('cisco', 1), '01050D480809');
      expect(type7Decrypt('00 35'), 'A');
      expect(type7Decrypt('01050d480809'), 'cisco');
      expect(type7Encrypt('A', 99).substring(0, 2), '0F');
      expect(type7Encrypt('A', -3).substring(0, 2), '00');
      expect(type7Encrypt('', 5), '05');
      expect(type7Decrypt('05'), '');
      const long = '1234567890abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ中文测试#@!';
      for (final salt in [0, 7, 15]) {
        expect(type7Decrypt(type7Encrypt(long, salt)), long);
      }
      final random = type7Encrypt('hello', null);
      expect(type7Decrypt(random), 'hello');
      expect(() => type7Decrypt('0'), throwsA(isA<CipherFailure>()));
      expect(() => type7Decrypt('FF35'), throwsA(isA<CipherFailure>()));
    });
  });
}
