import 'dart:convert';
import 'dart:typed_data';

import 'package:develop_assistant/ui/tools/crypto/cipher_core.dart';
import 'package:develop_assistant/ui/tools/crypto/cipher_specs.dart';
import 'package:develop_assistant/ui/tools/crypto/classical_ciphers.dart';
import 'package:develop_assistant/ui/tools/crypto/custom_ciphers.dart';
import 'package:develop_assistant/ui/tools/crypto/rsa_cipher.dart';
import 'package:develop_assistant/ui/tools/crypto/sm2_cipher.dart';
import 'package:develop_assistant/ui/tools/crypto/sm9_cipher.dart';
import 'package:develop_assistant/ui/tools/crypto/sm9_pairing.dart';
import 'package:develop_assistant/ui/tools/crypto/sm3_digest.dart';
import 'package:develop_assistant/ui/tools/crypto/xxtea_cipher.dart';
import 'package:develop_assistant/ui/tools/crypto/zuc_cipher.dart';

import 'dart:io';

import 'package:pointycastle/export.dart';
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

  group('TEA 家族 / RC5 / RC6 / SM4 / Rabbit（magic-tools 参考向量）', () {
    test('TEA：32 轮分组向量与全零密钥向量', () {
      final key = hex('00112233445566778899aabbccddeeff');
      expect(
        toHex(
          cipher(
            kTeaSpec,
            encrypt: true,
            data: hex('0123456789abcdef'),
            key: key,
            mode: CipherMode.ecb,
          ),
        ),
        '126c6b92c0653a3e83234447e5d31fc1',
      );
      expect(
        toHex(
          cipher(
            kTeaSpec,
            encrypt: true,
            data: Uint8List(8),
            key: Uint8List(16),
            mode: CipherMode.ecb,
          ),
        ),
        '41ea3a0a94baa9403d020d08524ef0c8',
      );
    });

    test('XTEA：mcrypt 参考向量', () {
      final vectors = <List<String>>[
        ['Hello', '1234567890123456', 'ce413cc66ef918f0'],
        [
          'test vector 1',
          'super secret key',
          'df5394fcf357bfe274fc79109a3570cb',
        ],
        [
          'Hello, world!',
          '1234567890123456',
          'c0553954398068ca9ba33723e9c9ca96',
        ],
        [
          '中文测试hello世界',
          '1234567890123456',
          'ddc5df08d9ecd4860dc1f9dd1f41e24365eb6c379143cbdb',
        ],
      ];
      for (final vector in vectors) {
        final out = cipher(
          kXteaSpec,
          encrypt: true,
          data: Uint8List.fromList(utf8.encode(vector[0])),
          key: Uint8List.fromList(utf8.encode(vector[1])),
          mode: CipherMode.ecb,
        );
        expect(toHex(out), vector[2], reason: vector[0]);
      }
    });

    test('RC5-32/12/16 单块向量（npm rc5@2.1.0）', () {
      const vectors = <List<String>>[
        [
          '00000000000000000000000000000000',
          '0000000000000000',
          '21a5dbee154b8f6d',
        ],
        [
          '000102030405060708090a0b0c0d0e0f',
          '0000000000000000',
          'b05f67ed0913b5a2',
        ],
        [
          '000102030405060708090a0b0c0d0e0f',
          '0102030405060708',
          '734795f82abff1ba',
        ],
        ['0001020304050607', '0000000000000000', '1a82fabe15e3a1ac'],
        ['c0ffee', '0000000000000000', '83f8ca317c1397d9'],
      ];
      for (final vector in vectors) {
        final engine = Rc5Engine()..init(true, KeyParameter(hex(vector[0])));
        final out = Uint8List(8);
        engine.processBlock(hex(vector[1]), 0, out, 0);
        expect(toHex(out), vector[2], reason: vector[0]);
        final back = Rc5Engine()..init(false, KeyParameter(hex(vector[0])));
        final plain = Uint8List(8);
        back.processBlock(out, 0, plain, 0);
        expect(toHex(plain), vector[1]);
      }
    });

    test('RC6-32/20/16 单块向量（Bouncy Castle）', () {
      const vectors = <List<String>>[
        [
          '00000000000000000000000000000000',
          '80000000000000000000000000000000',
          'f71f65e7b80c0c6966fee607984b5cdf',
        ],
        [
          '000000000000000000000000000000008000000000000000',
          '00000000000000000000000000000000',
          'dd04c176440bbc6686c90aee775bd368',
        ],
        [
          '1000000000000000000000000000000000000000000000000000000000000000',
          '00000000000000000000000000000000',
          '11395d4bfe4c8258979ee2bf2d24dff4',
        ],
      ];
      for (final vector in vectors) {
        final engine = Rc6Engine()..init(true, KeyParameter(hex(vector[0])));
        final out = Uint8List(16);
        engine.processBlock(hex(vector[1]), 0, out, 0);
        expect(toHex(out), vector[2], reason: vector[0]);
        final back = Rc6Engine()..init(false, KeyParameter(hex(vector[0])));
        final plain = Uint8List(16);
        back.processBlock(out, 0, plain, 0);
        expect(toHex(plain), vector[1]);
      }
    });

    test('SM4：GB/T 32907 标准示例', () {
      final key = hex('0123456789abcdeffedcba9876543210');
      final out = cipher(
        kSm4Spec,
        encrypt: true,
        data: hex('0123456789abcdeffedcba9876543210'),
        key: key,
        mode: CipherMode.ecb,
      );
      expect(
        toHex(out),
        '681edf34d206965e86b3e94f536e4246002a8a4efa863ccad024ac0300bb40d2',
      );
      final back = cipher(
        kSm4Spec,
        encrypt: false,
        data: out,
        key: key,
        mode: CipherMode.ecb,
      );
      expect(toHex(back), '0123456789abcdeffedcba9876543210');
    });

    test('SM4：CBC 往返', () {
      final key = Uint8List.fromList(utf8.encode('0123456789abcdef'));
      final iv = Uint8List.fromList(utf8.encode('fedcba9876543210'));
      final out = cipher(
        kSm4Spec,
        encrypt: true,
        data: Uint8List.fromList(utf8.encode('国密 SM4 往返')),
        key: key,
        iv: iv,
      );
      final back = cipher(
        kSm4Spec,
        encrypt: false,
        data: out,
        key: key,
        iv: iv,
      );
      expect(utf8.decode(back), '国密 SM4 往返');
    });

    test('Rabbit：零密钥零 IV 密钥流（RFC 4503）', () {
      final out = cipher(
        kRabbitSpec,
        encrypt: true,
        data: Uint8List(32),
        key: Uint8List(16),
        iv: Uint8List(8),
      );
      expect(
        toHex(out),
        'edb70567375dcd7cd89554f85e27a7c68d4adc7032298f7bd4eff504aca6295f',
      );
    });

    test('XXTEA：xxtea-js 参考向量', () {
      String encryptHex(String text, String key) =>
          toHex(xxteaEncrypt(utf8.encode(text), utf8.encode(key)));
      expect(encryptHex('a', '1234567890123456'), 'b304ba428f3bd32a');
      expect(
        encryptHex('Hello', '1234567890123456'),
        '398f33aa046bc98af9f7da1c',
      );
      expect(
        encryptHex('Hello, world!', '1234567890123456'),
        '3ed2629e7ccd69945a434891d74506d93170d892',
      );
      expect(
        encryptHex('Hello, 世界! 你好世界', '1234567890123456'),
        '7ad44f30909dac2bd7e4a9bb6126c4305f5b96d6932393fb38afe4dce3852a52',
      );
      expect(encryptHex('1234', 'How are you doing?'), '75f7dc5f7badfbbc');
      // 超长密钥只取前 16 字节
      expect(
        encryptHex(
          '1234567890123456abcdefghijklmnop',
          'key1234567890123456789',
        ),
        'a4b4f3c8cf92143333fcf280595be3f1a5bb157337334741e6c09e5fea0898fec9257e58',
      );
    });

    test('XXTEA：1~40 字节逐一遍历互逆', () {
      final key = utf8.encode('1234567890123456');
      for (var length = 1; length <= 40; length++) {
        final data = List<int>.generate(length, (i) => (i * 7 + 3) & 0xFF);
        final out = xxteaEncrypt(data, key);
        expect(xxteaDecrypt(out, key), data, reason: 'length=$length');
      }
    });

    test('XXTEA：非法密文抛错', () {
      final key = utf8.encode('1234567890123456');
      expect(
        () => xxteaDecrypt([1, 2, 3], key),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => xxteaDecrypt(List<int>.filled(8, 0), key),
        throwsA(isA<FormatException>()),
      );
    });

    test('新算法的各模式往返一致', () {
      final specs = [kTeaSpec, kXteaSpec, kRc5Spec, kRc6Spec, kSm4Spec];
      final text = Uint8List.fromList(utf8.encode('开发者助手 hello world'));
      for (final spec in specs) {
        for (final mode in spec.modes) {
          final key = Uint8List.fromList(
            List<int>.generate(spec.keyLengths.first, (i) => i + 1),
          );
          final iv = mode.needsIv
              ? Uint8List.fromList(
                  List<int>.generate(spec.ivLength!, (i) => i * 3 + 1),
                )
              : null;
          final out = cipher(
            spec,
            encrypt: true,
            data: text,
            key: key,
            iv: iv,
            mode: mode,
          );
          final back = cipher(
            spec,
            encrypt: false,
            data: out,
            key: key,
            iv: iv,
            mode: mode,
          );
          expect(back, text, reason: '${spec.name} $mode');
        }
      }
    });
  });

  group('RSA（PEM 密钥，RSA-OAEP + SHA-256）', () {
    final publicPem = File('test/fixtures/rsa_public.pem').readAsStringSync();
    final privatePem = File('test/fixtures/rsa_private.pem').readAsStringSync();

    test('PEM 判定', () {
      expect(isPublicPem(publicPem), isTrue);
      expect(isPrivatePem(publicPem), isFalse);
      expect(isPrivatePem(privatePem), isTrue);
      expect(isPublicPem(privatePem), isFalse);
    });

    test('公钥加密 / 私钥解密往返', () {
      const plain = 'RSA 加解密测试 123!@#';
      final cipher = rsaEncryptText(publicPem, plain);
      expect(base64.decode(cipher).length, 256);
      expect(rsaDecryptText(privatePem, cipher), plain);
    });

    test('超长明文自动分段（600 字节）', () {
      final plain = '分块测试块' * 100;
      final cipher = rsaEncryptText(publicPem, plain);
      expect(base64.decode(cipher).length % 256, 0);
      expect(base64.decode(cipher).length, greaterThan(512));
      expect(rsaDecryptText(privatePem, cipher), plain);
    });

    test('emoji / 中文往返，密文非 Base64 时报错', () {
      const plain = '你好，世界！🚀 RSA-OAEP';
      final cipher = rsaEncryptText(publicPem, plain);
      expect(rsaDecryptText(privatePem, cipher), plain);
      expect(() => rsaDecryptText(privatePem, '!!!'), throwsA(anything));
    });

    test('密文长度不对 / 密钥不对都报错', () {
      expect(
        () => rsaDecryptBytes(privatePem, Uint8List(100)),
        throwsA(isA<CipherFailure>()),
      );
      expect(
        () => rsaEncryptBytes(
          '-----BEGIN PUBLIC KEY-----\nAAAA\n-----END PUBLIC KEY-----',
          Uint8List.fromList([1]),
        ),
        throwsA(anything),
      );
    });
  });

  group('SM3 / SM2（GB/T 32905、32918.4）', () {
    // OpenSSL 生成的 SM2 密钥对（openssl genpkey -algorithm SM2）
    const sm2Private =
        '3fd35c4003315cf03a78b5abaf04d0ea9150a7756d4d8e9772b1f9bf1decdd0b';
    const sm2Public =
        '04ffc30b314142124fa95ea2662495b828670d7eec13092c0e84d2f528345870'
        'e45e2b44d9c01e839dda2a39092fe1984304f4ce5630e74bdf488df083ba43f21d';
    // 由上面密钥对加密「openssl 互通测试」得到的 C1C3C2 密文（OpenSSL 交叉验证）
    const sm2OsslCipher =
        '75cb281e59fd2aecea92b993ea9d36b306d8df72532baa82bf974a00d88d9731'
        '7ee2509dd16aba4685bd4a48aa29f49010a15d162dfbbe566f81847b383da0ab'
        '8c7fef760d01e9c4d8d46142fd2982da970055cc85da5a376da6a7ecacb5ebe'
        'dac8a78cac0eac8f76aa6591c2dd311ae2d01973a';

    test('SM3 标准向量', () {
      expect(
        sm3OfText('abc'),
        '66c7f0f462eeedd9d1f2d46bdc10e4e24167c4875cf2f7a2297da02b8f4ba8e0',
      );
      expect(
        sm3OfText('abcd' * 16),
        'debe9ff92275b8a138604889c18e5a4d6fdb70e5387e5765293dcba39c0c5732',
      );
      expect(sm3Digest(const <int>[]).length, 32);
    });

    test('SM2 由私钥推导公钥（与 OpenSSL 一致）', () {
      expect(sm2DerivePublicKey(sm2Private), sm2Public);
    });

    test('SM2 解 OpenSSL 产生的密文', () {
      expect(sm2DecryptText(sm2OsslCipher, sm2Private), 'openssl 互通测试');
    });

    test('SM2 加解密往返（中文 + emoji + 长文本）', () {
      const msg = 'SM2 国密算法 🚀 你好，世界！';
      final cipher = sm2EncryptText(msg, sm2Public);
      expect(sm2DecryptText(cipher, sm2Private), msg);

      final long = 'kdf-分块验证' * 300;
      expect(sm2DecryptText(sm2EncryptText(long, sm2Public), sm2Private), long);
    });

    test('SM2 固定 k 时密文可复现', () {
      final k = BigInt.parse(
        '59276E27D506861A16680F3AD9C02DCCEF3CC1FA3CDBE4CE6D54B80DEAC1BC21',
        radix: 16,
      );
      final first = sm2EncryptText('same', sm2Public, k: k);
      final second = sm2EncryptText('same', sm2Public, k: k);
      expect(first, second);
      expect(sm2DecryptText(first, sm2Private), 'same');
    });

    test('SM2 非法输入报错', () {
      expect(
        () => sm2DerivePublicKey('00' * 32),
        throwsA(isA<CipherFailure>()),
      );
      expect(
        () => sm2EncryptText('x', '03abcd'),
        throwsA(isA<CipherFailure>()),
      );
      expect(
        () => sm2DecryptText('aabb', sm2Private),
        throwsA(isA<CipherFailure>()),
      );
      // 篡改 C2 最后 1 字节 → C3 校验失败
      final cipher = sm2EncryptText('tamper', sm2Public);
      final bytes = hexToBytes(cipher);
      bytes[bytes.length - 1] ^= 0xFF;
      expect(
        () => sm2DecryptText(bytesToHex(bytes), sm2Private),
        throwsA(isA<CipherFailure>()),
      );
    });
  });

  group('ZUC（GB/T 33133.1-2016 与 ZUC256-version1.1）', () {
    test('ZUC-128 标准向量（附录 A 例 1 / 2 / 3）', () {
      expect(
        bytesToHex(
          zuc128Keystream(List<int>.filled(16, 0), List<int>.filled(16, 0), 8),
        ),
        '27bede74018082da',
      );
      expect(
        bytesToHex(
          zuc128Keystream(
            List<int>.filled(16, 0xFF),
            List<int>.filled(16, 0xFF),
            8,
          ),
        ),
        '0657cfa07096398b',
      );
      expect(
        bytesToHex(
          zuc128Keystream(
            hexToBytes('3d4c4be96a82fdaeb58f641db17b455b'),
            hexToBytes('84319aa8de6915ca1f6bda6bfbd8c766'),
            8,
          ),
        ),
        '14f1c2723279c419',
      );
    });

    test('ZUC-256 标准向量', () {
      expect(
        bytesToHex(
          zuc256Keystream(List<int>.filled(32, 0), List<int>.filled(23, 0), 8),
        ),
        '58d03ad62e032ce2',
      );
      expect(
        bytesToHex(
          zuc256Keystream(
            List<int>.filled(32, 0xFF),
            List<int>.filled(23, 0xFF),
            8,
          ),
        ),
        '3356cbaed1a1c18b',
      );
    });

    test('ZUC-128 / ZUC-256 加解密对称（含非 4 字节整数倍）', () {
      final key128 = List<int>.generate(16, (i) => i);
      final iv128 = List<int>.generate(16, (i) => 15 - i);
      final key256 = List<int>.generate(32, (i) => (i * 7 + 1) & 0xFF);
      final iv256 = List<int>.generate(23, (i) => (i * 11 + 3) & 0xFF);
      for (final length in [0, 1, 3, 4, 5, 17, 64]) {
        final data = List<int>.generate(length, (i) => (i * 37 + 11) & 0xFF);
        expect(
          bytesToHex(
            zuc128Process(zuc128Process(data, key128, iv128), key128, iv128),
          ),
          bytesToHex(data),
        );
        expect(
          bytesToHex(
            zuc256Process(zuc256Process(data, key256, iv256), key256, iv256),
          ),
          bytesToHex(data),
        );
      }
    });

    test('密钥 / IV 长度不对时报错', () {
      expect(
        () => Zuc128(List<int>.filled(15, 0), List<int>.filled(16, 0)),
        throwsArgumentError,
      );
      expect(
        () => Zuc256(List<int>.filled(32, 0), List<int>.filled(16, 0)),
        throwsArgumentError,
      );
    });
  });

  group('SM9（GM/T 0044-2016，GmSSL 向量）', () {
    // GmSSL v3.2.0 生成的加密主密钥与 Alice@example.com 的密钥材料
    const encMsk =
        '24fbed0f16291a495d0552798b388130d539402dba727dd3548c0e0b371c8981';
    const encMpk =
        '046a7b1da01718812b761825596c7528f1c3421c5036df51e0ffd5a0e3026d5c77'
        '8e8cf5f80168c1a66df21539648c21862b0bdbaf20696a536146a436b0c67c86';
    const encDe =
        '0406a5a2598cf3f2d69d78b293598798197c886a71b049d1a20a284ed7fae89585'
        '7933b0bdf598b0e8e6f1af6225a0bed388c34168170885789798322c5bca31b2'
        '51390e5d39a081cdd82d82c7385349a818ab899e0ec92e47d84f47408d53d7c3'
        '64cb0063c134484deb25e033be23668b437d13c4a4c6711e0656ef325fb8a844';
    // GmSSL 对 'hello sm9' 产生的 C1||C3||C2 密文
    const cipherC1 =
        '043995d0586b6767d17089f4fa7a000b40bdb1b20edd3232c02e2eabdcd3b0a9cd'
        '2dd3688ad5a376d27b6fc5d390592e9e6ada6895e017a62f011500841f49d3c2';
    const cipherC3 =
        '88b6da9248776b03cb83564688d708a8da6b7cee3b509070e4ae4e3ed05aabfd';
    const cipherC2 = '36bb45c4a05e05c3b2';

    const signMsk =
        'b1732663dbfed786cd1325be3e515001a489364475ebbed0a6d7309f8a752cca';
    const signMpk =
        '04b327191fbc834e8c4442e32bfd21be818f5eeaf248c1df3f13d0e0be27deff'
        '6a9674bae50295b4c905917ba2ff121e4dad335f48e593a3517ad04e1763809c'
        '9a18145426ba13e78cc932800ba6a15be35177e178d8bb60b06f66e79bf00b27'
        '606335e91c489f5c105057b06b50d5525436fd7a9aeae8900d329c2ddc492a82bc';
    const signDs =
        '0445a74bd58b67af2bc447368cab89913c9cfde0ba7ae4043ad0400ab6360d32'
        '3cb39cfa891c6263b519e37cb847329bd4bfb4fdb586995bb24e23a30e352ba330';
    const sigH =
        '29ce1d0896583f2c3d0a0808c4e20394707a10c439bea33fa5afa276726c5922';
    const sigS =
        '041acccc71f856c3d6e1f8a902b4490c15b04ece0dd5673a803f604fe3bf49d18a'
        'ada5f84b7d77fbbc197351b8dfa5183581f7ddfbf128fe0e43610df03eed88bb';
    const id = 'Alice@example.com';

    test('SM9 由主私钥推导主公钥（与 GmSSL 一致）', () {
      expect(sm9EncMasterPublicKey(encMsk), encMpk);
      expect(sm9SignMasterPublicKey(signMsk), signMpk);
    });

    test('SM9 提取用户私钥（与 GmSSL 一致）', () {
      expect(sm9ExtractEncUserKey(encMsk, id), encDe);
      expect(sm9ExtractSignUserKey(signMsk, id), signDs);
    });

    test('SM9 解 GmSSL 产生的密文', () {
      expect(
        sm9DecryptText(encDe, id, cipherC1 + cipherC3 + cipherC2),
        'hello sm9',
      );
    });

    test('SM9 验签 GmSSL 产生的签名', () {
      expect(sm9Verify(signMpk, id, 'hello sm9 sign', sigH + sigS), isTrue);
      expect(
        sm9Verify(signMpk, id, 'hello sm9 tampered', sigH + sigS),
        isFalse,
      );
    });

    test('SM9 加解密与签名验签往返', () {
      const msg = 'SM9 国密标识密码 🚀 你好';
      final cipher = sm9Encrypt(encMpk, id, msg);
      expect(sm9DecryptText(encDe, id, cipher), msg);

      final sig = sm9Sign(signMpk, signDs, 'message 2');
      expect(sm9Verify(signMpk, id, 'message 2', sig), isTrue);
      expect(sm9Verify(signMpk, id, 'message 3', sig), isFalse);
    });

    test('SM9 失败场景报错', () {
      expect(() => sm9Encrypt('03abcd', id, 'x'), throwsFormatException);
      expect(() => sm9DecryptText(encDe, id, 'aabb'), throwsFormatException);
      // 换一个 ID 提取的用户私钥解不开原密文（C3 校验失败）
      final otherDe = sm9ExtractEncUserKey(encMsk, 'Bob@example.com');
      expect(
        () => sm9DecryptText(otherDe, id, cipherC1 + cipherC3 + cipherC2),
        throwsFormatException,
      );
      expect(
        () => sm9Encrypt(encMpk, id, 'x' * (kSm9MaxPlaintext + 1)),
        throwsFormatException,
      );
      expect(
        () => sm9Verify(signMpk, id, 'hello sm9 sign', 'aabb'),
        throwsFormatException,
      );
    });

    test('SM9 双线性对满足双线性', () {
      final a = BigInt.parse('1234567890abcdef1234567890abcdef', radix: 16);
      final b = BigInt.parse('0fedcba0987654321fedcba09876543', radix: 16);
      final base = sm9Pairing(sm9P2, sm9P1);
      final direct = sm9Pairing(sm9P2.mul(a), sm9P1.mul(b));
      expect(direct.toString(), base.pow(a * b).toString());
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
      expect(() => hillDecrypt('UU', 'KKKK'), throwsA(isA<CipherFailure>()));
      expect(() => hillEncrypt('ACT', 'ABC'), throwsA(isA<CipherFailure>()));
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
      const long =
          '1234567890abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ中文测试#@!';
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
