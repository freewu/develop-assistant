import 'dart:convert';

import 'package:develop_assistant/ui/tools/codec/base58_codec.dart';
import 'package:develop_assistant/ui/tools/codec/base64_codec.dart';
import 'package:develop_assistant/ui/tools/codec/base_x.dart';
import 'package:develop_assistant/ui/tools/codec/basic_auth_codec.dart';
import 'package:develop_assistant/ui/tools/codec/bcd_codec.dart';
import 'package:develop_assistant/ui/tools/codec/codec_bytes.dart';
import 'package:develop_assistant/ui/tools/codec/gzip_codec.dart';
import 'package:develop_assistant/ui/tools/codec/jwt_codec.dart';
import 'package:develop_assistant/ui/tools/codec/morse_codec.dart';
import 'package:develop_assistant/ui/tools/codec/punycode_codec.dart';
import 'package:develop_assistant/ui/tools/codec/unicode_codec.dart';
import 'package:develop_assistant/ui/tools/codec/url_codec.dart';
import 'package:develop_assistant/ui/tools/codec/uuencode_codec.dart';
import 'package:develop_assistant/ui/tools/codec/xxencode_codec.dart';
import 'package:flutter_test/flutter_test.dart';

/// 编解码算法的回归测试：向量大多取自 magic-tools 源码里的注释示例。
void main() {
  group('Base64', () {
    test('标准字母表与 URL 安全变体', () {
      expect(encodeBase64('hello'), 'aGVsbG8=');
      expect(
        encodeBase64('你好', style: Base64Style.standard),
        base64Encode(utf8.encode('你好')),
      );
      final urlSafe = encodeBase64('??>>', style: Base64Style.urlSafe);
      expect(urlSafe.contains('+'), isFalse);
      expect(urlSafe.contains('/'), isFalse);
      expect(urlSafe.contains('='), isFalse);
    });

    test('解码兼容 URL 安全字符与缺失补位', () {
      expect(decodeBase64('aGVsbG8='), 'hello');
      expect(
        decodeBase64(encodeBase64('你好', style: Base64Style.urlSafe)),
        '你好',
      );
      expect(() => decodeBase64('a'), throwsFormatException);
    });
  });

  group('BaseX / Base58', () {
    test('Base58 参考向量', () {
      expect(encodeBase58('Hello World'), 'JxF12TrwUP45BMd');
      expect(decodeBase58('JxF12TrwUP45BMd'), 'Hello World');
      // 前导零字节编码成多个字母表首字符
      expect(BaseXCodec(kBase58Alphabet).encode(<int>[0, 0, 1]), '112');
    });

    test('任意字母表 Base16 / Base91 往返', () {
      final hex = BaseXCodec(kBaseAlphabets['Base16']!);
      expect(hex.encode(utf8.encode('abc')), '616263');
      final base91 = BaseXCodec(kBaseAlphabets['Base91']!);
      expect(
        base91.decode(base91.encode(utf8.encode('开发者助手'))),
        utf8.encode('开发者助手'),
      );
    });

    test('非法字符报错', () {
      expect(
        () => BaseXCodec(kBase58Alphabet).decode('0OIl'),
        throwsFormatException,
      );
    });
  });

  group('URL', () {
    test('组件级编码连保留字符一起转义', () {
      expect(encodeUrlComponent('a b&c'), 'a%20b%26c');
      expect(decodeUrlComponent('a%20b%26c'), 'a b&c');
    });

    test('整段编码保留 URL 结构字符', () {
      expect(
        encodeUrlWhole('https://a.com/中文 x'),
        'https://a.com/%E4%B8%AD%E6%96%87%20x',
      );
      expect(
        decodeUrlWhole('https://a.com/%E4%B8%AD%E6%96%87%20x'),
        'https://a.com/中文 x',
      );
    });
  });

  test('Unicode 实体互转', () {
    expect(encodeUnicodeEntity('A中'), '&#65;&#20013;');
    expect(decodeUnicodeEntity('&#65;&#20013;'), 'A中');
    expect(decodeUnicodeEntity('没有实体'), '');
  });

  test('摩斯电码：编码 / 解码 / 非法符号', () {
    expect(encodeMorse('SOS'), '... --- ...');
    expect(encodeMorse('HI THERE'), '.... .. / - .... . .-. .');
    expect(decodeMorse('.... .. / - .... . .-. .'), 'HI THERE');
    expect(() => encodeMorse('中'), throwsFormatException);
    expect(() => decodeMorse('abc'), throwsFormatException);
  });

  group('BCD', () {
    test('8421 编解码', () {
      expect(encodeBcd('12', BcdType.b8421), '0001 0010');
      expect(decodeBcd('0001 0010', BcdType.b8421), '12');
    });

    test('余3码偏移 3', () {
      expect(encodeBcd('0', BcdType.xs3), '0011');
      expect(encodeBcd('9', BcdType.xs3), '1100');
    });

    test('每个码型的表都能往返', () {
      for (final type in BcdType.values) {
        expect(decodeBcd(encodeBcd('0123456789', type), type), '0123456789');
      }
    });

    test('非法输入报错', () {
      expect(() => encodeBcd('a1', BcdType.b8421), throwsFormatException);
      expect(() => decodeBcd('000', BcdType.b8421), throwsFormatException);
      expect(() => decodeBcd('1111', BcdType.xs3), throwsFormatException);
    });
  });

  group('Gzip', () {
    test('压缩后能解回原文，两种展示格式都识别', () {
      const source = '开发者助手 gzip 测试 1234567890';
      final asHex = gzipCompressText(source, GzipFormat.hex);
      expect(isGzipBytes(hexToBytes(asHex)), isTrue);
      expect(gzipDecompressText(asHex, GzipFormat.hex), source);
      // 声明 Hex 但给的是 Base64 时自动回退
      final asBase64 = gzipCompressText(source, GzipFormat.base64);
      expect(gzipDecompressText(asBase64, GzipFormat.hex), source);
    });

    test('不是 gzip 数据时报错', () {
      expect(
        () => gzipDecompressText('aGVsbG8=', GzipFormat.base64),
        throwsFormatException,
      );
    });
  });

  group('JWT', () {
    const token =
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'
        '.eyJzdWIiOiIxIiwibmFtZSI6IuW8oOS4iSIsImV4cCI6MTcwMDAwMDAwMH0'
        '.c2ln';

    test('解析 header / payload / 签名', () {
      final decoded = decodeJwt(token);
      expect((decoded.header.json! as Map)['alg'], 'HS256');
      expect((decoded.payload.json! as Map)['name'], '张三');
      expect(decoded.signatureHex, bytesToHex(utf8.encode('sig')));
      expect(prettyJwtPart(decoded.header).contains('\n'), isTrue);
    });

    test('exp 换算成本地时间', () {
      final time = jwtClaimTime(decodeJwt(token).payload, 'exp');
      expect(time, isNotNull);
      expect(
        time!.toUtc(),
        DateTime.fromMillisecondsSinceEpoch(1700000000000, isUtc: true),
      );
    });

    test('段数不足报错', () {
      expect(() => decodeJwt('abc'), throwsFormatException);
    });
  });

  group('Punycode', () {
    test('参考向量（与 punycode.js 一致）', () {
      expect(encodePunycode('bücher'), 'xn--bcher-kva');
      expect(encodePunycode('中文'), 'xn--fiq228c');
      expect(encodePunycode('💩'), 'xn--ls8h');
      // 标签级输出（xn-- 前缀由整段编码补上）
      expect(punycodeEncode('☃-⌘'), '--dqo34k');
      expect(encodePunycode('☃-⌘'), 'xn----dqo34k');
    });

    test('解码支持带 / 不带 xn-- 前缀', () {
      expect(decodePunycode('xn--bcher-kva'), 'bücher');
      expect(decodePunycode('bcher-kva'), 'bücher');
      expect(decodePunycode('中文.中国'), '中文.中国');
      expect(decodePunycode('xn--fiq228c.xn--fiqs8s'), '中文.中国');
    });
  });

  group('XXencode / UUencode', () {
    test('XXencode 参考向量', () {
      expect(encodeXx('a'), '-ME++');
      expect(encodeXx('ab'), '0MK6+');
      expect(encodeXx('cat'), '1Mq3o');
      expect(decodeXx('-ME++'), 'a');
      expect(decodeXx('1Mq3o'), 'cat');
    });

    test('UUencode 参考向量', () {
      expect(encodeUu('a'), '!80  ');
      expect(encodeUu('cat'), '#8V%T');
      expect(decodeUu('!80  '), 'a');
      expect(decodeUu('#8V%T'), 'cat');
      // begin / end 头尾行会被跳过
      expect(decodeUu('begin 644 a\n#8V%T\n`\nend'), 'cat');
    });

    test('超过一行的内容按 45 字节切行', () {
      final text = 'x' * 100;
      expect(encodeUu(text).split('\n').length, 3);
      expect(decodeUu(encodeUu(text)), text);
      expect(encodeXx(text).split('\n').length, 3);
      expect(decodeXx(encodeXx(text)), text);
    });
  });

  group('Basic Auth', () {
    test('编码成请求头', () {
      expect(
        basicAuthHeader('admin', '123456'),
        'Authorization: Basic YWRtaW46MTIzNDU2',
      );
    });

    test('解析三种输入形式，密码可含冒号', () {
      for (final input in <String>[
        'Authorization: Basic YWRtaW46MTIzNDU2',
        'Basic YWRtaW46MTIzNDU2',
        'YWRtaW46MTIzNDU2',
      ]) {
        final credential = parseBasicAuth(input);
        expect(credential.username, 'admin');
        expect(credential.password, '123456');
      }
      expect(parseBasicAuth(basicAuthToken('u', 'p:a')).password, 'p:a');
      expect(isValidBasicAuth('不是凭据'), isFalse);
    });

    test('缺少冒号报错', () {
      expect(
        () => parseBasicAuth(base64Encode(utf8.encode('nocolon'))),
        throwsFormatException,
      );
    });
  });
}
