import 'package:develop_assistant/ui/tools/hash/hmac_digest.dart';
import 'package:develop_assistant/ui/tools/hash/keccak_core.dart';
import 'package:flutter_test/flutter_test.dart';

/// SHA3 / SHAKE / Keccak / HMAC 的参考向量回归测试。
///
/// SHA3 与 Keccak 向量来自 FIPS 202 / js-sha3 以及 magic-tools 对应 lib.test.ts；
/// HMAC 向量来自 RFC 4231（SHA-2 家族）与 Python hashlib 交叉验证。
void main() {
  const longText =
      'Keccak 你好 🌍 xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx 0';

  group('SHA3 / SHAKE', () {
    test('空串向量与 FIPS 202 一致', () {
      expect(
        sha3224(''),
        '6b4e03423667dbb73b6e15454f0eb1abd4597f9a1b078e3f5b5a6bc7',
      );
      expect(
        sha3256(''),
        'a7ffc6f8bf1ed76651c14756a061d662f580ff4de43b49fa82d80a4b80f8434a',
      );
      expect(
        sha3384(''),
        '0c63a75b845e4f7d01107d852e4c2485c51a50aaaa94fc61995e71bbee983a2a'
        'c3713831264adb47fb6bd1e058d5f004',
      );
      expect(
        sha3512(''),
        'a69f73cca23a9ac5c8b567dc185a756e97c982164fe25859e0d1dcc1475c80a6'
        '15b2123af1f5f94c11e3e9402c3ac558f500199d95b6d3e301758586281dcd26',
      );
      expect(
        shake128('', 256),
        '7f9c2ba4e88f827d616045507605853ed73b8093f6efbc88eb1a6eacfa66ef26',
      );
      expect(
        shake256('', 256),
        '46b9dd2b0ba88d13233b3feb743eeb243fcd52ea62b81b82b50c27646ed5762f',
      );
      expect(
        shake128('', 512),
        '7f9c2ba4e88f827d616045507605853ed73b8093f6efbc88eb1a6eacfa66ef26'
        '3cb1eea988004b93103cfb0aeefd2a686e01fa4a58e8a3639ca8a1e3f9ae57e2',
      );
      expect(
        shake256('', 512),
        '46b9dd2b0ba88d13233b3feb743eeb243fcd52ea62b81b82b50c27646ed5762f'
        'd75dc4ddd8c0f200cb05019d67b592f6fc821c49479ab48640292eacb3b7c4be',
      );
    });

    test('"abc" 向量', () {
      expect(
        sha3224('abc'),
        'e642824c3f8cf24ad09234ee7d3c766fc9a3a5168d0c94ad73b46fdf',
      );
      expect(
        sha3256('abc'),
        '3a985da74fe225b2045c172d6bd390bd855f086e3e9d525b46bfe24511431532',
      );
      expect(
        sha3384('abc'),
        'ec01498288516fc926459f58e2c6ad8df9b473cb0fc08c2596da7cf0e49be4b2'
        '98d88cea927ac7f539f1edf228376d25',
      );
      expect(
        sha3512('abc'),
        'b751850b1a57168a5693cd924b6b096e08f621827444f70d884f5d0240d2712e'
        '10e116e9192af3c91a7ec57647e3934057340b4cf408d5a56592f8274eec53f0',
      );
    });

    test('中文 / emoji 跨块消息', () {
      final text = longText * 3;
      expect(
        sha3224(text),
        '48a705f140b013cc883a01b169869f9cf8e60ced27ce13458ea84e09',
      );
      expect(
        sha3256(text),
        'e92c410207f4d1acb10bfc7cc6063e158dde91698c64425a328ccc082763fb65',
      );
      expect(
        sha3384(text),
        'ce7ffd8013ed8a482722ef3cc265eba7333ada13c0029509071b45576cd2567d'
        'e85eb22f44f411f3ee02f2220bdf1e1c',
      );
      expect(
        sha3512(text),
        '4b062f78164c3b63a49cb7cea02da84201bf9e185f7a6cfd3d1781a4ce05dbd3'
        'f8d754b3a5c01f556e48fea1d7f6ef555538fadcb8e1294a3964d5f3feace039',
      );
    });

    test('SHAKE 可扩展输出与非法长度', () {
      final r256 = shake128('abc', 256);
      final r1024 = shake128('abc', 1024);
      expect(r1024.length, 1024 ~/ 4);
      expect(r1024.startsWith(r256), isTrue);
      expect(shake256('abc', 1024).length, 256);
      for (final bad in <int>[0, -8, 100, 3]) {
        expect(() => shake128('abc', bad), throwsFormatException);
        expect(() => shake256('abc', bad), throwsFormatException);
      }
    });
  });

  group('Keccak', () {
    test('空串向量', () {
      expect(
        keccak224(''),
        'f71837502ba8e10837bdd8d365adb85591895602fc552b48b7390abd',
      );
      expect(
        keccak256(''),
        'c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470',
      );
      expect(
        keccak384(''),
        '2c23146a63a29acf99e73b88f8c24eaa7dc60aa771780ccc006afbfa8fe2479b'
        '2dd2b21362337441ac12b515911957ff',
      );
      expect(
        keccak512(''),
        '0eab42de4c3ceb9235fc91acffe746b29c29a8c366b7c60e4e67c466f36a4304'
        'c00fa9caf9d87976ba469bcbe06713b435f091ef2769fb160cdab33d3670680e',
      );
    });

    test('"abc" 向量', () {
      expect(
        keccak224('abc'),
        'c30411768506ebe1c2871b1ee2e87d38df342317300a9b97a95ec6a8',
      );
      expect(
        keccak256('abc'),
        '4e03657aea45a94fc7d47ba826c8d667c0d1e6e33a64a036ec44f58fa12d6c45',
      );
      expect(
        keccak384('abc'),
        'f7df1165f033337be098e7d288ad6a2f74409d7a60b49c36642218de161b1f99'
        'f8c681e4afaf31a34db29fb763e3c28e',
      );
      expect(
        keccak512('abc'),
        '18587dc2ea106b9a1563e32b3312421ca164c7f1f07bc922a9c83d77cea3a1e5'
        'd0c69910739025372dc14ac9642629379540c17e2a65b19d77aa511a9d00bb96',
      );
    });

    test('中文 / emoji 跨块消息', () {
      final text = longText * 3;
      expect(
        keccak224(text),
        '8607824a071df66c564f7808df8e90de40fbdfe2a3873d1766dc0cbe',
      );
      expect(
        keccak256(text),
        '750d2b6b539b31071dd882633aa8136653778c8e6bd4038299cb8247ec4054c2',
      );
      expect(
        keccak384(text),
        '67f5fe7daaf2217c6a71525f826e1efe946d3103f748670b9b0592a62cd2b2c1'
        'b8c117406ee23adc59863b9a0572aaef',
      );
      expect(
        keccak512(text),
        '2778677f9285f1bdef58f45aaa6228a80de28f69f5e66aceee38a52631101f6b'
        '119f61dd11a355f16f5ea9428f32a0a63659fcbf21e08fd1f38f6e2c188832fc',
      );
    });
  });

  group('HMAC', () {
    final entries = computeHmacs(
      'The quick brown fox jumps over the lazy dog',
      'key',
    );
    String hexOf(String id) =>
        entries.firstWhere((entry) => entry.id == id).hex;

    test('RFC 4231 与参考向量', () {
      expect(hexOf('md5'), '80070713463e7749b90c2dc24911e275');
      expect(hexOf('sha1'), 'de7c9b85b8b78aa6bc8a7a36f70a90701c9db4d9');
      expect(hexOf('ripemd160'), '50278a77d4d7670561ab72e867383aef6ce50b3e');
      expect(
        hexOf('sha224'),
        '88ff8b54675d39b8f72322e65ff945c52d96379988ada25639747e69',
      );
      expect(
        hexOf('sha256'),
        'f7bc83f430538424b13298e6aa6fb143ef4d59a14946175997479dbc2d1a3cd8',
      );
      expect(
        hexOf('sha384'),
        'd7f4727e2c0b39ae0f1e40cc96f60242d5b7801841cea6fc592c5d3e1ae50700'
        '582a96cf35e1e554995fe4e03381c237',
      );
      expect(
        hexOf('sha512'),
        'b42af09057bac1e2d41708e48a902e09b5ff7f12ab428a4fe86653c73dd248fb'
        '82f948a549f7b791a5b41915ee4d1ec3935357e4e2317250d0372afa2ebeeb3a',
      );
      expect(
        hexOf('sha3'),
        '237a35049c40b3ef5ddd960b3dc893d8284953b9a4756611b1b61bffcf53edd9'
        '79f93547db714b06ef0a692062c609b70208ab8d4a280ceee40ed8100f293063',
      );
    });

    test('结果顺序固定且支持空密钥', () {
      expect(entries.map((entry) => entry.id).toList(), <String>[
        'md5',
        'sha1',
        'ripemd160',
        'sha256',
        'sha3',
        'sha224',
        'sha384',
        'sha512',
      ]);
      final emptyKey = computeHmacs('abc', '');
      expect(emptyKey.first.hex, isNotEmpty);
      expect(emptyKey.first.hex.length, 32);
      for (final entry in entries) {
        expect(RegExp(r'^[0-9a-f]+$').hasMatch(entry.hex), isTrue);
      }
    });
  });
}
