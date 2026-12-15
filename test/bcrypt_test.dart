import 'package:develop_assistant/ui/tools/value/bcrypt_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BCrypt 核心', () {
    test('固定盐值参考向量（与 python bcrypt / bcryptjs 一致）', () {
      expect(
        genBcrypt('password', salt: r'$2a$10$N9qo8uLOickgx2ZMRZoMye'),
        r'$2a$10$N9qo8uLOickgx2ZMRZoMye8fOsiTWZqYtkxvXkKm8BMzjT7t/vIdq',
      );
      expect(
        genBcrypt('', salt: r'$2a$10$abcdefghijklmnopqrstuu'),
        r'$2a$10$abcdefghijklmnopqrstuujr5dF95nlffmIUNubpV71FPx1zncrEm',
      );
      expect(
        genBcrypt('中文测试hello世界', salt: r'$2a$10$abcdefghijklmnopqrstuu'),
        r'$2a$10$abcdefghijklmnopqrstuuSX0OZcyjNujgOEmlvwsVUL9Vosk5G8.',
      );
    });

    test('随机盐生成：60 字符、\$2b\$ 前缀、可校验匹配/不匹配', () {
      final hash = genBcrypt('password', cost: 4);
      expect(hash, matches(RegExp(r'^\$2b\$04\$[./A-Za-z0-9]{53}$')));
      expect(hash.length, 60);
      expect(bcryptCostOf(hash), 4);
      expect(isValidBcryptHash(hash), isTrue);
      expect(verifyBcrypt('password', hash), isTrue);
      expect(verifyBcrypt('wrong', hash), isFalse);
      expect(verifyBcrypt('', hash), isFalse);
    });

    test('中文口令生成与校验', () {
      final hash = genBcrypt('中文口令#密码\$测试', cost: 4);
      expect(verifyBcrypt('中文口令#密码\$测试', hash), isTrue);
      expect(verifyBcrypt('中文口令', hash), isFalse);
    });

    test('超过 72 字节的口令被截断', () {
      final long = 'a' * 72;
      final hash = genBcrypt(long, cost: 4);
      expect(verifyBcrypt(long, hash), isTrue);
      expect(verifyBcrypt('${long}extra', hash), isTrue);
      final short = genBcrypt('a' * 71, cost: 4);
      expect(verifyBcrypt('${'a' * 71}b', short), isFalse);
    });

    test('成本低于 4 按 4 处理；成本 6 可校验', () {
      final low = genBcrypt('x', cost: 1);
      expect(low.startsWith(r'$2b$04$'), isTrue);
      expect(verifyBcrypt('x', low), isTrue);
      final six = genBcrypt('admin', cost: 6);
      expect(six.startsWith(r'$2b$06$'), isTrue);
      expect(verifyBcrypt('admin', six), isTrue);
    });

    test('\$2a/\$2b/\$2y 前缀均可校验', () {
      final hash = genBcrypt('password', cost: 4);
      final body = hash.substring(4);
      final a = '\$2a\$$body';
      final y = '\$2y\$$body';
      expect(verifyBcrypt('password', a), isTrue);
      expect(verifyBcrypt('password', y), isTrue);
    });

    test('isValidBcryptHash / bcryptCostOf 识别合法与非法哈希', () {
      expect(
        isValidBcryptHash(
          r'$2a$10$N9qo8uLOickgx2ZMRZoMye8fOsiTWZqYtkxvXkKm8BMzjT7t/vIdq',
        ),
        isTrue,
      );
      expect(
        isValidBcryptHash(
          r'$2b$12$abcdefghijklmnopqrstuujr5dF95nlffmIUNubpV71FPx1zncrEm',
        ),
        isTrue,
      );
      expect(isValidBcryptHash(r'$1$abcdefghijklmnopqrstuu'), isFalse);
      expect(isValidBcryptHash('plain'), isFalse);
      expect(isValidBcryptHash(''), isFalse);
      expect(bcryptCostOf('plain'), isNull);
      expect(bcryptCostOf(r'$2a$10$abc'), 10);
    });

    test('非法哈希校验抛 FormatException；非法盐抛错', () {
      expect(() => verifyBcrypt('x', 'plain'), throwsFormatException);
      expect(
        () => genBcrypt('x', salt: r'$2a$10$short'),
        throwsFormatException,
      );
    });
  });
}
