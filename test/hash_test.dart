import 'dart:convert';

import 'package:develop_assistant/ui/tools/hash/hash_digest.dart';
import 'package:flutter_test/flutter_test.dart';

/// 哈希工具的参考向量回归测试。
///
/// 向量取自 NIST / RFC 标准示例（SHA 系列）、RIPEMD-160 论文附录、
/// GB/T 32905-2016（SM3），以及 magic-tools 的 sm3.test.ts。
void main() {
  String hexOf(List<HashEntry> entries, String id) =>
      entries.firstWhere((entry) => entry.id == id).hex;

  group('标准向量 "abc"', () {
    final entries = computeHashes('abc');

    test('MD5 与 16 位截取', () {
      expect(hexOf(entries, 'md5'), '900150983cd24fb0d6963f7d28e17f72');
      expect(hexOf(entries, 'md5-16'), '3cd24fb0d6963f7d');
    });

    test('RipeMD-160', () {
      expect(
        hexOf(entries, 'ripemd160'),
        '8eb208f7e05d987a9b044a8e98c6b087f15a0bfc',
      );
    });

    test('SHA-1 / SHA-2 家族', () {
      expect(
        hexOf(entries, 'sha1'),
        'a9993e364706816aba3e25717850c26c9cd0d89d',
      );
      expect(
        hexOf(entries, 'sha224'),
        '23097d223405d8228642a477bda255b32aadbce4bda0b3f7e36c9da7',
      );
      expect(
        hexOf(entries, 'sha256'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
      expect(
        hexOf(entries, 'sha384'),
        'cb00753f45a35e8bb5a03d699ac65007272c32ab0eded1631a8b605a43ff5bed'
        '8086072ba1e7cc2358baeca134c825a7',
      );
      expect(
        hexOf(entries, 'sha512'),
        'ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a'
        '2192992a274fc1a836ba3c23a3feebbd454d4423643ce80e2a9ac94fa54ca49f',
      );
    });

    test('SM3（GB/T 32905-2016）', () {
      expect(
        hexOf(entries, 'sm3'),
        '66c7f0f462eeedd9d1f2d46bdc10e4e24167c4875cf2f7a2297da02b8f4ba8e0',
      );
    });
  });

  group('空串与多块消息', () {
    test('空内容的摘要', () {
      final entries = computeHashes('');
      expect(hexOf(entries, 'md5'), 'd41d8cd98f00b204e9800998ecf8427e');
      expect(hexOf(entries, 'md5-16'), '8f00b204e9800998');
      expect(
        hexOf(entries, 'sha256'),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      // magic-tools 用 crypto-js 的 SHA3 默认 512 位输出。
      expect(
        hexOf(entries, 'sha3'),
        'a69f73cca23a9ac5c8b567dc185a756e97c982164fe25859e0d1dcc1475c80a6'
        '15b2123af1f5f94c11e3e9402c3ac558f500199d95b6d3e301758586281dcd26',
      );
      expect(
        hexOf(entries, 'sm3'),
        '1ab21d8355cfa17f8e61194831e81a8f22bec8c728fefb747ed035eb5082aa2b',
      );
    });

    test('跨分块边界的长消息', () {
      expect(
        hexOf(computeHashes('abcd' * 16), 'sm3'),
        'debe9ff92275b8a138604889c18e5a4d6fdb70e5387e5765293dcba39c0c5732',
      );
      expect(
        hexOf(computeHashes('b' * 65), 'sm3'),
        'ce28fa7f099169b0ba9ef57177992ca36469cb2fa2ff77608dcb4ccb446dee30',
      );
      expect(
        hexOf(computeHashes('a' * 1000000), 'sm3'),
        'c8aaf89429554029e231941a2acc0ad61ff2a5acd8fadd25847a3a732b3b02c3',
      );
    });

    test('UTF-8 中文内容', () {
      final entries = computeHashes('中文测试abc123');
      expect(
        hexOf(entries, 'sm3'),
        'e7e1806595083bec01f9966a7842aa84a1a659470050246f900bf8d73dfff0fd',
      );
      expect(
        entries.map((entry) => entry.hex).join(),
        computeHashes('中文测试abc123').map((entry) => entry.hex).join(),
      );
    });

    test('任意字节输入（0..126）', () {
      final bytes = List<int>.generate(127, (i) => i);
      final entries = computeHashesOfBytes(bytes);
      expect(
        hexOf(entries, 'sm3'),
        'bca3436d828517a6a6893a9e309e06e7b7b29c6e3f78b4814b23efe149962980',
      );
      expect(entries.firstWhere((e) => e.id == 'md5').hex, isNotEmpty);
    });
  });

  test('结果顺序固定且长度符合算法输出', () {
    final entries = computeHashes('hello');
    expect(entries.map((entry) => entry.id).toList(), <String>[
      'md5-16',
      'md5',
      'ripemd160',
      'sha1',
      'sha224',
      'sha256',
      'sha384',
      'sha512',
      'sha3',
      'sm3',
    ]);
    final lengths = <String, int>{
      'md5-16': 16,
      'md5': 32,
      'ripemd160': 40,
      'sha1': 40,
      'sha224': 56,
      'sha256': 64,
      'sha384': 96,
      'sha512': 128,
      'sha3': 128,
      'sm3': 64,
    };
    for (final entry in entries) {
      expect(entry.hex.length, lengths[entry.id], reason: entry.id);
      expect(RegExp(r'^[0-9a-f]+$').hasMatch(entry.hex), isTrue);
    }
    // 输入等价于 utf8 字节串。
    expect(computeHashes('hello'), computeHashesOfBytes(utf8.encode('hello')));
  });

  test('默认弱口令列表与 magic-tools 一致', () {
    expect(kDefaultPasswordList, <String>[
      'admin',
      '123456',
      '12345678',
      'root',
      'password',
      'qwerty',
      '1234',
      '12345',
    ]);
  });
}
