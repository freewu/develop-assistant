/// CRC 校验：参数化逐位引擎（支持 3~64 位宽），参考 reveng/crccalc 参数目录。
library;

import 'byte_utils.dart';

class CrcAlgo {
  const CrcAlgo({
    required this.name,
    required this.width,
    required this.poly,
    required this.init,
    required this.refin,
    required this.refout,
    required this.xorout,
    required this.check,
  });

  final String name;
  final int width;

  /// 多项式（十六进制，不含 0x，不含隐含最高位）。
  final String poly;
  final String init;
  final bool refin;
  final bool refout;
  final String xorout;

  /// 校验测试串 `123456789`（ASCII）的标准结果（十六进制）。
  final String check;
}

/// 全部内置 CRC 算法参数表。
const List<CrcAlgo> kCrcAlgos = <CrcAlgo>[
  CrcAlgo(
    name: 'CRC-3/GSM',
    width: 3,
    poly: '3',
    init: '0',
    refin: false,
    refout: false,
    xorout: '7',
    check: '4',
  ),
  CrcAlgo(
    name: 'CRC-3/ROHC',
    width: 3,
    poly: '3',
    init: '7',
    refin: true,
    refout: true,
    xorout: '0',
    check: '6',
  ),
  CrcAlgo(
    name: 'CRC-4/ITU',
    width: 4,
    poly: '3',
    init: '0',
    refin: true,
    refout: true,
    xorout: '0',
    check: '7',
  ),
  CrcAlgo(
    name: 'CRC-4/INTERLAKEN',
    width: 4,
    poly: '3',
    init: 'F',
    refin: false,
    refout: false,
    xorout: 'F',
    check: 'B',
  ),
  CrcAlgo(
    name: 'CRC-5/EPC',
    width: 5,
    poly: '9',
    init: '9',
    refin: false,
    refout: false,
    xorout: '0',
    check: '00',
  ),
  CrcAlgo(
    name: 'CRC-5/ITU',
    width: 5,
    poly: '15',
    init: '0',
    refin: true,
    refout: true,
    xorout: '0',
    check: '07',
  ),
  CrcAlgo(
    name: 'CRC-5/USB',
    width: 5,
    poly: '5',
    init: '1F',
    refin: true,
    refout: true,
    xorout: '1F',
    check: '19',
  ),
  CrcAlgo(
    name: 'CRC-6/ITU',
    width: 6,
    poly: '3',
    init: '0',
    refin: true,
    refout: true,
    xorout: '0',
    check: '06',
  ),
  CrcAlgo(
    name: 'CRC-7/MMC',
    width: 7,
    poly: '9',
    init: '0',
    refin: false,
    refout: false,
    xorout: '0',
    check: '75',
  ),
  CrcAlgo(
    name: 'CRC-8',
    width: 8,
    poly: '07',
    init: '00',
    refin: false,
    refout: false,
    xorout: '00',
    check: 'F4',
  ),
  CrcAlgo(
    name: 'CRC-8/ITU',
    width: 8,
    poly: '07',
    init: '00',
    refin: false,
    refout: false,
    xorout: '55',
    check: 'A1',
  ),
  CrcAlgo(
    name: 'CRC-8/ROHC',
    width: 8,
    poly: '07',
    init: 'FF',
    refin: true,
    refout: true,
    xorout: '00',
    check: 'D0',
  ),
  CrcAlgo(
    name: 'CRC-8/MAXIM',
    width: 8,
    poly: '31',
    init: '00',
    refin: true,
    refout: true,
    xorout: '00',
    check: 'A1',
  ),
  CrcAlgo(
    name: 'CRC-8/SAE-J1850',
    width: 8,
    poly: '1D',
    init: 'FF',
    refin: false,
    refout: false,
    xorout: 'FF',
    check: '4B',
  ),
  CrcAlgo(
    name: 'CRC-8/AUTOSAR',
    width: 8,
    poly: '2F',
    init: 'FF',
    refin: false,
    refout: false,
    xorout: 'FF',
    check: 'DF',
  ),
  CrcAlgo(
    name: 'CRC-8/EBU',
    width: 8,
    poly: '1D',
    init: 'FF',
    refin: true,
    refout: true,
    xorout: '00',
    check: '97',
  ),
  CrcAlgo(
    name: 'CRC-8/DARC',
    width: 8,
    poly: '39',
    init: '00',
    refin: true,
    refout: true,
    xorout: '00',
    check: '15',
  ),
  CrcAlgo(
    name: 'CRC-10/ITU',
    width: 10,
    poly: '233',
    init: '000',
    refin: false,
    refout: false,
    xorout: '000',
    check: '199',
  ),
  CrcAlgo(
    name: 'CRC-11/FlexRay',
    width: 11,
    poly: '385',
    init: '01A',
    refin: false,
    refout: false,
    xorout: '000',
    check: '5A3',
  ),
  CrcAlgo(
    name: 'CRC-12',
    width: 12,
    poly: '80F',
    init: '000',
    refin: false,
    refout: false,
    xorout: '000',
    check: 'F5B',
  ),
  CrcAlgo(
    name: 'CRC-16/IBM',
    width: 16,
    poly: '8005',
    init: '0000',
    refin: true,
    refout: true,
    xorout: '0000',
    check: 'BB3D',
  ),
  CrcAlgo(
    name: 'CRC-16/MAXIM',
    width: 16,
    poly: '8005',
    init: '0000',
    refin: true,
    refout: true,
    xorout: 'FFFF',
    check: '44C2',
  ),
  CrcAlgo(
    name: 'CRC-16/USB',
    width: 16,
    poly: '8005',
    init: 'FFFF',
    refin: true,
    refout: true,
    xorout: 'FFFF',
    check: 'B4C8',
  ),
  CrcAlgo(
    name: 'CRC-16/MODBUS',
    width: 16,
    poly: '8005',
    init: 'FFFF',
    refin: true,
    refout: true,
    xorout: '0000',
    check: '4B37',
  ),
  CrcAlgo(
    name: 'CRC-16/CCITT',
    width: 16,
    poly: '1021',
    init: '0000',
    refin: true,
    refout: true,
    xorout: '0000',
    check: '2189',
  ),
  CrcAlgo(
    name: 'CRC-16/CCITT-FALSE',
    width: 16,
    poly: '1021',
    init: 'FFFF',
    refin: false,
    refout: false,
    xorout: '0000',
    check: '29B1',
  ),
  CrcAlgo(
    name: 'CRC-16/XMODEM',
    width: 16,
    poly: '1021',
    init: '0000',
    refin: false,
    refout: false,
    xorout: '0000',
    check: '31C3',
  ),
  CrcAlgo(
    name: 'CRC-16/X25',
    width: 16,
    poly: '1021',
    init: 'FFFF',
    refin: true,
    refout: true,
    xorout: 'FFFF',
    check: '906E',
  ),
  CrcAlgo(
    name: 'CRC-16/MCRF4XX',
    width: 16,
    poly: '1021',
    init: 'FFFF',
    refin: true,
    refout: true,
    xorout: '0000',
    check: '6F91',
  ),
  CrcAlgo(
    name: 'CRC-16/DNP',
    width: 16,
    poly: '3D65',
    init: '0000',
    refin: true,
    refout: true,
    xorout: 'FFFF',
    check: 'EA82',
  ),
  CrcAlgo(
    name: 'CRC-16/T10-DIF',
    width: 16,
    poly: '8BB7',
    init: '0000',
    refin: false,
    refout: false,
    xorout: '0000',
    check: 'D0DB',
  ),
  CrcAlgo(
    name: 'CRC-16/AUG-CCITT',
    width: 16,
    poly: '1021',
    init: '1D0F',
    refin: false,
    refout: false,
    xorout: '0000',
    check: 'E5CC',
  ),
  CrcAlgo(
    name: 'CRC-16/BUYPASS',
    width: 16,
    poly: '8005',
    init: '0000',
    refin: false,
    refout: false,
    xorout: '0000',
    check: 'FEE8',
  ),
  CrcAlgo(
    name: 'CRC-16/GENIBUS',
    width: 16,
    poly: '1021',
    init: 'FFFF',
    refin: false,
    refout: false,
    xorout: 'FFFF',
    check: 'D64E',
  ),
  CrcAlgo(
    name: 'CRC-16/GSM',
    width: 16,
    poly: '1021',
    init: '0000',
    refin: false,
    refout: false,
    xorout: 'FFFF',
    check: 'CE3C',
  ),
  CrcAlgo(
    name: 'CRC-16/EN-13757',
    width: 16,
    poly: '3D65',
    init: '0000',
    refin: false,
    refout: false,
    xorout: 'FFFF',
    check: 'C2B7',
  ),
  CrcAlgo(
    name: 'CRC-17/CAN-FD',
    width: 17,
    poly: '1685B',
    init: '00000',
    refin: false,
    refout: false,
    xorout: '00000',
    check: '04F03',
  ),
  CrcAlgo(
    name: 'CRC-21/CAN-FD',
    width: 21,
    poly: '102899',
    init: '000000',
    refin: false,
    refout: false,
    xorout: '000000',
    check: '0ED841',
  ),
  CrcAlgo(
    name: 'CRC-24/OPENPGP',
    width: 24,
    poly: '864CFB',
    init: 'B704CE',
    refin: false,
    refout: false,
    xorout: '000000',
    check: '21CF02',
  ),
  CrcAlgo(
    name: 'CRC-24/BLE',
    width: 24,
    poly: '00065B',
    init: '555555',
    refin: true,
    refout: true,
    xorout: '000000',
    check: 'D39857',
  ),
  CrcAlgo(
    name: 'CRC-24/FlexRay-A',
    width: 24,
    poly: '5D6DCB',
    init: 'FEDCBA',
    refin: false,
    refout: false,
    xorout: '000000',
    check: '7979BD',
  ),
  CrcAlgo(
    name: 'CRC-24/FlexRay-B',
    width: 24,
    poly: '5D6DCB',
    init: 'ABCDEF',
    refin: false,
    refout: false,
    xorout: '000000',
    check: '1F23B8',
  ),
  CrcAlgo(
    name: 'CRC-24/LTE',
    width: 24,
    poly: '800063',
    init: '000000',
    refin: false,
    refout: false,
    xorout: '000000',
    check: '23EF52',
  ),
  CrcAlgo(
    name: 'CRC-31/Philips',
    width: 31,
    poly: '04C11DB7',
    init: '7FFFFFFF',
    refin: false,
    refout: false,
    xorout: '7FFFFFFF',
    check: '0CE9E46C',
  ),
  CrcAlgo(
    name: 'CRC-32',
    width: 32,
    poly: '04C11DB7',
    init: 'FFFFFFFF',
    refin: true,
    refout: true,
    xorout: 'FFFFFFFF',
    check: 'CBF43926',
  ),
  CrcAlgo(
    name: 'CRC-32/MPEG-2',
    width: 32,
    poly: '04C11DB7',
    init: 'FFFFFFFF',
    refin: false,
    refout: false,
    xorout: '00000000',
    check: '0376E6E7',
  ),
  CrcAlgo(
    name: 'CRC-32/BZIP2',
    width: 32,
    poly: '04C11DB7',
    init: 'FFFFFFFF',
    refin: false,
    refout: false,
    xorout: 'FFFFFFFF',
    check: 'FC891918',
  ),
  CrcAlgo(
    name: 'CRC-32/C',
    width: 32,
    poly: '1EDC6F41',
    init: 'FFFFFFFF',
    refin: true,
    refout: true,
    xorout: 'FFFFFFFF',
    check: 'E3069283',
  ),
  CrcAlgo(
    name: 'CRC-32/K',
    width: 32,
    poly: '741B8CD7',
    init: 'FFFFFFFF',
    refin: true,
    refout: true,
    xorout: 'FFFFFFFF',
    check: '2D3DD0AE',
  ),
  CrcAlgo(
    name: 'CRC-32/POSIX',
    width: 32,
    poly: '04C11DB7',
    init: '00000000',
    refin: false,
    refout: false,
    xorout: 'FFFFFFFF',
    check: '765E7680',
  ),
  CrcAlgo(
    name: 'CRC-32/JAMCRC',
    width: 32,
    poly: '04C11DB7',
    init: 'FFFFFFFF',
    refin: true,
    refout: true,
    xorout: '00000000',
    check: '340BC6D9',
  ),
  CrcAlgo(
    name: 'CRC-64/ECMA-182',
    width: 64,
    poly: '42F0E1EBA9EA3693',
    init: '0000000000000000',
    refin: false,
    refout: false,
    xorout: '0000000000000000',
    check: '6C40DF5F0B497347',
  ),
  CrcAlgo(
    name: 'CRC-64/WE',
    width: 64,
    poly: '42F0E1EBA9EA3693',
    init: 'FFFFFFFFFFFFFFFF',
    refin: false,
    refout: false,
    xorout: 'FFFFFFFFFFFFFFFF',
    check: '62EC59E3F1A4F00A',
  ),
  CrcAlgo(
    name: 'CRC-64/XZ',
    width: 64,
    poly: '42F0E1EBA9EA3693',
    init: 'FFFFFFFFFFFFFFFF',
    refin: true,
    refout: true,
    xorout: 'FFFFFFFFFFFFFFFF',
    check: '995DC9BBDF1939FA',
  ),
  CrcAlgo(
    name: 'CRC-64/GO-ISO',
    width: 64,
    poly: '1B',
    init: 'FFFFFFFFFFFFFFFF',
    refin: true,
    refout: true,
    xorout: 'FFFFFFFFFFFFFFFF',
    check: 'B90956C775A41001',
  ),
];

CrcAlgo findCrcAlgo(String name) {
  for (final algo in kCrcAlgos) {
    if (algo.name == name) return algo;
  }
  throw FormatException('未知的 CRC 算法: $name');
}

BigInt _hexBig(String s) => BigInt.parse(s, radix: 16);

BigInt reflectBig(BigInt x, int width) {
  var r = BigInt.zero;
  var v = x;
  for (var i = 0; i < width; i++) {
    r = (r << 1) | (v & BigInt.one);
    v >>= 1;
  }
  return r;
}

/// 由 poly 推导多项式公式，如 `poly=0x07 width=8 -> x8 + x2 + x + 1`。
String polyFormula(CrcAlgo algo) {
  final terms = <String>['x${algo.width}'];
  final poly = _hexBig(algo.poly);
  for (var k = algo.width - 1; k >= 1; k--) {
    if ((poly & (BigInt.one << k)) != BigInt.zero) {
      terms.add(k == 1 ? 'x' : 'x$k');
    }
  }
  if ((poly & BigInt.one) != BigInt.zero) terms.add('1');
  return terms.join(' + ');
}

/// 通用 CRC 引擎（逐位法，支持位宽 3~64）。
BigInt computeCrc(List<int> bytes, CrcAlgo algo) {
  final width = algo.width;
  final mask = (BigInt.one << width) - BigInt.one;
  final poly = _hexBig(algo.poly);
  final xorout = _hexBig(algo.xorout);
  final init = _hexBig(algo.init);
  final polyUsed = algo.refin ? reflectBig(poly, width) : poly;
  var crc = init;
  for (final b in bytes) {
    if (algo.refin) {
      // LSB 优先：逐位右移。
      for (var i = 0; i < 8; i++) {
        final bit = (b >> i) & 1;
        final t = crc & BigInt.one;
        crc >>= 1;
        if ((t ^ BigInt.from(bit)) != BigInt.zero) crc ^= polyUsed;
      }
    } else {
      // MSB 优先：逐位左移。
      for (var i = 7; i >= 0; i--) {
        final bit = (b >> i) & 1;
        final t = (crc >> (width - 1)) & BigInt.one;
        crc = (crc << 1) & mask;
        if ((t ^ BigInt.from(bit)) != BigInt.zero) crc ^= poly;
      }
    }
  }
  crc ^= xorout;
  return crc & mask;
}

class CrcResult {
  const CrcResult({
    required this.hex,
    required this.dec,
    required this.oct,
    required this.bin,
    required this.width,
  });

  final String hex;
  final String dec;
  final String oct;
  final String bin;
  final int width;
}

/// 校验值 → 四种进制字符串（按位宽对齐）。
CrcResult formatCrc(BigInt v, int width) {
  final hexWidth = (width / 4).ceil();
  final octWidth = (width / 3).ceil();
  return CrcResult(
    hex: v.toRadixString(16).toUpperCase().padLeft(hexWidth, '0'),
    dec: v.toString(),
    oct: v.toRadixString(8).padLeft(octWidth, '0'),
    bin: v.toRadixString(2).padLeft(width, '0'),
    width: width,
  );
}

/// 按算法名 + 输入文本（HEX / ASCII）一步计算。
CrcResult crcOf(String input, String mode, String algoName) {
  final algo = findCrcAlgo(algoName);
  final bytes = parseInput(input, mode);
  return formatCrc(computeCrc(bytes, algo), algo.width);
}
