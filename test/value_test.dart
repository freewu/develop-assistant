import 'dart:math' as math;

import 'package:develop_assistant/ui/tools/value/byte_utils.dart';
import 'package:develop_assistant/ui/tools/value/check_core.dart';
import 'package:develop_assistant/ui/tools/value/complement_core.dart';
import 'package:develop_assistant/ui/tools/value/crc_core.dart';
import 'package:develop_assistant/ui/tools/value/ppi_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('字节解析与格式化', () {
    test('解析常用分隔符与 0x 前缀', () {
      expect(parseHexBytes('01 02 03'), <int>[1, 2, 3]);
      expect(parseHexBytes('0x01,0x02,0x03'), <int>[1, 2, 3]);
      expect(parseHexBytes('AB cd'), <int>[0xAB, 0xCD]);
      expect(parseHexBytes('01-02:03;04|05_06\n07'), <int>[
        1,
        2,
        3,
        4,
        5,
        6,
        7,
      ]);
      expect(parseHexBytes('1 2 F'), <int>[1, 2, 15]);
      expect(parseHexBytes(''), isEmpty);
    });

    test('非法输入抛错', () {
      expect(() => parseHexBytes('01 zz'), throwsFormatException);
      expect(() => parseHexBytes('123'), throwsFormatException);
      expect(() => parseHexBytes('0x'), throwsFormatException);
      expect(() => parseHexBytes('GG'), throwsFormatException);
    });

    test('UTF-8 编码与各进制格式化', () {
      expect(strToUtf8Bytes('ABC'), <int>[0x41, 0x42, 0x43]);
      expect(strToUtf8Bytes('中文'), <int>[0xE4, 0xB8, 0xAD, 0xE6, 0x96, 0x87]);
      expect(strToUtf8Bytes('💩'), <int>[0xF0, 0x9F, 0x92, 0xA9]);
      expect(byteToHex(0x5A), '5A');
      expect(byteToDec(0x5A), '90');
      expect(byteToOct(0x5A), '132');
      expect(byteToBin(0x5A), '01011010');
      expect(byteToBin(0), '00000000');
    });

    test('期望值解析', () {
      expect(parseExpectedByte('0x5A'), 0x5A);
      expect(parseExpectedByte('a'), 0x0A);
      expect(parseExpectedByte(''), -2);
      expect(parseExpectedByte('123'), -1);
      expect(parseExpectedByte('zz'), -1);
    });
  });

  group('BCC 校验', () {
    test('逐字节 XOR', () {
      expect(bccXor(<int>[0x01, 0x02]), 0x03);
      expect(bccXor(<int>[0x41, 0x42, 0x43]), 0x40);
      expect(bccXor(<int>[0xAA, 0x55]), 0xFF);
      expect(bccXor(<int>[0x01, 0x03, 0x00, 0x00, 0x00, 0x02]), 0x00);
      expect(bccXor(strToUtf8Bytes('ABC')), 0x40);
    });
  });

  group('LRC 校验', () {
    test('累加和与补码', () {
      expect(lrcSum(<int>[0x01, 0x02, 0x03]), 0x06);
      expect(lrcSum(<int>[0xFF, 0x01]), 0x00);
      expect(lrcSum(<int>[0x41, 0x42, 0x43]), 0xC6);
      expect(lrcTwos(<int>[0x01, 0x02, 0x03]), 0xFA);
      expect(lrcTwos(<int>[0xFF, 0x01]), 0x00);
      expect(lrcTwos(<int>[0x41, 0x42, 0x43]), 0x3A);
    });

    test('Modbus 示例与分发', () {
      final bytes = parseInput('01 03 04 02 00 01 00', 'hex');
      expect(lrcSum(bytes), 0x0B);
      expect(lrcTwos(bytes), 0xF5);
      expect(computeLrc(bytes, 'twos'), 0xF5);
      expect(computeLrc(parseInput('01 02 03', 'hex'), 'sum'), 0x06);
      expect(computeLrc(parseInput('ABC', 'ascii'), 'twos'), 0x3A);
    });
  });

  group('CRC 校验', () {
    test('全部内置算法用 123456789 自检', () {
      final msg = strToUtf8Bytes('123456789');
      expect(kCrcAlgos.length, greaterThanOrEqualTo(44));
      for (final algo in kCrcAlgos) {
        final hexWidth = (algo.width / 4).ceil();
        final hex = computeCrc(
          msg,
          algo,
        ).toRadixString(16).toUpperCase().padLeft(hexWidth, '0');
        expect(hex, algo.check, reason: algo.name);
      }
    });

    test('常见算法 spot check', () {
      expect(crcOf('123456789', 'ascii', 'CRC-16/MODBUS').hex, '4B37');
      expect(crcOf('123456789', 'ascii', 'CRC-16/CCITT-FALSE').hex, '29B1');
      expect(crcOf('123456789', 'ascii', 'CRC-16/XMODEM').hex, '31C3');
      expect(crcOf('123456789', 'ascii', 'CRC-8').hex, 'F4');
      expect(crcOf('123456789', 'ascii', 'CRC-24/OPENPGP').hex, '21CF02');
      expect(crcOf('123456789', 'ascii', 'CRC-32').hex, 'CBF43926');
      expect(
        crcOf('123456789', 'ascii', 'CRC-64/ECMA-182').hex,
        '6C40DF5F0B497347',
      );
      expect(crcOf('123456789', 'ascii', 'CRC-3/GSM').hex, '4');
      expect(crcOf('123456789', 'ascii', 'CRC-21/CAN-FD').hex, '0ED841');
    });

    test('HEX 与 ASCII 输入等价，格式化对齐', () {
      final r = crcOf('31 32 33 34 35 36 37 38 39', 'hex', 'CRC-16/MODBUS');
      expect(r.hex, '4B37');
      expect(r.dec, '19255');
      final f = formatCrc(BigInt.parse('1ABF', radix: 16), 16);
      expect(f.hex, '1ABF');
      expect(f.bin, '0001101010111111');
      expect(f.dec, '6847');
      final r64 = formatCrc(BigInt.parse('995DC9BBDF1939FA', radix: 16), 64);
      expect(r64.hex, '995DC9BBDF1939FA');
      expect(r64.bin.length, 64);
      expect(r64.oct.length, 22);
    });

    test('多项式公式与未知算法', () {
      expect(polyFormula(findCrcAlgo('CRC-8')), 'x8 + x2 + x + 1');
      expect(polyFormula(findCrcAlgo('CRC-8/MAXIM')), 'x8 + x5 + x4 + 1');
      expect(polyFormula(findCrcAlgo('CRC-16/MODBUS')), 'x16 + x15 + x2 + 1');
      expect(
        polyFormula(findCrcAlgo('CRC-16/CCITT-FALSE')),
        'x16 + x12 + x5 + 1',
      );
      expect(polyFormula(findCrcAlgo('CRC-5/EPC')), 'x5 + x3 + 1');
      expect(() => findCrcAlgo('CRC-99'), throwsFormatException);
    });
  });

  group('原码 / 反码 / 补码', () {
    test('位宽范围文本', () {
      expect(signedRangeText(8), '-128 ~ 127');
      expect(unsignedRangeText(8), '0 ~ 255');
      expect(signedRangeText(16), '-32768 ~ 32767');
      expect(signedRangeText(64), '-9223372036854775808 ~ 9223372036854775807');
    });

    test('十进制编码', () {
      final pos = encodeNumber('5', 8);
      expect(pos.ok, isTrue);
      expect(pos.sm, '00000101');
      expect(pos.oc, '00000101');
      expect(pos.tc, '00000101');
      expect(pos.tcHex, '05');

      final neg = encodeNumber('-5', 8);
      expect(neg.sm, '10000101');
      expect(neg.oc, '11111010');
      expect(neg.tc, '11111011');
      expect(neg.tcHex, 'FB');
      expect(neg.smOcUnavailable, isFalse);

      expect(encodeNumber('127', 8).tc, '01111111');
      final min8 = encodeNumber('-128', 8);
      expect(min8.tc, '10000000');
      expect(min8.tcHex, '80');
      expect(min8.smOcUnavailable, isTrue);
      expect(min8.sm, isEmpty);
      expect(min8.oc, isEmpty);
      expect(encodeNumber('-1', 8).tc, '11111111');

      expect(encodeNumber('9223372036854775807', 64).tcHex, '7FFFFFFFFFFFFFFF');
      final min64 = encodeNumber('-9223372036854775808', 64);
      expect(min64.tcHex, '8000000000000000');
      expect(min64.smOcUnavailable, isTrue);
    });

    test('编码解码与往返', () {
      String dec(String t, int b, String k) {
        final r = decodeNumber(t, b, k);
        return r.ok ? r.decimal : r.error!;
      }

      expect(dec('11111011', 8, 'tc'), '-5');
      expect(dec('00000101', 8, 'tc'), '5');
      expect(dec('10000000', 8, 'tc'), '-128');
      expect(dec('FB', 8, 'hex'), '-5');
      expect(dec('0xff', 8, 'hex'), '-1');
      expect(dec('7F', 8, 'hex'), '127');
      expect(dec('FFFFFFFFFFFFFFFF', 64, 'hex'), '-1');
      expect(dec('10000101', 8, 'sm'), '-5');
      expect(dec('11111010', 8, 'oc'), '-5');
      expect(dec('10000000', 8, 'oc'), '-127');
      expect(dec('101', 8, 'tc'), '5');
      expect(dec('111110111', 8, 'tc'), contains('超出'));
      expect(dec('XYZ', 8, 'tc'), contains('二进制'));
      expect(dec('GG', 8, 'hex'), contains('十六进制'));

      for (final (value, bits) in <(String, int)>[
        ('-99', 16),
        ('12345', 16),
        ('-1', 8),
        ('0', 8),
      ]) {
        final e = encodeNumber(value, bits);
        expect(e.ok, isTrue);
        expect(dec(e.tc, bits, 'tc'), value);
        expect(dec(e.tcHex, bits, 'hex'), value);
      }
    });

    test('非法 / 越界输入', () {
      expect(encodeNumber('abc', 8).ok, isFalse);
      expect(encodeNumber('1.5', 8).ok, isFalse);
      expect(encodeNumber('128', 8).ok, isFalse);
      expect(encodeNumber('-129', 8).ok, isFalse);
      expect(encodeNumber('', 8).ok, isFalse);
      expect(encodeNumber('1', 0).ok, isFalse);
      expect(encodeNumber('1', 65).ok, isFalse);
    });
  });

  group('PPI 计算', () {
    test('1920×1080 @ 24 英寸', () {
      final r = calcPpi(
        const PpiParams(widthPx: 1920, heightPx: 1080, diagInch: 24),
      );
      expect(r.ppi, 91.79);
      expect(r.pentilePpi, closeTo(91.79 * math.sqrt(2 / 3), 0.1));
      expect(r.rgbSubpixelPpi, closeTo(91.79 * 3, 0.1));
      expect(r.ratio, '16:9');
      expect(r.totalPx, 2073600);
      expect(r.megapixel, 2.07);
    });

    test('1080×1920 @ 5.5 英寸', () {
      final r = calcPpi(
        const PpiParams(widthPx: 1080, heightPx: 1920, diagInch: 5.5),
      );
      expect(r.ppi, 400.53);
      expect(r.pentilePpi, closeTo(400.53 * math.sqrt(2 / 3), 0.01));
      expect(r.megapixel, 2.07);
    });

    test('预设与宽高比', () {
      for (final p in kScreenPresets) {
        final r = calcPpi(
          PpiParams(
            widthPx: p.widthPx.toDouble(),
            heightPx: p.heightPx.toDouble(),
            diagInch: p.diagInch,
          ),
        );
        expect(r.ppi, greaterThan(0));
        expect(r.pentilePpi / r.ppi, closeTo(math.sqrt(2 / 3), 0.001));
        expect(r.totalPx, p.widthPx * p.heightPx);
      }
      expect(ratioOf(1440, 3120), '6:13');
      expect(ratioOf(1170, 2532), '2.16 : 1');
      expect(ratioOf(3440, 1440), '43:18');
      expect(ratioOf(2732, 2048), '1.33 : 1');
    });

    test('非法输入抛错', () {
      expect(
        () =>
            calcPpi(const PpiParams(widthPx: 0, heightPx: 1080, diagInch: 24)),
        throwsFormatException,
      );
      expect(
        () => calcPpi(
          const PpiParams(widthPx: 1920, heightPx: 1080, diagInch: 0),
        ),
        throwsFormatException,
      );
      expect(
        () => calcPpi(
          PpiParams(widthPx: double.nan, heightPx: 1080, diagInch: 24),
        ),
        throwsFormatException,
      );
    });
  });
}
